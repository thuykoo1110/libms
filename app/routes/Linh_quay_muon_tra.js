// Linh - M05 Quầy mượn trả (FR10, FR11, FR12, FR13, FR14, FR17).
// Nghiệp vụ chính được kiểm tra tại SQL Server qua các stored procedure.
// Trigger 2 trên CHI_TIET_PHIEU_MUON tự đồng bộ BAN_SAO/DAT_TRUOC khi ghi nhận trả hoặc mất/hư hỏng.
const express = require('express');
const { truyVan, goiThuTuc, thongBaoLoi } = require('../db');
const { canDangNhap, canQuyen, datThongBao } = require('../middleware');
const { layMaMoi } = require('../lib/ma_tu_dong');

const router = express.Router();
const QUYEN = [canDangNhap, canQuyen('can_bo')];
const s = (v) => String(v == null ? '' : v).trim();
const n = (v) => s(v) === '' ? null : Number(v);

function quayLai(res, docGia) {
  const id = s(docGia);
  return res.redirect('/quay-muon-tra' + (id ? '?doc_gia=' + encodeURIComponent(id) + '&ma_doc_gia=' + encodeURIComponent(id) : ''));
}

async function thaoTac(req, res, thongBaoOk, chay) {
  const docGia = s(req.body.doc_gia || req.body.doc_gia_muon);
  try {
    await chay();
    datThongBao(req, 'ok', thongBaoOk);
  } catch (err) {
    datThongBao(req, 'loi', thongBaoLoi(err));
  }
  return quayLai(res, docGia);
}

function chuyenDatetimeLocal(raw) {
  const value = s(raw);
  const m = /^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})$/.exec(value);
  if (!m) throw new Error('Thời điểm xét không hợp lệ.');
  const [, yy, mm, dd, hh, mi] = m;
  const date = new Date(Number(yy), Number(mm) - 1, Number(dd), Number(hh), Number(mi), 0);
  if (date.getFullYear() !== Number(yy) || date.getMonth() !== Number(mm) - 1 ||
      date.getDate() !== Number(dd) || date.getHours() !== Number(hh) || date.getMinutes() !== Number(mi)) {
    throw new Error('Ngày hoặc giờ xét không hợp lệ.');
  }
  return date;
}

function chuanHoaDanhSachBanSao(raw) {
  const ds = s(raw).replace(/[;\n\r]+/g, ',').split(',').map(x => x.trim()).filter(Boolean);
  if (!ds.length) throw new Error('Vui lòng nhập ít nhất một mã bản sao.');
  if (ds.some(x => !/^[A-Za-z0-9_-]{1,10}:\d{1,4}$/.test(x))) {
    throw new Error('Mã bản sao chưa đúng định dạng. Hãy nhập ma_tai_lieu:so_thu_tu, ví dụ TL001:1.');
  }
  if (new Set(ds.map(x => x.toUpperCase())).size !== ds.length) {
    throw new Error('Danh sách đang có mã bản sao bị lặp.');
  }
  return ds.join(',');
}

const SQL_TIM_DOC_GIA = `
SELECT TOP (30)
    nd.ma_nguoi_dung AS ma,
    CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten,
    nd.email,
    nd.trang_thai_tai_khoan,
    tv.so_the, tv.trang_thai AS trang_thai_the, tv.ngay_cap, tv.ngay_het_han,
    dbo.fn_c_loai_doc_gia(nd.ma_nguoi_dung) AS loai_doc_gia,
    dbo.fn_so_sach_dang_muon(nd.ma_nguoi_dung) AS dang_muon,
    dbo.fn_c_tham_so_so('SO_CUON_TOI_DA', dbo.fn_c_loai_doc_gia(nd.ma_nguoi_dung)) AS han_muc_muon,
    COALESCE((SELECT SUM(pp.so_tien)
              FROM PHIEU_PHAT pp
              JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = pp.ma_phieu_muon
              WHERE pm.ma_doc_gia = nd.ma_nguoi_dung AND pp.trang_thai = 'chưa thu'), 0) AS no_phat,
    dbo.fn_c_tham_so_so('NGUONG_NO_PHAT', 'tất cả') AS nguong_no_phat,
    (SELECT COUNT(*) FROM CHI_TIET_PHIEU_MUON ct
     JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
     WHERE pm.ma_doc_gia = nd.ma_nguoi_dung AND ct.ngay_tra_thuc_te IS NULL
       AND ct.han_tra < CAST(GETDATE() AS date)) AS so_dong_qua_han
FROM NGUOI_DUNG nd
JOIN DOC_GIA dg ON dg.ma_nguoi_dung = nd.ma_nguoi_dung
LEFT JOIN THE_THU_VIEN tv ON tv.ma_doc_gia = nd.ma_nguoi_dung
WHERE nd.ma_nguoi_dung = ? OR tv.so_the = ?
   OR CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) LIKE '%' + ? + '%'
ORDER BY CASE WHEN nd.ma_nguoi_dung = ? OR tv.so_the = ? THEN 0 ELSE 1 END,
         nd.ten, nd.ho`;

router.get('/quay-muon-tra', ...QUYEN, async (req, res, next) => {
  try {
    const tuKhoa = s(req.query.doc_gia);
    const maDocGiaChon = s(req.query.ma_doc_gia);
    let dsDocGia = [];
    let docGia = null;
    let dongMuon = [];

    if (tuKhoa) {
      dsDocGia = await truyVan(SQL_TIM_DOC_GIA, [tuKhoa, tuKhoa, tuKhoa, tuKhoa, tuKhoa]);
      if (maDocGiaChon) docGia = dsDocGia.find(x => x.ma === maDocGiaChon) || null;
      else if (dsDocGia.length === 1) docGia = dsDocGia[0];
    } else if (maDocGiaChon) {
      dsDocGia = await truyVan(SQL_TIM_DOC_GIA, [maDocGiaChon, maDocGiaChon, maDocGiaChon, maDocGiaChon, maDocGiaChon]);
      docGia = dsDocGia.find(x => x.ma === maDocGiaChon) || null;
    }

    if (docGia) {
      dongMuon = await truyVan(
        `SELECT ct.ma_phieu_muon, ct.stt, ct.ma_tai_lieu, ct.so_thu_tu_ban_sao,
                CONCAT(ct.ma_tai_lieu, ':', ct.so_thu_tu_ban_sao) AS ma_vach,
                tl.tieu_de, pm.ngay_muon, ct.han_tra, ct.so_lan_gia_han,
                ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
                bs.tinh_trang AS tinh_trang_ban_sao,
                CASE WHEN ct.ngay_tra_thuc_te IS NULL AND ct.han_tra < CAST(GETDATE() AS date)
                     THEN DATEDIFF(day, ct.han_tra, CAST(GETDATE() AS date)) ELSE 0 END AS so_ngay_qua_han
         FROM CHI_TIET_PHIEU_MUON ct
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
         JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
         LEFT JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu
                            AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
         WHERE pm.ma_doc_gia = ?
           AND (ct.ngay_tra_thuc_te IS NULL OR ct.tinh_trang_khi_tra = 'mất')
         ORDER BY CASE WHEN ct.ngay_tra_thuc_te IS NULL THEN 0 ELSE 1 END,
                  ct.han_tra, pm.ngay_muon DESC, ct.ma_phieu_muon, ct.stt`, [docGia.ma]);
    }

    const tuKhoaQuaHan = s(req.query.qua_han);
    const [datTruoc, quaHan, sanSang, thongKe] = await Promise.all([
      truyVan(
        `SELECT TOP (100) dt.ma_dat_truoc, dt.ma_doc_gia,
                CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten, tv.so_the,
                dt.ma_tai_lieu, tl.tieu_de, dt.ngay_dat, dt.han_nhan, dt.trang_thai,
                dt.ma_tai_lieu_giu_cho, dt.so_thu_tu_giu_cho,
                CASE WHEN dt.ma_tai_lieu_giu_cho IS NOT NULL
                     THEN CONCAT(dt.ma_tai_lieu_giu_cho, ':', dt.so_thu_tu_giu_cho) END AS ma_vach_giu_cho
         FROM DAT_TRUOC dt
         JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = dt.ma_doc_gia
         LEFT JOIN THE_THU_VIEN tv ON tv.ma_doc_gia = dt.ma_doc_gia
         JOIN TAI_LIEU tl ON tl.ma_tai_lieu = dt.ma_tai_lieu
         WHERE dt.trang_thai IN ('đang chờ', 'sẵn sàng nhận')
         ORDER BY CASE WHEN dt.trang_thai = 'sẵn sàng nhận' THEN 0 ELSE 1 END,
                  dt.ngay_dat, dt.ma_dat_truoc`),
      truyVan(
        `SELECT TOP (100) pm.ma_phieu_muon, ct.stt, pm.ma_doc_gia,
                CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten, tv.so_the,
                nd.email, ct.ma_tai_lieu, ct.so_thu_tu_ban_sao,
                CONCAT(ct.ma_tai_lieu, ':', ct.so_thu_tu_ban_sao) AS ma_vach,
                tl.tieu_de, pm.ngay_muon, ct.han_tra,
                DATEDIFF(day, ct.han_tra, CAST(GETDATE() AS date)) AS so_ngay_qua_han
         FROM CHI_TIET_PHIEU_MUON ct
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
         JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pm.ma_doc_gia
         LEFT JOIN THE_THU_VIEN tv ON tv.ma_doc_gia = pm.ma_doc_gia
         JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
         WHERE ct.ngay_tra_thuc_te IS NULL
           AND ct.han_tra < CAST(GETDATE() AS date)
           AND (? = '' OR pm.ma_doc_gia LIKE '%' + ? + '%'
                OR tv.so_the LIKE '%' + ? + '%'
                OR pm.ma_phieu_muon LIKE '%' + ? + '%'
                OR CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) LIKE '%' + ? + '%'
                OR CONCAT(ct.ma_tai_lieu, ':', ct.so_thu_tu_ban_sao) LIKE '%' + ? + '%')
         ORDER BY ct.han_tra, pm.ma_doc_gia, pm.ma_phieu_muon, ct.stt`,
        [tuKhoaQuaHan, tuKhoaQuaHan, tuKhoaQuaHan, tuKhoaQuaHan, tuKhoaQuaHan, tuKhoaQuaHan]),
      truyVan(
        `SELECT TOP (25) bs.ma_tai_lieu, bs.so_thu_tu_ban_sao,
                CONCAT(bs.ma_tai_lieu, ':', bs.so_thu_tu_ban_sao) AS ma_vach,
                tl.tieu_de, bs.vi_tri_ke, kv.ten_khu_vuc
         FROM BAN_SAO bs
         JOIN TAI_LIEU tl ON tl.ma_tai_lieu = bs.ma_tai_lieu
         JOIN KHU_VUC kv ON kv.ma_khu_vuc = bs.ma_khu_vuc
         WHERE bs.tinh_trang = 'sẵn sàng'
           AND kv.loai_khu_vuc = 'mượn về'
           AND tl.trang_thai_phuc_vu = 'đang phục vụ'
           AND tl.loai_tai_lieu <> 'e-book'
         ORDER BY bs.ma_tai_lieu, bs.so_thu_tu_ban_sao`),
      truyVan(
        `SELECT
           (SELECT COUNT(*) FROM CHI_TIET_PHIEU_MUON WHERE ngay_tra_thuc_te IS NULL) AS dang_luu_thong,
           (SELECT COUNT(*) FROM CHI_TIET_PHIEU_MUON WHERE ngay_tra_thuc_te IS NULL AND han_tra < CAST(GETDATE() AS date)) AS qua_han,
           (SELECT COUNT(*) FROM DAT_TRUOC WHERE trang_thai = 'đang chờ') AS dat_truoc_cho,
           (SELECT COUNT(*) FROM DAT_TRUOC WHERE trang_thai = 'sẵn sàng nhận') AS san_sang_nhan`)
    ]);

    res.render('linh-m05', {
      tieuDe: 'M05 - Quầy mượn trả', tuKhoa, maDocGiaChon, dsDocGia, docGia, dongMuon,
      datTruoc, quaHan, tuKhoaQuaHan, sanSang, thongKe
    });
  } catch (err) { next(err); }
});

// FR10: một phiếu mượn có thể gồm nhiều mã bản sao. SQL procedure kiểm tra BR05/06/08/09/10/34.
router.post('/quay-muon-tra/muon', ...QUYEN, (req, res) =>
  thaoTac(req, res, 'Đã lập phiếu mượn.', async () => {
    const maDocGia = s(req.body.doc_gia_muon || req.body.doc_gia);
    const dsBanSao = chuanHoaDanhSachBanSao(req.body.danh_sach_ban_sao);
    if (!maDocGia) throw new Error('Vui lòng chọn độc giả trước khi lập phiếu mượn.');
    const [maPhieu] = await layMaMoi('PHIEU_MUON', 'ma_phieu_muon', 'PM', 3);
    await goiThuTuc('sp_lap_phieu_muon', [
      maPhieu, maDocGia, req.session.user.ma, dsBanSao, null, s(req.body.ghi_chu) || null
    ]);
  }));

// FR11: thủ tục ghi nhận trả; Trigger 2 đồng bộ tình trạng bản sao và phân bổ hàng đợi.
router.post('/quay-muon-tra/tra', ...QUYEN, (req, res) =>
  thaoTac(req, res, 'Đã ghi nhận trả sách.', async () => {
    const stt = Number(req.body.stt);
    if (!Number.isInteger(stt) || stt < 1) throw new Error('Dòng chi tiết phiếu mượn không hợp lệ.');
    const [maPhat] = await layMaMoi('PHIEU_PHAT', 'ma_phieu_phat', 'PP', 3);
    await goiThuTuc('sp_ghi_nhan_tra', [s(req.body.ma_phieu_muon), stt, req.session.user.ma, null, maPhat]);
  }));

// FR12: thủ tục tự kiểm tra số lượt gia hạn, quá hạn, đặt trước, thẻ và nợ phạt.
router.post('/quay-muon-tra/gia-han', ...QUYEN, (req, res) =>
  thaoTac(req, res, 'Đã gia hạn tài liệu.', async () => {
    const stt = Number(req.body.stt);
    if (!Number.isInteger(stt) || stt < 1) throw new Error('Dòng chi tiết phiếu mượn không hợp lệ.');
    await goiThuTuc('sp_gia_han', [s(req.body.ma_phieu_muon), stt, req.session.user.ma, null]);
  }));

// FR13: báo mất/hư hỏng; SQL procedure lập phiếu phạt và Trigger 2 cập nhật bản sao.
router.post('/quay-muon-tra/bao-mat-hu-hong', ...QUYEN, (req, res) =>
  thaoTac(req, res, 'Đã ghi nhận mất/hư hỏng và xử lý phiếu phạt.', async () => {
    const stt = Number(req.body.stt);
    const tinhTrang = s(req.body.tinh_trang);
    const mucHuHong = n(req.body.muc_hu_hong);
    if (!Number.isInteger(stt) || stt < 1) throw new Error('Dòng chi tiết phiếu mượn không hợp lệ.');
    if (!['mất', 'hư hỏng'].includes(tinhTrang)) throw new Error('Chỉ được chọn tình trạng mất hoặc hư hỏng.');
    if (tinhTrang === 'hư hỏng' && (mucHuHong === null || !Number.isFinite(mucHuHong) || mucHuHong < 0)) {
      throw new Error('Vui lòng nhập mức phạt hư hỏng hợp lệ.');
    }
    const [maPhatMatHu, maPhatQuaHan] = await layMaMoi('PHIEU_PHAT', 'ma_phieu_phat', 'PP', 3, 2);
    await goiThuTuc('sp_bao_mat_hu_hong', [
      s(req.body.ma_phieu_muon), stt, tinhTrang, req.session.user.ma,
      maPhatMatHu, mucHuHong, maPhatQuaHan, null
    ]);
  }));

// FR13/BR35: ghi nhận độc giả mang trả lại bản sao đã báo mất.
router.post('/quay-muon-tra/tim-lai', ...QUYEN, (req, res) =>
  thaoTac(req, res, 'Đã ghi nhận tìm lại bản sao.', async () => {
    const stt = Number(req.body.stt);
    if (!Number.isInteger(stt) || stt < 1) throw new Error('Dòng chi tiết phiếu mượn không hợp lệ.');
    const [maPhat] = await layMaMoi('PHIEU_PHAT', 'ma_phieu_phat', 'PP', 3);
    await goiThuTuc('sp_tim_lai_ban_sao', [s(req.body.ma_phieu_muon), stt, req.session.user.ma, null, maPhat]);
  }));

// FR17: thao tác xét giữ chỗ thủ công để demo; bản triển khai cần lịch chạy tự động hằng ngày.
router.post('/quay-muon-tra/xu-ly-het-han', ...QUYEN, (req, res) =>
  thaoTac(req, res, 'Đã chạy xử lý giữ chỗ hết hạn.', async () => {
    const ngayXet = chuyenDatetimeLocal(req.body.ngay_xet);
    await goiThuTuc('sp_het_han_giu_cho', [ngayXet]);
  }));

module.exports = router;
