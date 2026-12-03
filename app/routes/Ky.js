const router = require('express').Router();
const {canDangNhap,canQuyen,datThongBao} = require('../middleware');
const {truyVan,goiThuTuc,thongBaoLoi} = require('../db');
const {bamMatKhau} = require('../lib/xacthuc');
const cauHinh = [canDangNhap,canQuyen('quan_tri')];
const dangKy = [canDangNhap,canQuyen('can_bo')];
const phamVi = {tat_ca:'Tất cả', sinh_vien:'Sinh viên',giang_vien:'Giảng viên',nhan_vien_khac:'Nhân viên khác',ca_sang:'Ca sáng',ca_chieu:'Ca chiều',ca_toi:'Ca tối'};
router.get('/cau-hinh', ...cauHinh, async (req,res,next) => {
  try {
    const rows = await truyVan('SELECT * FROM THAM_SO_HE_THONG ORDER BY pham_vi_ap_dung,ma_tham_so');
    res.render('ky-cau-hinh',{tieuDe:'Cấu hình quy định',rows,phamVi});
  } catch(e){next(e);}
});
const thaoTac = {them:'sp_them_tham_so',sua:'sp_cap_nhat_tham_so',xoa:'sp_xoa_tham_so'};
router.post('/cau-hinh', ...cauHinh, async (req,res) => {
  const {action,ma,pv,gt,dv,mo_ta} = req.body;
  if (!Object.hasOwn(thaoTac,action) || !Object.hasOwn(phamVi,pv) || typeof ma!=='string' || !ma.trim() || ma.length>30) return res.sendStatus(400);
  if (action!=='xoa' && (typeof gt!=='string' || !gt.trim() || gt.length>20 || (mo_ta||'').length>255 || (dv||'').length>30)) return res.sendStatus(400);
  const args = [req.session.user.ma,ma,pv];
  if(action!=='xoa') args.push(gt);
  if(action==='them') args.push(dv||null);
  if(action!=='xoa') args.push(mo_ta||null);
  try {
    await goiThuTuc(thaoTac[action],args);
    datThongBao(req,'ok','Đã lưu thay đổi.');
  } catch(e){datThongBao(req,'loi',thongBaoLoi(e));}
  res.redirect('/cau-hinh');
});
const fields = [
 ['ho','Họ',50,true],['dem','Tên đệm',50],['ten','Tên',50,true],['sinh','Ngày sinh',10,false,'date'],
 ['email','Email',100,true,'email'],['login','Tên đăng nhập',50,true],['mk','Mật khẩu',128,true,'password'],
 ['ma','Mã sinh viên, giảng viên hoặc nhân viên',20,true],['donvi','Khoa, bộ môn hoặc đơn vị công tác',150],
 ['lop','Lớp (bắt buộc với sinh viên)',30],['sdt','Số điện thoại',16],['nha','Số nhà',20],['duong','Đường',100],
 ['xa','Phường, xã',100],['tinh','Tỉnh, thành phố',50]
];
router.get('/dang-ky-doc-gia', ...dangKy,(req,res)=>res.render('ky-dang-ky',{tieuDe:'Đăng ký độc giả',fields}));
router.post('/dang-ky-doc-gia', ...dangKy, async (req,res)=>{
  const b={};
  for(const [key,label,max,required] of fields){
    const raw=req.body[key] || '';
    if(typeof raw!=='string') return res.sendStatus(400);
    b[key]=(key==='mk'?raw:raw.trim())||null;
    if((required && !b[key]) || raw.length>max || (key==='mk' && raw.length<8)){
      datThongBao(req,'loi','Kiểm tra trường '+label+'. Mật khẩu cần ít nhất 8 ký tự.');
      return res.redirect('/dang-ky-doc-gia');
    }
  }
  try {
    const [[the]]=await goiThuTuc('sp_dang_ky_doc_gia',[req.session.user.ma,b.ho,b.dem,b.ten,b.sinh,b.email,b.login,bamMatKhau(b.mk),req.body.loai,b.ma,b.donvi,b.lop,b.sdt,b.nha,b.duong,b.xa,b.tinh]);
    datThongBao(req,'ok','Đã cấp thẻ '+the.so_the+', hết hạn ngày '+the.het_han+'.');
  } catch(e){datThongBao(req,'loi',thongBaoLoi(e));}
  res.redirect('/dang-ky-doc-gia');
});
module.exports=router;
