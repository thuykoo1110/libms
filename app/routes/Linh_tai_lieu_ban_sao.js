// Linh - M06 Tài liệu và bản sao (FR23, FR24).
// Màn hình hỗ trợ thêm tài liệu, thêm/cập nhật/xóa bản sao. Việc cập nhật bản sao
// đi qua sp_cap_nhat_ban_sao; trigger/ràng buộc SQL Server vẫn là nơi kiểm tra BR26/32/36.
const express = require('express');
const { truyVan, goiThuTuc, thongBaoLoi } = require('../db');
const { canDangNhap, canQuyen, datThongBao } = require('../middleware');
const { layMaMoi } = require('../lib/ma_tu_dong');

const router = express.Router();
const QUYEN = [canDangNhap, canQuyen('can_bo')];
const s = (v) => String(v == null ? '' : v).trim();
const nullNeuRong = (v) => s(v) === '' ? null : s(v);
const danhSach = (v) => (Array.isArray(v) ? v : (v ? [v] : [])).map(s).filter(Boolean);
const veLai = (res, ma = '') => res.redirect('/quan-ly-tai-lieu' + (ma ? '?tl=' + encodeURIComponent(ma) : ''));

router.get('/quan-ly-tai-lieu', ...QUYEN, async (req, res, next) => {
  try {
    const q = s(req.query.q);
    const chon = s(req.query.tl);
    const taiLieu = await truyVan(
      `SELECT TOP 100 tl.ma_tai_lieu,tl.tieu_de,tl.loai_tai_lieu,tl.trang_thai_phuc_vu,
              tl.isbn,tl.nam_xuat_ban,tl.so_trang,tl.ngon_ngu,tl.gia_bia,
              nxb.ten_nxb,
              (SELECT COUNT(*) FROM BAN_SAO b WHERE b.ma_tai_lieu=tl.ma_tai_lieu) AS so_ban_sao,
              (SELECT STRING_AGG(CONCAT_WS(' ',tg.ho,tg.ten_dem,tg.ten), ', ')
                 FROM VIET v JOIN TAC_GIA tg ON tg.ma_tac_gia=v.ma_tac_gia
                WHERE v.ma_tai_lieu=tl.ma_tai_lieu) AS danh_sach_tac_gia,
              (SELECT STRING_AGG(tl2.ten_the_loai, ', ')
                 FROM THUOC th JOIN THE_LOAI tl2 ON tl2.ma_the_loai=th.ma_the_loai
                WHERE th.ma_tai_lieu=tl.ma_tai_lieu) AS danh_sach_the_loai
       FROM TAI_LIEU tl LEFT JOIN NHA_XUAT_BAN nxb ON nxb.ma_nxb=tl.ma_nxb
       WHERE ?='' OR tl.tieu_de LIKE '%' + ? + '%' OR tl.ma_tai_lieu=?
       ORDER BY tl.ma_tai_lieu`, [q, q, q]);
    let banSao = [];
    if (chon) {
      banSao = await truyVan(
        `SELECT b.ma_tai_lieu,b.so_thu_tu_ban_sao,
                CONCAT(b.ma_tai_lieu, ':', b.so_thu_tu_ban_sao) AS ma_vach_hien_thi,
                b.tinh_trang,b.ma_khu_vuc,kv.ten_khu_vuc,kv.loai_khu_vuc,
                b.vi_tri_ke,b.ngay_nhap
         FROM BAN_SAO b JOIN KHU_VUC kv ON kv.ma_khu_vuc=b.ma_khu_vuc
         WHERE b.ma_tai_lieu=? ORDER BY b.so_thu_tu_ban_sao`, [chon]);
    }
    const [khuVuc,tacGia,theLoai,nxb] = await Promise.all([
      truyVan('SELECT ma_khu_vuc,ten_khu_vuc,loai_khu_vuc FROM KHU_VUC ORDER BY ma_khu_vuc'),
      truyVan(`SELECT ma_tac_gia,CONCAT_WS(' ',ho,ten_dem,ten) AS ten FROM TAC_GIA ORDER BY ma_tac_gia`),
      truyVan('SELECT ma_the_loai,ten_the_loai FROM THE_LOAI ORDER BY ma_the_loai'),
      truyVan('SELECT ma_nxb,ten_nxb FROM NHA_XUAT_BAN ORDER BY ma_nxb')
    ]);
    res.render('linh-m06', {
      tieuDe:'M06 - Tài liệu và bản sao', q, chon, taiLieu, banSao, khuVuc, tacGia, theLoai, nxb,
      tinhTrang:['sẵn sàng','đang mượn','đang giữ chỗ','hư hỏng','mất','thanh lý'],
      loaiTaiLieu:['sách in','giáo trình','luận văn','e-book']
    });
  } catch (err) { next(err); }
});

// FR23: thêm tài liệu cùng tác giả và thể loại trong một lần gọi thủ tục (BR37).
router.post('/quan-ly-tai-lieu/them', ...QUYEN, async (req, res) => {
  let ma = '';
  try {
    if (!s(req.body.tieu_de)) throw new Error('Cần nhập tiêu đề tài liệu.');
    if (!danhSach(req.body.ma_tac_gia).length || !danhSach(req.body.ma_the_loai).length)
      throw new Error('Mỗi tài liệu cần ít nhất một tác giả và một thể loại (BR37).');
    [ma] = await layMaMoi('TAI_LIEU','ma_tai_lieu','TL',3);
    const so = (v) => s(v) === '' ? null : Number(v);
    const dsTacGia = JSON.stringify(danhSach(req.body.ma_tac_gia).map((maTacGia, i) => ({
      ma_tac_gia: maTacGia, vai_tro: i === 0 ? 'tác giả chính' : 'đồng tác giả', thu_tu_tac_gia: i + 1
    })));
    await goiThuTuc('sp_them_tai_lieu', [
      req.session.user.ma, ma, nullNeuRong(req.body.isbn), s(req.body.tieu_de),
      so(req.body.nam_xuat_ban), 1, so(req.body.so_trang), s(req.body.ngon_ngu) || 'Tiếng Việt',
      s(req.body.loai_tai_lieu), so(req.body.gia_bia), nullNeuRong(req.body.tom_tat),
      nullNeuRong(req.body.duong_dan_dien_tu), nullNeuRong(req.body.ma_nxb),
      dsTacGia, danhSach(req.body.ma_the_loai).join(','), nullNeuRong(req.body.tu_khoa)
    ]);
    datThongBao(req,'ok','Đã thêm tài liệu ' + ma + '.');
  } catch (err) {
    datThongBao(req,'loi',thongBaoLoi(err));
    ma = '';
  }
  veLai(res, ma);
});

// FR24: thêm bản sao; trigger trên BAN_SAO kiểm tra e-book, khu vực luận văn và trạng thái hợp lệ.
router.post('/quan-ly-tai-lieu/them-ban-sao', ...QUYEN, async (req, res) => {
  const ma = s(req.body.ma_tai_lieu);
  try {
    if (!ma || !s(req.body.ma_khu_vuc)) throw new Error('Cần chọn tài liệu và khu vực lưu bản sao.');
    await truyVan(
      `SET XACT_ABORT ON;
       BEGIN TRANSACTION;
       DECLARE @stt SMALLINT;
       SELECT @stt=ISNULL(MAX(so_thu_tu_ban_sao),0)+1
       FROM BAN_SAO WITH (UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=?;
       INSERT INTO BAN_SAO(ma_tai_lieu,so_thu_tu_ban_sao,tinh_trang,ngay_nhap,ma_khu_vuc,vi_tri_ke)
       VALUES(?,@stt,N'sẵn sàng',CAST(GETDATE() AS date),?,?);
       COMMIT TRANSACTION;`,
      [ma,ma,s(req.body.ma_khu_vuc),nullNeuRong(req.body.vi_tri_ke)]);
    datThongBao(req,'ok','Đã thêm bản sao mới.');
  } catch (err) { datThongBao(req,'loi',thongBaoLoi(err)); }
  veLai(res,ma);
});

// Cập nhật qua thủ tục của phần B; BR36 không cho sửa tay các chuyển trạng thái không hợp lệ.
router.post('/quan-ly-tai-lieu/ban-sao', ...QUYEN, async (req, res) => {
  const ma = s(req.body.ma_tai_lieu);
  try {
    await goiThuTuc('sp_cap_nhat_ban_sao', [
      req.session.user.ma,ma,Number(req.body.so_thu_tu_ban_sao),
      nullNeuRong(req.body.tinh_trang_moi),nullNeuRong(req.body.ma_khu_vuc_moi),
      nullNeuRong(req.body.vi_tri_ke_moi)
    ]);
    datThongBao(req,'ok','Đã cập nhật bản sao.');
  } catch (err) { datThongBao(req,'loi',thongBaoLoi(err)); }
  veLai(res,ma);
});

// Chỉ xóa được bản sao chưa bị lịch sử mượn/nhập tham chiếu; FK và BR19 bảo vệ dữ liệu.
router.post('/quan-ly-tai-lieu/xoa-ban-sao', ...QUYEN, async (req, res) => {
  const ma = s(req.body.ma_tai_lieu);
  try {
    await truyVan('DELETE FROM BAN_SAO WHERE ma_tai_lieu=? AND so_thu_tu_ban_sao=?',
      [ma,Number(req.body.so_thu_tu_ban_sao)]);
    datThongBao(req,'ok','Đã xóa bản sao chưa phát sinh lịch sử tham chiếu.');
  } catch (err) { datThongBao(req,'loi',thongBaoLoi(err)); }
  veLai(res,ma);
});

module.exports = router;
