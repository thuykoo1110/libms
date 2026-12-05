// Linh - M08 Phiếu phạt (FR18-FR20).
// Trigger 1: trg_d_phieu_phat (BR17, BR19, BR35).
// Thêm/thu/hủy dùng thủ tục nghiệp vụ; xóa trực tiếp chỉ để kiểm tra trigger bảo vệ phiếu đã thu.
const express = require('express');
const { truyVan, goiThuTuc, thongBaoLoi } = require('../db');
const { canDangNhap, canQuyen, datThongBao } = require('../middleware');
const { layMaMoi } = require('../lib/ma_tu_dong');

const router = express.Router();
const QUYEN = [canDangNhap, canQuyen('can_bo')];
const s = (v) => String(v == null ? '' : v).trim();
const TRANG_THAI = ['chưa thu','đã thu','đã hủy'];

async function thaoTac(req,res,ok,chay) {
  try { await chay(); datThongBao(req,'ok',ok); }
  catch (err) { datThongBao(req,'loi',thongBaoLoi(err)); }
  const tt = TRANG_THAI.includes(s(req.body.trang_thai)) ? s(req.body.trang_thai) : '';
  res.redirect('/phieu-phat' + (tt ? '?trang_thai=' + encodeURIComponent(tt) : ''));
}

router.get('/phieu-phat', ...QUYEN, async (req,res,next) => {
  try {
    const tt = TRANG_THAI.includes(s(req.query.trang_thai)) ? s(req.query.trang_thai) : '';
    const [phieu,tong] = await Promise.all([
      truyVan(
        `SELECT p.ma_phieu_phat,p.loai_phat,p.so_tien,p.ngay_lap,p.trang_thai,
                pm.ma_doc_gia,CONCAT_WS(' ',nd.ho,nd.ten_dem,nd.ten) AS ho_ten,
                p.ma_phieu_muon,p.stt_chi_tiet,p.ngay_thu,p.phuong_thuc_thu,p.ma_nv_thu,p.ly_do_huy,
                ct.ma_tai_lieu,ct.so_thu_tu_ban_sao,tl.tieu_de,
                CONCAT(ct.ma_tai_lieu, ':', ct.so_thu_tu_ban_sao) AS ma_vach_hien_thi
         FROM PHIEU_PHAT p
         JOIN PHIEU_MUON pm ON pm.ma_phieu_muon=p.ma_phieu_muon
         JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung=pm.ma_doc_gia
         JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon=p.ma_phieu_muon AND ct.stt=p.stt_chi_tiet
         JOIN TAI_LIEU tl ON tl.ma_tai_lieu=ct.ma_tai_lieu
         WHERE ?='' OR p.trang_thai=?
         ORDER BY p.ngay_lap DESC,p.ma_phieu_phat DESC`,[tt,tt]),
      truyVan(
        `SELECT COALESCE(SUM(CASE WHEN trang_thai='chưa thu' THEN so_tien END),0) AS no_phat,
                COALESCE(SUM(CASE WHEN trang_thai='đã thu' THEN so_tien END),0) AS da_thu
         FROM PHIEU_PHAT`)
    ]);
    res.render('linh-m08',{tieuDe:'M08 - Phiếu phạt',tt,trangThai:TRANG_THAI,phieu,tong:tong[0]||{no_phat:0,da_thu:0}});
  } catch(err) { next(err); }
});

// INSERT: thủ tục lập phiếu tính tiền theo nghiệp vụ; trigger kiểm tra trạng thái phiếu mới.
router.post('/phieu-phat/lap', ...QUYEN, (req,res) =>
  thaoTac(req,res,'Đã lập phiếu phạt.',async()=>{
    const [ma] = await layMaMoi('PHIEU_PHAT','ma_phieu_phat','PP',3);
    const muc = s(req.body.muc_hu_hong)==='' ? null : Number(req.body.muc_hu_hong);
    await goiThuTuc('sp_lap_phieu_phat',[
      ma,s(req.body.ma_phieu_muon),Number(req.body.stt_chi_tiet),
      s(req.body.loai_phat),muc,req.session.user.ma
    ]);
  }));

// UPDATE: hai thủ tục thay đổi trạng thái phiếu theo BR17/BR35.
router.post('/phieu-phat/thu', ...QUYEN, (req,res) =>
  thaoTac(req,res,'Đã ghi nhận thu phạt.',async()=>{
    await goiThuTuc('sp_thu_phat',[s(req.body.ma_phieu_phat),req.session.user.ma,s(req.body.phuong_thuc)]);
  }));

router.post('/phieu-phat/huy', ...QUYEN, (req,res) =>
  thaoTac(req,res,'Đã hủy phiếu phạt.',async()=>{
    if (!s(req.body.ly_do)) throw new Error('Cần nhập lý do hủy phiếu (BR35).');
    await goiThuTuc('sp_huy_phieu_phat',[s(req.body.ma_phieu_phat),req.session.user.ma,s(req.body.ly_do)]);
  }));

// DELETE: phiếu chưa thu có thể xóa nếu không bị tham chiếu; trigger trg_d_phieu_phat
// bắt buộc từ chối xóa phiếu đã thu bằng BR19.
router.post('/phieu-phat/xoa', ...QUYEN, (req,res) =>
  thaoTac(req,res,'Đã xóa phiếu chưa thu.',async()=>{
    await truyVan('DELETE FROM PHIEU_PHAT WHERE ma_phieu_phat=?',[s(req.body.ma_phieu_phat)]);
  }));

module.exports = router;
