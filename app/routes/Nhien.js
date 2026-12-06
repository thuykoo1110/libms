const router = require('express').Router();
const { truyVan, goiThuTuc, goiHam, thongBaoLoi } = require('../db');
const { canDangNhap, canQuyen, datThongBao } = require('../middleware');

const quyenDocGia = [canDangNhap, canQuyen('doc_gia')];
const quyenTraCuu = [canDangNhap, canQuyen('doc_gia', 'can_bo')];
const quyenQuanTri = [canDangNhap, canQuyen('quan_tri')];

// Hỗ trợ định dạng ngày YYYY-MM-DD hợp lệ từ query/form.
function chuanHoaNgayInput(val, macDinh) {
  if (typeof val === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(val.trim())) {
    return val.trim();
  }
  return macDinh;
}

// Kiểm tra xem lỗi SQL có phải do chưa nạp hàm (không tìm thấy function) hay không.
function laLoiChuaCoHam(err) {
  const num = err?.number ?? err?.originalError?.info?.number;
  return num === 4121 || num === 195 || num === 208;
}

// Gọi Hàm 1 (2.4.a): fn_phat_tam_tinh(@ma_doc_gia).
// Nếu CSDL chưa nạp hàm, fallback tính theo đúng công thức BR29 để giao diện không bị lỗi.
async function layPhatTamTinh(maDocGia) {
  try {
    const kq = await goiHam('fn_phat_tam_tinh', [maDocGia]);
    return { giaTri: Number(kq || 0), nguon: 'fn_phat_tam_tinh' };
  } catch (err) {
    if (!laLoiChuaCoHam(err)) throw err;
    const rows = await truyVan(
      `DECLARE @hom_nay DATE = CAST(GETDATE() AS DATE);
       DECLARE @muc_phat DECIMAL(18, 0) = ISNULL((
         SELECT TRY_CONVERT(DECIMAL(18, 0), gia_tri)
         FROM THAM_SO_HE_THONG
         WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN' AND pham_vi_ap_dung = 'tất cả'
       ), 0);
       SELECT ISNULL(SUM(
         CASE
           WHEN DATEDIFF(DAY, ct.han_tra, @hom_nay) * @muc_phat < tl.gia_bia
           THEN DATEDIFF(DAY, ct.han_tra, @hom_nay) * @muc_phat
           ELSE tl.gia_bia
         END
       ), 0) AS phat_tam_tinh
       FROM CHI_TIET_PHIEU_MUON ct
       JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
       JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
       WHERE pm.ma_doc_gia = ?
         AND ct.ngay_tra_thuc_te IS NULL
         AND ct.han_tra < @hom_nay`,
      [maDocGia]
    );
    return { giaTri: Number(rows[0]?.phat_tam_tinh || 0), nguon: 'fallback' };
  }
}

// Gọi Hàm 2 (2.4.b): đếm bản sao khả dụng theo cây thể loại.
// Thử gọi hàm SQL trước; nếu CSDL chưa nạp hàm thì dùng CTE đệ quy tương đương.
async function demBanSaoKhaDungTheoCayTheLoai(maTheLoai) {
  const tenHamUngVien = [
    'fn_dem_ban_sao_kha_dung_the_loai',
    'fn_so_ban_sao_kha_dung_the_loai',
    'fn_dem_ban_sao_theo_the_loai',
  ];
  for (const tenHam of tenHamUngVien) {
    try {
      const kq = await goiHam(tenHam, [maTheLoai]);
      return { soLuong: Number(kq || 0), nguon: tenHam };
    } catch (err) {
      if (!laLoiChuaCoHam(err)) throw err;
    }
  }
  const rows = await truyVan(
    `WITH cay AS (
       SELECT ma_the_loai FROM THE_LOAI WHERE ma_the_loai = ?
       UNION ALL
       SELECT tl.ma_the_loai
       FROM THE_LOAI tl
       JOIN cay c ON tl.ma_the_loai_cha = c.ma_the_loai
     )
     SELECT COUNT(*) AS so_ban_sao
     FROM BAN_SAO bs
     JOIN TAI_LIEU doc ON doc.ma_tai_lieu = bs.ma_tai_lieu
     JOIN KHU_VUC kv   ON kv.ma_khu_vuc   = bs.ma_khu_vuc
     WHERE bs.tinh_trang = 'sẵn sàng'
       AND kv.loai_khu_vuc = 'mượn về'
       AND doc.trang_thai_phuc_vu = 'đang phục vụ'
       AND doc.loai_tai_lieu <> 'e-book'
       AND EXISTS (
         SELECT 1
         FROM THUOC th
         JOIN cay c ON c.ma_the_loai = th.ma_the_loai
         WHERE th.ma_tai_lieu = bs.ma_tai_lieu
       )`,
    [maTheLoai]
  );
  return { soLuong: Number(rows[0]?.so_ban_sao || 0), nguon: 'fallback' };
}

// =====================================================================
// 1. M04 – TRANG CÁ NHÂN (/ca-nhan)
// =====================================================================
router.get('/ca-nhan', ...quyenDocGia, async (req, res, next) => {
  try {
    const maDocGia = req.session.user.ma;

    const [
      thongTinRows,
      phatTamTinh,
      lichSuMuon,
      datTruoc,
      phieuPhat,
    ] = await Promise.all([
      truyVan(
        `SELECT
           dg.ma_nguoi_dung,
           CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten,
           nd.email,
           nd.trang_thai_tai_khoan,
           th.so_the,
           th.ngay_cap,
           th.ngay_het_han,
           th.trang_thai AS trang_thai_the,
           dbo.fn_loai_doc_gia(dg.ma_nguoi_dung) AS loai_doc_gia,
           dbo.fn_so_sach_dang_muon(dg.ma_nguoi_dung) AS so_sach_dang_muon,
           dbo.fn_tong_no_phat(dg.ma_nguoi_dung) AS tong_no_phat
         FROM DOC_GIA dg
         JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = dg.ma_nguoi_dung
         LEFT JOIN THE_THU_VIEN th ON th.ma_doc_gia = dg.ma_nguoi_dung
         WHERE dg.ma_nguoi_dung = ?`,
        [maDocGia]
      ),
      layPhatTamTinh(maDocGia),
      // FR09: Lịch sử mượn và các tài liệu đang mượn của độc giả
      truyVan(
        `SELECT
           pm.ma_phieu_muon,
           ct.stt,
           pm.ngay_muon,
           ct.ma_tai_lieu,
           tl.tieu_de,
           ct.so_thu_tu_ban_sao,
           ct.han_tra,
           ct.ngay_tra_thuc_te,
           ct.so_lan_gia_han,
           ct.tinh_trang_khi_tra,
           dbo.fn_so_ngay_qua_han(ct.ma_phieu_muon, ct.stt) AS so_ngay_qua_han,
           CASE
             WHEN ct.ngay_tra_thuc_te IS NOT NULL THEN 'đã kết thúc'
             WHEN ct.han_tra < CAST(GETDATE() AS DATE) THEN 'quá hạn'
             ELSE 'đang mượn'
           END AS trang_thai_dong
         FROM CHI_TIET_PHIEU_MUON ct
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
         JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
         WHERE pm.ma_doc_gia = ?
         ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon DESC, ct.stt ASC`,
        [maDocGia]
      ),
      // FR15/FR16: Danh sách đặt trước của độc giả
      truyVan(
        `SELECT
           d.ma_dat_truoc,
           d.ma_tai_lieu,
           t.tieu_de,
           d.ngay_dat,
           d.trang_thai,
           d.han_nhan,
           dbo.fn_thu_tu_hang_doi(d.ma_dat_truoc) AS thu_tu_hang_doi
         FROM DAT_TRUOC d
         JOIN TAI_LIEU t ON t.ma_tai_lieu = d.ma_tai_lieu
         WHERE d.ma_doc_gia = ?
         ORDER BY d.ngay_dat DESC, d.ma_dat_truoc DESC`,
        [maDocGia]
      ),
      // FR20: Lịch sử phiếu phạt của độc giả
      truyVan(
        `SELECT
           pp.ma_phieu_phat,
           pp.ma_phieu_muon,
           pp.stt_chi_tiet,
           pp.loai_phat,
           pp.so_tien,
           pp.ngay_lap,
           pp.trang_thai,
           pp.ngay_thu,
           t.tieu_de
         FROM PHIEU_PHAT pp
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = pp.ma_phieu_muon
         JOIN CHI_TIET_PHIEU_MUON ct
           ON ct.ma_phieu_muon = pp.ma_phieu_muon AND ct.stt = pp.stt_chi_tiet
         JOIN TAI_LIEU t ON t.ma_tai_lieu = ct.ma_tai_lieu
         WHERE pm.ma_doc_gia = ?
         ORDER BY pp.ngay_lap DESC, pp.ma_phieu_phat DESC`,
        [maDocGia]
      ),
    ]);

    res.render('ca-nhan', {
      tieuDe: 'Trang cá nhân',
      thongTin: thongTinRows[0] || null,
      phatTamTinh,
      lichSuMuon,
      datTruoc,
      phieuPhat,
    });
  } catch (err) {
    next(err);
  }
});

// FR12: Độc giả tự gia hạn sách đang mượn (gọi sp_gia_han)
router.post('/ca-nhan/gia-han', ...quyenDocGia, async (req, res) => {
  const maPhieuMuon = String(req.body.ma_phieu_muon || '').trim();
  const stt = Number.parseInt(req.body.stt, 10);
  if (!maPhieuMuon || !Number.isInteger(stt) || stt < 1) {
    datThongBao(req, 'loi', 'Thông tin dòng mượn cần gia hạn không hợp lệ.');
    return res.redirect('/ca-nhan');
  }
  try {
    // Xác minh phiếu mượn thuộc đúng độc giả đang đăng nhập
    const kiemTra = await truyVan(
      'SELECT 1 AS ok FROM PHIEU_MUON WHERE ma_phieu_muon = ? AND ma_doc_gia = ?',
      [maPhieuMuon, req.session.user.ma]
    );
    if (!kiemTra.length) {
      datThongBao(req, 'loi', 'Phiếu mượn không thuộc tài khoản của bạn.');
      return res.redirect('/ca-nhan');
    }
    await goiThuTuc('sp_gia_han', [maPhieuMuon, stt, null, null]);
    datThongBao(req, 'ok', `Đã gia hạn thành công phiếu ${maPhieuMuon} (dòng ${stt}).`);
  } catch (err) {
    datThongBao(req, 'loi', thongBaoLoi(err));
  }
  res.redirect('/ca-nhan');
});

// FR16: Độc giả hủy yêu cầu đặt trước (gọi sp_huy_dat_truoc)
router.post('/ca-nhan/huy-dat-truoc', ...quyenDocGia, async (req, res) => {
  const maDatTruoc = String(req.body.ma_dat_truoc || '').trim();
  if (!maDatTruoc) {
    datThongBao(req, 'loi', 'Thiếu mã đặt trước cần hủy.');
    return res.redirect('/ca-nhan');
  }
  try {
    await goiThuTuc('sp_huy_dat_truoc', [maDatTruoc, req.session.user.ma]);
    datThongBao(req, 'ok', `Đã hủy yêu cầu đặt trước ${maDatTruoc}.`);
  } catch (err) {
    datThongBao(req, 'loi', thongBaoLoi(err));
  }
  res.redirect('/ca-nhan');
});

// =====================================================================
// 2. M02 – TRA CỨU TÀI LIỆU (/tra-cuu)
// =====================================================================
router.get('/tra-cuu', ...quyenTraCuu, async (req, res, next) => {
  try {
    const tuKhoa = String(req.query.q || '').trim();
    const maTheLoai = String(req.query.the_loai || '').trim();

    const danhSachTheLoaiTho = await truyVan(
      'SELECT ma_the_loai, ten_the_loai, ma_the_loai_cha FROM THE_LOAI ORDER BY ma_the_loai ASC'
    );
    const danhSachTheLoai = [];
    const duyetCayTheLoai = (maCha, cap) => {
      for (const tl of danhSachTheLoaiTho) {
        if ((tl.ma_the_loai_cha || null) === maCha) {
          danhSachTheLoai.push({ ...tl, cap });
          duyetCayTheLoai(tl.ma_the_loai, cap + 1);
        }
      }
    };
    duyetCayTheLoai(null, 0);

    const theLoaiDangChon = maTheLoai
      ? danhSachTheLoai.find((t) => t.ma_the_loai === maTheLoai) || null
      : null;

    let thongKeTheLoai = null;
    if (theLoaiDangChon) {
      thongKeTheLoai = await demBanSaoKhaDungTheoCayTheLoai(theLoaiDangChon.ma_the_loai);
    }

    // FR06 + FR07: Tìm kiếm tài liệu theo tiêu đề, tác giả, từ khóa, ISBN và cây thể loại
    const sqlTimKiem = `
      WITH cay AS (
        SELECT ma_the_loai FROM THE_LOAI WHERE ma_the_loai = ?
        UNION ALL
        SELECT tl.ma_the_loai
        FROM THE_LOAI tl
        JOIN cay c ON tl.ma_the_loai_cha = c.ma_the_loai
      )
      SELECT DISTINCT
        tl.ma_tai_lieu,
        tl.isbn,
        tl.tieu_de,
        tl.nam_xuat_ban,
        tl.lan_tai_ban,
        tl.ngon_ngu,
        tl.loai_tai_lieu,
        tl.trang_thai_phuc_vu,
        tl.gia_bia,
        tl.duong_dan_dien_tu,
        nxb.ten_nxb,
        dbo.fn_diem_danh_gia_tb(tl.ma_tai_lieu) AS diem_tb,
        (
          SELECT STRING_AGG(
            CONCAT_WS(' ', NULLIF(tg2.ho, ''), NULLIF(tg2.ten_dem, ''), NULLIF(tg2.ten, '')),
            ', '
          )
          FROM VIET v2
          JOIN TAC_GIA tg2 ON tg2.ma_tac_gia = v2.ma_tac_gia
          WHERE v2.ma_tai_lieu = tl.ma_tai_lieu
        ) AS tac_gia,
        (
          SELECT COUNT(*)
          FROM BAN_SAO bs
          JOIN KHU_VUC kv ON kv.ma_khu_vuc = bs.ma_khu_vuc
          WHERE bs.ma_tai_lieu = tl.ma_tai_lieu
            AND bs.tinh_trang = 'sẵn sàng'
            AND kv.loai_khu_vuc = 'mượn về'
        ) AS so_ban_sao_kha_dung
      FROM TAI_LIEU tl
      LEFT JOIN NHA_XUAT_BAN nxb   ON nxb.ma_nxb = tl.ma_nxb
      LEFT JOIN VIET v             ON v.ma_tai_lieu = tl.ma_tai_lieu
      LEFT JOIN TAC_GIA tg         ON tg.ma_tac_gia = v.ma_tac_gia
      LEFT JOIN TAI_LIEU_TU_KHOA tk ON tk.ma_tai_lieu = tl.ma_tai_lieu
      WHERE (
          ? = ''
          OR tl.tieu_de COLLATE Vietnamese_CI_AI LIKE N'%' + ? + N'%'
          OR CONCAT_WS(N' ', NULLIF(tg.ho, N''), NULLIF(tg.ten_dem, N''), NULLIF(tg.ten, N''))
             COLLATE Vietnamese_CI_AI LIKE N'%' + ? + N'%'
          OR tk.tu_khoa COLLATE Vietnamese_CI_AI LIKE N'%' + ? + N'%'
          OR tl.isbn COLLATE Vietnamese_CI_AI LIKE N'%' + ? + N'%'
        )
        AND (
          ? = ''
          OR EXISTS (
            SELECT 1
            FROM THUOC th
            JOIN cay c ON c.ma_the_loai = th.ma_the_loai
            WHERE th.ma_tai_lieu = tl.ma_tai_lieu
          )
        )
      ORDER BY tl.nam_xuat_ban DESC, tl.tieu_de ASC
    `;

    const maTlParam = theLoaiDangChon ? theLoaiDangChon.ma_the_loai : '';
    const taiLieu = await truyVan(sqlTimKiem, [
      maTlParam,
      tuKhoa,
      tuKhoa,
      tuKhoa,
      tuKhoa,
      tuKhoa,
      maTlParam,
    ]);

    res.render('tra-cuu', {
      tieuDe: 'Tra cứu tài liệu',
      tuKhoa,
      maTheLoai: maTlParam,
      danhSachTheLoai,
      theLoaiDangChon,
      thongKeTheLoai,
      taiLieu,
    });
  } catch (err) {
    next(err);
  }
});

// =====================================================================
// 3. M10 – BÁO CÁO THỐNG KÊ (/bao-cao)
// =====================================================================
router.get('/bao-cao', ...quyenQuanTri, async (req, res, next) => {
  try {
    const tuNgay = chuanHoaNgayInput(req.query.tu_ngay, '2026-01-01');
    const denNgay = chuanHoaNgayInput(req.query.den_ngay, '2026-12-31');

    const [
      topMuonTheoTheLoai,
      docGiaQuaHan,
      tienPhatTheoThang,
      tienNhapTheoNcc,
      luotMuonTheoDoiTuong,
    ] = await Promise.all([
      // FR31: Top tài liệu mượn nhiều nhất theo từng thể loại
      truyVan(
        `SELECT tlo.ma_the_loai,
                tlo.ten_the_loai,
                tl.ma_tai_lieu,
                tl.tieu_de,
                COUNT(*) AS so_luot_muon
         FROM CHI_TIET_PHIEU_MUON ct
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
         JOIN THUOC th      ON th.ma_tai_lieu = ct.ma_tai_lieu
         JOIN THE_LOAI tlo  ON tlo.ma_the_loai = th.ma_the_loai
         JOIN TAI_LIEU tl   ON tl.ma_tai_lieu = ct.ma_tai_lieu
         WHERE pm.ngay_muon BETWEEN ? AND ?
         GROUP BY tlo.ma_the_loai, tlo.ten_the_loai, tl.ma_tai_lieu, tl.tieu_de
         HAVING COUNT(*) = (
           SELECT MAX(d.so_luot)
           FROM (
             SELECT th2.ma_the_loai, ct2.ma_tai_lieu, COUNT(*) AS so_luot
             FROM CHI_TIET_PHIEU_MUON ct2
             JOIN PHIEU_MUON pm2 ON pm2.ma_phieu_muon = ct2.ma_phieu_muon
             JOIN THUOC th2      ON th2.ma_tai_lieu = ct2.ma_tai_lieu
             WHERE pm2.ngay_muon BETWEEN ? AND ?
             GROUP BY th2.ma_the_loai, ct2.ma_tai_lieu
           ) AS d
           WHERE d.ma_the_loai = tlo.ma_the_loai
         )
         ORDER BY so_luot_muon DESC, tlo.ma_the_loai, tl.ma_tai_lieu`,
        [tuNgay, denNgay, tuNgay, denNgay]
      ),
      // FR32: Danh sách độc giả đang có sách quá hạn
      truyVan(
        `DECLARE @hom_nay DATE = CAST(GETDATE() AS DATE);
         DECLARE @muc_phat DECIMAL(18, 0) = ISNULL((
           SELECT TRY_CONVERT(DECIMAL(18, 0), gia_tri)
           FROM THAM_SO_HE_THONG
           WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN' AND pham_vi_ap_dung = 'tất cả'
         ), 0);
         SELECT pm.ma_doc_gia,
                CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten,
                COUNT(*) AS so_cuon_qua_han,
                MAX(DATEDIFF(DAY, ct.han_tra, @hom_nay)) AS so_ngay_tre_nhieu_nhat,
                SUM(
                  CASE
                    WHEN DATEDIFF(DAY, ct.han_tra, @hom_nay) * @muc_phat < tl.gia_bia
                    THEN DATEDIFF(DAY, ct.han_tra, @hom_nay) * @muc_phat
                    ELSE tl.gia_bia
                  END
                ) AS phat_tam_tinh
         FROM CHI_TIET_PHIEU_MUON ct
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
         JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pm.ma_doc_gia
         JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
         WHERE ct.ngay_tra_thuc_te IS NULL
           AND ct.han_tra < @hom_nay
         GROUP BY pm.ma_doc_gia, nd.ho, nd.ten_dem, nd.ten
         ORDER BY phat_tam_tinh DESC, pm.ma_doc_gia`
      ),
      // FR33: Tiền phạt theo tháng và theo loại phạt
      truyVan(
        `SELECT DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1) AS thang,
                loai_phat,
                COUNT(*) AS so_phieu,
                SUM(so_tien) AS tong_phat,
                SUM(CASE WHEN trang_thai = 'đã thu' THEN so_tien ELSE 0 END) AS da_thu,
                SUM(CASE WHEN trang_thai = 'chưa thu' THEN so_tien ELSE 0 END) AS chua_thu
         FROM PHIEU_PHAT
         WHERE trang_thai <> 'đã hủy'
           AND ngay_lap BETWEEN ? AND ?
         GROUP BY DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1), loai_phat
         ORDER BY thang DESC, loai_phat`,
        [tuNgay, denNgay]
      ),
      // FR34: Tổng tiền nhập theo nhà cung cấp và theo tháng
      truyVan(
        `SELECT DATEFROMPARTS(YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap), 1) AS thang,
                ncc.ma_ncc,
                ncc.ten_ncc,
                COUNT(DISTINCT pn.ma_phieu_nhap) AS so_phieu_nhap,
                SUM(ct.so_luong) AS tong_so_luong,
                SUM(CAST(ct.so_luong AS DECIMAL(18, 0)) * ct.don_gia) AS tong_tien_nhap
         FROM PHIEU_NHAP pn
         JOIN CHI_TIET_PHIEU_NHAP ct ON ct.ma_phieu_nhap = pn.ma_phieu_nhap
         JOIN NHA_CUNG_CAP ncc       ON ncc.ma_ncc = pn.ma_ncc
         WHERE pn.ngay_nhap BETWEEN ? AND ?
         GROUP BY DATEFROMPARTS(YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap), 1), ncc.ma_ncc, ncc.ten_ncc
         ORDER BY thang DESC, tong_tien_nhap DESC`,
        [tuNgay, denNgay]
      ),
      // FR36: Lượt mượn theo đối tượng độc giả và khoa/bộ môn/đơn vị
      truyVan(
        `SELECT dt.loai_doc_gia,
                ISNULL(dt.ten_don_vi, 'Chưa khai báo') AS don_vi,
                COUNT(*) AS so_luot_muon,
                COUNT(DISTINCT pm.ma_phieu_muon) AS so_phieu_muon,
                COUNT(DISTINCT pm.ma_doc_gia) AS so_doc_gia_muon
         FROM PHIEU_MUON pm
         JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon = pm.ma_phieu_muon
         JOIN (
           SELECT ma_nguoi_dung, 'sinh viên' AS loai_doc_gia, khoa AS ten_don_vi FROM SINH_VIEN
           UNION ALL
           SELECT ma_nguoi_dung, 'giảng viên' AS loai_doc_gia, bo_mon AS ten_don_vi FROM GIANG_VIEN
           UNION ALL
           SELECT ma_nguoi_dung, 'nhân viên khác' AS loai_doc_gia, don_vi_cong_tac AS ten_don_vi FROM NHAN_VIEN_KHAC
         ) AS dt ON dt.ma_nguoi_dung = pm.ma_doc_gia
         WHERE pm.ngay_muon BETWEEN ? AND ?
         GROUP BY dt.loai_doc_gia, ISNULL(dt.ten_don_vi, 'Chưa khai báo')
         ORDER BY dt.loai_doc_gia, so_luot_muon DESC, don_vi`,
        [tuNgay, denNgay]
      ),
    ]);

    res.render('bao-cao', {
      tieuDe: 'Báo cáo thống kê',
      tuNgay,
      denNgay,
      topMuonTheoTheLoai,
      docGiaQuaHan,
      tienPhatTheoThang,
      tienNhapTheoNcc,
      luotMuonTheoDoiTuong,
    });
  } catch (err) {
    next(err);
  }
});

// Thủ tục 2.3.b: Xử lý hết hạn giữ chỗ (sp_het_han_giu_cho) từ giao diện quản trị M10
router.post('/bao-cao/het-han-giu-cho', ...quyenQuanTri, async (req, res) => {
  const ngayXetRaw = String(req.body.ngay_xet || '').trim();
  const ngayXet = /^\d{4}-\d{2}-\d{2}$/.test(ngayXetRaw)
    ? `${ngayXetRaw} 23:59:59`
    : new Date().toISOString().slice(0, 19).replace('T', ' ');
  try {
    await goiThuTuc('sp_het_han_giu_cho', [ngayXet]);
    datThongBao(req, 'ok', `Đã chạy thủ tục xử lý hết hạn giữ chỗ tại mốc ${ngayXet}.`);
  } catch (err) {
    datThongBao(req, 'loi', thongBaoLoi(err));
  }
  res.redirect('/bao-cao');
});

module.exports = router;
