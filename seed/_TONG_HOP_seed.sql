-- ======================================================================
-- FILE TỔNG HỢP thư mục seed/  (CHỈ ĐỂ TRA CỨU: Ctrl+F)
-- Bản chép lại từ các file gốc. Sửa code thì sửa ở file gốc.
-- F5 cả file sẽ KHÔNG chạy gì (SET NOEXEC ON). Muốn chạy một đoạn:
-- bôi đen đúng đoạn đó (gồm cả khối từ CREATE đến trước GO) rồi F5.
-- ======================================================================
SET NOEXEC ON;
GO

/* MỤC LỤC (số dòng trong file này, bấm Ctrl+G để nhảy tới)
  [A_nguoi_dung.sql]  dòng 54
      dòng 63     Dữ liệu NGUOI_DUNG
      dòng 124    Dữ liệu NGUOI_DUNG_SDT
      dòng 199    Dữ liệu DIA_CHI_LIEN_HE
      dòng 273    Dữ liệu DOC_GIA
      dòng 326    Dữ liệu SINH_VIEN
      dòng 359    Dữ liệu GIANG_VIEN
      dòng 372    Dữ liệu NHAN_VIEN_KHAC
      dòng 385    Dữ liệu NHAN_VIEN
      dòng 401    Dữ liệu THE_THU_VIEN
      dòng 455    Dữ liệu THAM_SO_HE_THONG
  [B_tai_lieu.sql]  dòng 506
      dòng 513    Dữ liệu THE_LOAI
      dòng 532    Dữ liệu NHA_XUAT_BAN
      dòng 542    Dữ liệu NXB_SDT
      dòng 549    Dữ liệu TAC_GIA
      dòng 588    Dữ liệu TAI_LIEU
      dòng 633    Dữ liệu VIET
      dòng 687    Dữ liệu THUOC
      dòng 734    Dữ liệu TAI_LIEU_TU_KHOA
      dòng 783    Dữ liệu KHU_VUC
      dòng 794    Dữ liệu NHA_CUNG_CAP
      dòng 802    Dữ liệu NCC_SDT
      dòng 814    Dữ liệu PHIEU_NHAP
      dòng 825    Dữ liệu CHI_TIET_PHIEU_NHAP
      dòng 873    Dữ liệu BAN_SAO
  [C_muon_tra.sql]  dòng 1044
      dòng 1050   Dữ liệu PHIEU_MUON
      dòng 1099   Dữ liệu CHI_TIET_PHIEU_MUON
  [D_dat_truoc_phat.sql]  dòng 1174
      dòng 1195   Dữ liệu DAT_TRUOC
      dòng 1215   Dữ liệu PHIEU_PHAT
      dòng 1226   Dữ liệu DANH_GIA
  [E_ca_truc_thong_ke.sql]  dòng 1268
      dòng 1288   Dữ liệu CA_TRUC
      dòng 1377   Dữ liệu PHAN_CONG
*/


-- ######################################################################
-- ##### NGUỒN: seed/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO

DECLARE @mk varchar(64) =
    LOWER(CONVERT(varchar(64), HASHBYTES('SHA2_256', 'LibMS@2026'), 2));

-- NGUOI_DUNG
--    ND001-ND010: nhân viên; ND011-ND040: sinh viên; ND041-ND050: giảng viên;
--    ND051-ND058: nhân viên khác. ND004, ND009 vừa là nhân viên vừa là độc giả
INSERT INTO NGUOI_DUNG (ma_nguoi_dung, ho, ten_dem, ten, gioi_tinh, ngay_sinh, email, ten_dang_nhap, mat_khau_ma_hoa, trang_thai_tai_khoan) VALUES
('ND001', 'Hồ', 'Tuấn', 'Việt', 'nam', '1998-06-21', 'viet.ho.nd001@libms.edu.vn', 'nv001', @mk, 'hoạt động'),
('ND002', 'Vũ', 'Hoàng', 'Vinh', 'nữ', '1982-01-20', 'vinh.vu.nd002@libms.edu.vn', 'nv002', @mk, 'hoạt động'),
('ND003', 'Hoàng', 'Hồng', 'Hương', 'nữ', '1993-03-10', 'huong.hoang.nd003@libms.edu.vn', 'nv003', @mk, 'hoạt động'),
('ND004', 'Dương', 'Bảo', 'Quyên', 'nữ', '1994-04-18', 'quyen.duong.nd004@libms.edu.vn', 'nv004', @mk, 'hoạt động'),
('ND005', 'Hoàng', 'Anh', 'Sơn', 'nam', '1989-02-17', 'son.hoang.nd005@libms.edu.vn', 'nv005', @mk, 'hoạt động'),
('ND006', 'Phạm', 'Thanh', 'Nhi', 'nữ', '1987-03-30', 'nhi.pham.nd006@libms.edu.vn', 'nv006', @mk, 'hoạt động'),
('ND007', 'Huỳnh', 'Gia', 'Sơn', 'nam', '1989-03-24', 'son.huynh.nd007@libms.edu.vn', 'nv007', @mk, 'hoạt động'),
('ND008', 'Đỗ', 'Khánh', 'Trinh', 'nữ', '1998-02-25', 'trinh.do.nd008@libms.edu.vn', 'nv008', @mk, 'khóa'),
('ND009', 'Võ', 'Tuấn', 'Sơn', 'nam', '1986-08-31', 'son.vo.nd009@libms.edu.vn', 'nv009', @mk, 'hoạt động'),
('ND010', 'Phan', 'Gia', 'Vinh', 'nam', '1980-07-18', 'vinh.phan.nd010@libms.edu.vn', 'nv010', @mk, 'khóa'),
('ND011', 'Vũ', 'Phương', 'Trinh', 'nữ', '2004-08-09', 'trinh.vu.nd011@libms.edu.vn', '2510001', @mk, 'hoạt động'),
('ND012', 'Phạm', 'Thu', 'Ngân', 'nữ', '2006-04-26', 'ngan.pham.nd012@libms.edu.vn', '2510002', @mk, 'hoạt động'),
('ND013', 'Hoàng', 'Khánh', 'Hân', 'nữ', '2005-12-15', 'han.hoang.nd013@libms.edu.vn', '2510003', @mk, 'hoạt động'),
('ND014', 'Huỳnh', NULL, 'Bình', 'nam', '2003-08-22', 'binh.huynh.nd014@libms.edu.vn', '2510004', @mk, 'hoạt động'),
('ND015', 'Dương', 'Phương', 'Oanh', 'nữ', '2005-08-29', 'oanh.duong.nd015@libms.edu.vn', '2510005', @mk, 'hoạt động'),
('ND016', 'Trần', 'Hoàng', 'Duy', 'nam', '2003-05-23', 'duy.tran.nd016@libms.edu.vn', '2510006', @mk, 'hoạt động'),
('ND017', 'Hoàng', 'Quốc', 'Phúc', NULL, '2006-03-28', 'phuc.hoang.nd017@libms.edu.vn', '2510007', @mk, 'hoạt động'),
('ND018', 'Hồ', 'Thu', 'Chi', 'nữ', '2003-03-30', 'chi.ho.nd018@libms.edu.vn', '2510008', @mk, 'hoạt động'),
('ND019', 'Võ', 'Văn', 'Tín', 'nam', '2003-07-12', 'tin.vo.nd019@libms.edu.vn', '2510009', @mk, 'hoạt động'),
('ND020', 'Hoàng', 'Đức', 'Kiệt', 'nam', '2006-12-17', 'kiet.hoang.nd020@libms.edu.vn', '2510010', @mk, 'hoạt động'),
('ND021', 'Dương', 'Anh', 'Thắng', 'nam', '2003-11-09', 'thang.duong.nd021@libms.edu.vn', '2510011', @mk, 'hoạt động'),
('ND022', 'Hồ', 'Văn', 'Huy', 'nam', '2004-09-14', 'huy.ho.nd022@libms.edu.vn', '2510012', @mk, 'hoạt động'),
('ND023', 'Đỗ', 'Thu', 'Hà', 'nữ', '2005-01-08', 'ha.do.nd023@libms.edu.vn', '2510013', @mk, 'hoạt động'),
('ND024', 'Đỗ', 'Thu', 'Uyên', 'nữ', '2004-08-21', 'uyen.do.nd024@libms.edu.vn', '2510014', @mk, 'hoạt động'),
('ND025', 'Hồ', 'Minh', 'Vinh', 'nam', '2006-03-25', 'vinh.ho.nd025@libms.edu.vn', '2510015', @mk, 'hoạt động'),
('ND026', 'Trần', 'Gia', 'Dũng', 'nam', '2004-02-21', 'dung.tran.nd026@libms.edu.vn', '2510016', @mk, 'hoạt động'),
('ND027', 'Vũ', 'Hữu', 'Tài', 'nam', '2005-04-09', 'tai.vu.nd027@libms.edu.vn', '2510017', @mk, 'hoạt động'),
('ND028', 'Trần', 'Văn', 'Khoa', 'nam', '2006-10-17', 'khoa.tran.nd028@libms.edu.vn', '2510018', @mk, 'hoạt động'),
('ND029', 'Phan', 'Hữu', 'Vinh', NULL, '2004-12-25', 'vinh.phan.nd029@libms.edu.vn', '2510019', @mk, 'hoạt động'),
('ND030', 'Dương', 'Thành', 'Trung', 'nam', '2006-09-23', 'trung.duong.nd030@libms.edu.vn', '2510020', @mk, 'hoạt động'),
('ND031', 'Võ', 'Gia', 'Đạt', 'nam', '2006-12-19', 'dat.vo.nd031@libms.edu.vn', '2510021', @mk, 'hoạt động'),
('ND032', 'Trần', 'Quốc', 'Thắng', 'nam', '2005-06-10', 'thang.tran.nd032@libms.edu.vn', '2510022', @mk, 'hoạt động'),
('ND033', 'Hồ', 'Thu', 'Hà', 'nữ', '2004-05-01', 'ha.ho.nd033@libms.edu.vn', '2510023', @mk, 'khóa'),
('ND034', 'Vũ', 'Thành', 'Vinh', 'nam', '2004-02-05', 'vinh.vu.nd034@libms.edu.vn', '2510024', @mk, 'hoạt động'),
('ND035', 'Lê', 'Minh', 'Bình', 'nam', '2006-12-02', 'binh.le.nd035@libms.edu.vn', '2510025', @mk, 'hoạt động'),
('ND036', 'Lê', 'Thanh', 'Giang', 'nữ', '2005-04-22', 'giang.le.nd036@libms.edu.vn', '2510026', @mk, 'hoạt động'),
('ND037', 'Huỳnh', 'Thu', 'Anh', 'nữ', '2006-03-16', 'anh.huynh.nd037@libms.edu.vn', '2510027', @mk, 'hoạt động'),
('ND038', 'Đặng', NULL, 'Tín', 'nam', '2006-06-06', 'tin.dang.nd038@libms.edu.vn', '2510028', @mk, 'hoạt động'),
('ND039', 'Trần', 'Thành', 'Phát', 'nam', '2003-08-27', 'phat.tran.nd039@libms.edu.vn', '2510029', @mk, 'hoạt động'),
('ND040', 'Vũ', 'Ngọc', 'Yến', 'nữ', '2004-02-15', 'yen.vu.nd040@libms.edu.vn', '2510030', @mk, 'hoạt động'),
('ND041', 'Vũ', 'Tuấn', 'Dũng', 'nam', '1975-02-11', 'dung.vu.nd041@libms.edu.vn', 'gv001', @mk, 'hoạt động'),
('ND042', 'Hoàng', 'Ngọc', 'My', 'nữ', '1987-05-13', 'my.hoang.nd042@libms.edu.vn', 'gv002', @mk, 'hoạt động'),
('ND043', 'Huỳnh', 'Thành', 'Long', 'nam', '1981-03-13', 'long.huynh.nd043@libms.edu.vn', 'gv003', @mk, 'hoạt động'),
('ND044', 'Lê', 'Khánh', 'Quyên', NULL, '1989-10-18', 'quyen.le.nd044@libms.edu.vn', 'gv004', @mk, 'hoạt động'),
('ND045', 'Huỳnh', 'Khánh', 'Vy', 'nữ', '1983-03-29', 'vy.huynh.nd045@libms.edu.vn', 'gv005', @mk, 'hoạt động'),
('ND046', 'Phạm', 'Bảo', 'Yến', 'nữ', '1991-10-26', 'yen.pham.nd046@libms.edu.vn', 'gv006', @mk, 'hoạt động'),
('ND047', 'Đặng', 'Khánh', 'Hạnh', 'nữ', '1983-10-13', 'hanh.dang.nd047@libms.edu.vn', 'gv007', @mk, 'hoạt động'),
('ND048', 'Lê', 'Minh', 'Long', 'nam', '1991-10-30', 'long.le.nd048@libms.edu.vn', 'gv008', @mk, 'hoạt động'),
('ND049', 'Đỗ', 'Bảo', 'Quyên', 'nữ', '1979-03-25', 'quyen.do.nd049@libms.edu.vn', 'gv009', @mk, 'hoạt động'),
('ND050', 'Phạm', 'Thành', 'Tín', 'nam', '1982-03-15', 'tin.pham.nd050@libms.edu.vn', 'gv010', @mk, 'hoạt động'),
('ND051', 'Trần', 'Hữu', 'Kiệt', 'nam', '1992-06-03', 'kiet.tran.nd051@libms.edu.vn', 'cb001', @mk, 'hoạt động'),
('ND052', 'Võ', 'Tuấn', 'Khang', 'nam', '1974-03-23', 'khang.vo.nd052@libms.edu.vn', 'cb002', @mk, 'hoạt động'),
('ND053', 'Nguyễn', 'Minh', 'Kiệt', 'nam', '1983-03-06', 'kiet.nguyen.nd053@libms.edu.vn', 'cb003', @mk, 'hoạt động'),
('ND054', 'Phan', 'Mai', 'Thủy', 'nữ', '1977-12-08', 'thuy.phan.nd054@libms.edu.vn', 'cb004', @mk, 'hoạt động'),
('ND055', 'Đỗ', 'Thanh', 'Yến', 'nữ', '1987-04-29', 'yen.do.nd055@libms.edu.vn', 'cb005', @mk, 'hoạt động'),
('ND056', 'Nguyễn', 'Phương', 'Ly', 'nữ', '1977-10-16', 'ly.nguyen.nd056@libms.edu.vn', 'cb006', @mk, 'hoạt động'),
('ND057', 'Trần', 'Hoàng', 'Nam', 'nam', '1995-08-11', 'nam.tran.nd057@libms.edu.vn', 'cb007', @mk, 'hoạt động'),
('ND058', 'Ngô', 'Văn', 'Phúc', 'nam', '1975-03-13', 'phuc.ngo.nd058@libms.edu.vn', 'cb008', @mk, 'hoạt động');

-- NGUOI_DUNG_SDT
INSERT INTO NGUOI_DUNG_SDT (ma_nguoi_dung, so_dien_thoai) VALUES
('ND001', '0986873561'),
('ND002', '0707323375'),
('ND003', '0700686243'),
('ND004', '0984266200'),
('ND004', '0901834595'),
('ND005', '0702443300'),
('ND006', '0974620408'),
('ND007', '0907775570'),
('ND008', '0915032096'),
('ND008', '0939569771'),
('ND009', '0937742821'),
('ND010', '0776851839'),
('ND011', '0938340524'),
('ND012', '0919826851'),
('ND012', '0989736113'),
('ND013', '0779522204'),
('ND014', '0700222058'),
('ND015', '0915839216'),
('ND016', '0908762619'),
('ND016', '0980693732'),
('ND017', '0810886573'),
('ND018', '0813014605'),
('ND019', '0984940553'),
('ND020', '0980747951'),
('ND020', '0704052463'),
('ND021', '0939173666'),
('ND022', '0976482594'),
('ND023', '0918633895'),
('ND024', '0986456468'),
('ND024', '0778495543'),
('ND025', '0701571800'),
('ND026', '0935224200'),
('ND027', '0986498257'),
('ND028', '0918493168'),
('ND028', '0777754862'),
('ND029', '0819414873'),
('ND030', '0912239575'),
('ND031', '0986775327'),
('ND032', '0977857600'),
('ND032', '0911180298'),
('ND033', '0978420697'),
('ND034', '0931617357'),
('ND035', '0908936341'),
('ND036', '0979186052'),
('ND036', '0918085636'),
('ND037', '0916201956'),
('ND038', '0819325674'),
('ND039', '0774454581'),
('ND040', '0814694944'),
('ND040', '0975930937'),
('ND041', '0779184475'),
('ND042', '0918935133'),
('ND043', '0815718005'),
('ND044', '0778759089'),
('ND044', '0900063618'),
('ND045', '0703565792'),
('ND046', '0911120632'),
('ND047', '0709980231'),
('ND048', '0908255695'),
('ND048', '0700567735'),
('ND049', '0818102961'),
('ND050', '0907142848'),
('ND051', '0973259986'),
('ND052', '0932193921'),
('ND052', '0972439863'),
('ND053', '0907937842'),
('ND054', '0814497637'),
('ND055', '0933922233'),
('ND056', '0901629798'),
('ND056', '0916232627'),
('ND057', '0812969237'),
('ND058', '0918026772');

-- DIA_CHI_LIEN_HE
INSERT INTO DIA_CHI_LIEN_HE (ma_nguoi_dung, loai_dia_chi, so_nha, duong, phuong_xa, tinh_thanh) VALUES
('ND001', 'thường trú', '76', 'Võ Văn Ngân', 'Phường 4', 'Long An'),
('ND002', 'thường trú', '78', 'Phạm Văn Đồng', 'Phường Hiệp Phú', 'Bình Dương'),
('ND002', 'tạm trú', '183/1', 'Lý Thường Kiệt', 'Phường Dĩ An', 'Thành phố Hồ Chí Minh'),
('ND003', 'thường trú', '220', 'Đường số 7', 'Phường Linh Trung', 'Bình Dương'),
('ND003', 'tạm trú', '167/1', 'Lê Văn Việt', 'Phường Dĩ An', 'Thành phố Hồ Chí Minh'),
('ND004', 'thường trú', '68', 'Phạm Văn Đồng', 'Phường Bình Thọ', 'Lâm Đồng'),
('ND005', 'thường trú', '100', 'Nguyễn Văn Cừ', 'Phường 12', 'Đồng Nai'),
('ND006', 'thường trú', '90', 'Lý Thường Kiệt', 'Phường Tân Phú', 'Thành phố Hồ Chí Minh'),
('ND007', 'thường trú', '2', 'Lý Thường Kiệt', 'Phường Dĩ An', 'Đồng Nai'),
('ND008', 'thường trú', '188', 'Nguyễn Văn Cừ', 'Phường Tân Phú', 'Long An'),
('ND009', 'thường trú', '114', 'Hoàng Diệu', 'Phường Tân Phú', 'Đắk Lắk'),
('ND010', 'thường trú', '229', 'Phạm Văn Đồng', 'Phường Hiệp Phú', 'Đồng Nai'),
('ND011', 'thường trú', '63', 'Lý Thường Kiệt', 'Phường Tân Phú', 'Thành phố Hồ Chí Minh'),
('ND012', 'thường trú', '209', 'Võ Văn Ngân', 'Phường Tân Phú', 'Lâm Đồng'),
('ND012', 'tạm trú', '152/22', 'Võ Văn Ngân', 'Phường Bình Thọ', 'Thành phố Hồ Chí Minh'),
('ND013', 'thường trú', '73', 'Trần Hưng Đạo', 'Phường 4', 'Thành phố Hồ Chí Minh'),
('ND014', 'thường trú', '177', 'Nguyễn Văn Cừ', 'Phường Tân Phú', 'Lâm Đồng'),
('ND015', 'thường trú', '53', 'Lý Thường Kiệt', 'Phường Bình Thọ', 'Bình Dương'),
('ND015', 'tạm trú', '238/26', 'Lê Văn Việt', 'Phường Linh Trung', 'Thành phố Hồ Chí Minh'),
('ND016', 'thường trú', '181', 'Lý Thường Kiệt', 'Phường Linh Trung', 'Đồng Nai'),
('ND017', 'thường trú', '92', 'Cách Mạng Tháng Tám', 'Phường 7', 'Long An'),
('ND018', 'thường trú', '174', 'Đường số 7', 'Phường 4', 'Thành phố Hồ Chí Minh'),
('ND018', 'tạm trú', '202/18', 'Lê Văn Việt', 'Phường Linh Trung', 'Thành phố Hồ Chí Minh'),
('ND019', 'thường trú', '218', 'Nguyễn Văn Cừ', 'Phường Dĩ An', 'Lâm Đồng'),
('ND020', 'thường trú', '162', 'Lê Văn Việt', 'Phường Bình Thọ', 'Bình Dương'),
('ND021', 'thường trú', '65', 'Hoàng Diệu', 'Phường 12', 'Lâm Đồng'),
('ND021', 'tạm trú', '101/15', 'Nguyễn Thị Minh Khai', 'Phường Tân Phú', 'Thành phố Hồ Chí Minh'),
('ND022', 'thường trú', '214', 'Nguyễn Văn Cừ', 'Phường 4', 'Thành phố Hồ Chí Minh'),
('ND023', 'thường trú', '1', 'Nguyễn Thị Minh Khai', 'Phường 4', 'Đắk Lắk'),
('ND024', 'thường trú', '128', 'Nguyễn Văn Cừ', 'Phường 12', 'Thành phố Hồ Chí Minh'),
('ND024', 'tạm trú', '207/14', 'Cách Mạng Tháng Tám', 'Phường Linh Trung', 'Thành phố Hồ Chí Minh'),
('ND025', 'thường trú', '224', 'Nguyễn Văn Cừ', 'Phường Bình Thọ', 'Đồng Nai'),
('ND026', 'thường trú', '34', 'Đường số 7', 'Phường Hiệp Phú', 'Thành phố Hồ Chí Minh'),
('ND027', 'thường trú', '21', 'Cách Mạng Tháng Tám', 'Phường 12', 'Đắk Lắk'),
('ND027', 'tạm trú', '93/14', 'Lê Văn Việt', 'Phường Hiệp Phú', 'Thành phố Hồ Chí Minh'),
('ND028', 'thường trú', '241', 'Phạm Văn Đồng', 'Phường Linh Trung', 'Thành phố Hồ Chí Minh'),
('ND029', 'thường trú', '38', 'Cách Mạng Tháng Tám', 'Phường Bình Thọ', 'Đồng Nai'),
('ND030', 'thường trú', '148', 'Nguyễn Văn Cừ', 'Phường 12', 'Bình Dương'),
('ND030', 'tạm trú', '243/7', 'Trần Hưng Đạo', 'Phường Linh Trung', 'Thành phố Hồ Chí Minh'),
('ND031', 'thường trú', '158', 'Phạm Văn Đồng', 'Phường Dĩ An', 'Đồng Nai'),
('ND032', 'thường trú', '1', 'Nguyễn Văn Cừ', 'Phường 12', 'Đồng Nai'),
('ND033', 'thường trú', '228', 'Phạm Văn Đồng', 'Phường 4', 'Thành phố Hồ Chí Minh'),
('ND033', 'tạm trú', '17/14', 'Lê Văn Việt', 'Phường Dĩ An', 'Thành phố Hồ Chí Minh'),
('ND034', 'thường trú', '90', 'Lê Văn Việt', 'Phường Bình Thọ', 'Bình Dương'),
('ND035', 'thường trú', '166', 'Phạm Văn Đồng', 'Phường 4', 'Thành phố Hồ Chí Minh'),
('ND036', 'thường trú', '246', 'Trần Hưng Đạo', 'Phường Linh Trung', 'Bình Dương'),
('ND036', 'tạm trú', '248/8', 'Đường số 7', 'Phường Tân Phú', 'Thành phố Hồ Chí Minh'),
('ND037', 'thường trú', '199', 'Nguyễn Văn Cừ', 'Phường Dĩ An', 'Đắk Lắk'),
('ND038', 'thường trú', '250', 'Võ Văn Ngân', 'Phường Tân Phú', 'Thành phố Hồ Chí Minh'),
('ND039', 'thường trú', '50', 'Lý Thường Kiệt', 'Phường 4', 'Thành phố Hồ Chí Minh'),
('ND039', 'tạm trú', '239/14', 'Võ Văn Ngân', 'Phường 12', 'Thành phố Hồ Chí Minh'),
('ND040', 'thường trú', '128', 'Phạm Văn Đồng', 'Phường 7', 'Bình Dương'),
('ND041', 'thường trú', '82', 'Hoàng Diệu', 'Phường Hiệp Phú', 'Lâm Đồng'),
('ND042', 'thường trú', '98', 'Nguyễn Văn Cừ', 'Phường Hiệp Phú', 'Lâm Đồng'),
('ND043', 'thường trú', '128', 'Hoàng Diệu', 'Phường 7', 'Đồng Nai'),
('ND044', 'thường trú', '108', 'Hoàng Diệu', 'Phường 4', 'Đắk Lắk'),
('ND045', 'thường trú', '13', 'Hoàng Diệu', 'Phường Dĩ An', 'Long An'),
('ND045', 'tạm trú', '48/5', 'Nguyễn Văn Cừ', 'Phường Linh Trung', 'Thành phố Hồ Chí Minh'),
('ND046', 'thường trú', '102', 'Nguyễn Thị Minh Khai', 'Phường Linh Trung', 'Đắk Lắk'),
('ND047', 'thường trú', '168', 'Phạm Văn Đồng', 'Phường Tân Phú', 'Bình Dương'),
('ND048', 'thường trú', '241', 'Cách Mạng Tháng Tám', 'Phường Dĩ An', 'Đồng Nai'),
('ND049', 'thường trú', '225', 'Hoàng Diệu', 'Phường Linh Trung', 'Long An'),
('ND050', 'thường trú', '75', 'Lý Thường Kiệt', 'Phường Hiệp Phú', 'Thành phố Hồ Chí Minh'),
('ND051', 'thường trú', '155', 'Cách Mạng Tháng Tám', 'Phường Dĩ An', 'Thành phố Hồ Chí Minh'),
('ND052', 'thường trú', '21', 'Lê Văn Việt', 'Phường Tân Phú', 'Đồng Nai'),
('ND053', 'thường trú', '70', 'Trần Hưng Đạo', 'Phường 12', 'Thành phố Hồ Chí Minh'),
('ND054', 'thường trú', '238', 'Nguyễn Văn Cừ', 'Phường 12', 'Thành phố Hồ Chí Minh'),
('ND055', 'thường trú', '148', 'Nguyễn Văn Cừ', 'Phường Linh Trung', 'Bình Dương'),
('ND056', 'thường trú', '58', 'Đường số 7', 'Phường 4', 'Đắk Lắk'),
('ND057', 'thường trú', '63', 'Lê Văn Việt', 'Phường 12', 'Thành phố Hồ Chí Minh'),
('ND058', 'thường trú', '241', 'Hoàng Diệu', 'Phường 12', 'Thành phố Hồ Chí Minh');

-- DOC_GIA
INSERT INTO DOC_GIA (ma_nguoi_dung, ngay_dang_ky) VALUES
('ND004', '2026-01-05'),
('ND009', '2026-02-09'),
('ND011', '2026-07-26'),
('ND012', '2026-09-18'),
('ND013', '2026-01-19'),
('ND014', '2026-01-22'),
('ND015', '2026-01-17'),
('ND016', '2026-02-24'),
('ND017', '2026-01-23'),
('ND018', '2025-03-05'),
('ND019', '2026-08-30'),
('ND020', '2025-12-09'),
('ND021', '2026-08-22'),
('ND022', '2026-01-12'),
('ND023', '2026-01-07'),
('ND024', '2026-06-16'),
('ND025', '2025-11-10'),
('ND026', '2025-12-21'),
('ND027', '2026-07-11'),
('ND028', '2026-01-03'),
('ND029', '2026-07-29'),
('ND030', '2026-02-03'),
('ND031', '2026-09-24'),
('ND032', '2026-04-13'),
('ND033', '2026-07-28'),
('ND034', '2026-09-18'),
('ND035', '2026-02-27'),
('ND036', '2026-08-29'),
('ND037', '2026-08-17'),
('ND038', '2026-01-27'),
('ND039', '2026-02-27'),
('ND040', '2026-06-30'),
('ND041', '2026-09-30'),
('ND042', '2026-06-30'),
('ND043', '2026-06-12'),
('ND044', '2026-05-24'),
('ND045', '2026-09-15'),
('ND046', '2026-03-18'),
('ND047', '2026-06-18'),
('ND048', '2025-12-29'),
('ND049', '2026-04-03'),
('ND050', '2026-09-06'),
('ND051', '2026-01-17'),
('ND052', '2026-10-22'),
('ND053', '2025-05-12'),
('ND054', '2026-03-10'),
('ND055', '2026-10-20'),
('ND056', '2026-04-21'),
('ND057', '2026-04-16'),
('ND058', '2026-02-24');

-- SINH_VIEN
INSERT INTO SINH_VIEN (ma_nguoi_dung, mssv, khoa, lop, nien_khoa) VALUES
('ND011', '2510001', 'Khoa học và Kỹ thuật Máy tính', 'MT24KHM3', '2024-2028'),
('ND012', '2510002', 'Điện - Điện tử', 'DD23CC3', '2023-2027'),
('ND013', '2510003', 'Cơ khí', 'CK23CC3', '2023-2027'),
('ND014', '2510004', 'Kỹ thuật Hóa học', 'HH23CC3', '2023-2027'),
('ND015', '2510005', NULL, NULL, NULL),
('ND016', '2510006', 'Công nghệ Vật liệu', 'VL25CC1', '2025-2029'),
('ND017', '2510007', 'Khoa học và Kỹ thuật Máy tính', 'MT23KHM3', '2023-2027'),
('ND018', '2510008', 'Điện - Điện tử', 'DD25CC1', '2025-2029'),
('ND019', '2510009', 'Cơ khí', 'CK23CC1', '2023-2027'),
('ND020', '2510010', 'Kỹ thuật Hóa học', 'HH24CC2', '2024-2028'),
('ND021', '2510011', 'Quản lý Công nghiệp', 'QL25CC3', '2025-2029'),
('ND022', '2510012', 'Công nghệ Vật liệu', 'VL24CC2', '2024-2028'),
('ND023', '2510013', 'Khoa học và Kỹ thuật Máy tính', 'MT24KHM2', '2024-2028'),
('ND024', '2510014', 'Điện - Điện tử', 'DD25CC1', '2025-2029'),
('ND025', '2510015', 'Cơ khí', 'CK24CC3', '2024-2028'),
('ND026', '2510016', 'Kỹ thuật Hóa học', 'HH23CC3', '2023-2027'),
('ND027', '2510017', 'Quản lý Công nghiệp', 'QL25CC2', '2025-2029'),
('ND028', '2510018', 'Công nghệ Vật liệu', 'VL23CC1', '2023-2027'),
('ND029', '2510019', 'Khoa học và Kỹ thuật Máy tính', 'MT23KHM1', '2023-2027'),
('ND030', '2510020', 'Điện - Điện tử', 'DD23CC1', '2023-2027'),
('ND031', '2510021', 'Cơ khí', 'CK25CC2', '2025-2029'),
('ND032', '2510022', 'Kỹ thuật Hóa học', 'HH24CC3', '2024-2028'),
('ND033', '2510023', 'Quản lý Công nghiệp', 'QL25CC3', '2025-2029'),
('ND034', '2510024', 'Công nghệ Vật liệu', 'VL23CC1', '2023-2027'),
('ND035', '2510025', 'Khoa học và Kỹ thuật Máy tính', 'MT25KHM2', '2025-2029'),
('ND036', '2510026', 'Điện - Điện tử', 'DD24CC3', '2024-2028'),
('ND037', '2510027', 'Cơ khí', 'CK23CC1', '2023-2027'),
('ND038', '2510028', 'Kỹ thuật Hóa học', 'HH24CC1', '2024-2028'),
('ND039', '2510029', 'Quản lý Công nghiệp', 'QL25CC2', '2025-2029'),
('ND040', '2510030', 'Công nghệ Vật liệu', 'VL25CC1', '2025-2029');

-- GIANG_VIEN
INSERT INTO GIANG_VIEN (ma_nguoi_dung, ma_giang_vien, bo_mon, hoc_vi) VALUES
('ND041', 'GV001', 'Hệ thống thông tin', 'tiến sĩ'),
('ND042', 'GV002', 'Khoa học máy tính', 'thạc sĩ'),
('ND043', 'GV003', 'Kỹ thuật phần mềm', 'thạc sĩ'),
('ND044', 'GV004', 'Mạng máy tính', 'tiến sĩ'),
('ND045', 'GV005', 'Toán ứng dụng', 'kỹ sư'),
('ND046', 'GV006', 'Cơ điện tử', 'thạc sĩ'),
('ND047', 'GV007', 'Kỹ thuật hóa học', 'tiến sĩ'),
('ND048', 'GV008', 'Vật lý kỹ thuật', 'cử nhân'),
('ND049', 'GV009', 'Hệ thống thông tin', 'thạc sĩ'),
('ND050', 'GV010', 'Khoa học máy tính', 'tiến sĩ');

-- NHAN_VIEN_KHAC
INSERT INTO NHAN_VIEN_KHAC (ma_nguoi_dung, ma_nhan_vien_khac, don_vi_cong_tac) VALUES
('ND051', 'NK001', 'Phòng Đào tạo'),
('ND052', 'NK002', 'Phòng Tài chính - Kế toán'),
('ND053', 'NK003', 'Phòng Công tác Sinh viên'),
('ND054', 'NK004', 'Phòng Hành chính - Tổng hợp'),
('ND055', 'NK005', 'Trung tâm Máy tính'),
('ND056', 'NK006', 'Phòng Khoa học Công nghệ'),
('ND057', 'NK007', 'Văn phòng Khoa Khoa học và Kỹ thuật Máy tính'),
('ND058', 'NK008', 'Phòng Quản trị Thiết bị'),
('ND004', 'NK009', 'Thư viện'),
('ND009', 'NK010', 'Thư viện');

-- NHAN_VIEN
INSERT INTO NHAN_VIEN (ma_nguoi_dung, ma_nhan_vien, ngay_vao_lam, chuc_vu, luong_co_ban, trang_thai_lam_viec, ma_nguoi_quan_ly) VALUES
('ND001', 'NV001', '2018-08-15', 'quản trị viên', 24000000, 'đang làm', NULL),
('ND002', 'NV002', '2019-03-04', 'quản trị viên', 20000000, 'đang làm', 'ND001'),
('ND003', 'NV003', '2019-09-01', 'cán bộ thư viện', 15000000, 'đang làm', 'ND001'),
('ND004', 'NV004', '2021-02-15', 'cán bộ thư viện', 12000000, 'đang làm', 'ND002'),
('ND005', 'NV005', '2022-06-20', 'cán bộ thư viện', 11000000, 'đang làm', 'ND002'),
('ND006', 'NV006', '2023-01-09', 'cán bộ thư viện', 10500000, 'đang làm', 'ND002'),
('ND007', 'NV007', '2023-08-21', 'cán bộ thư viện', 10000000, 'đang làm', 'ND003'),
('ND009', 'NV009', '2024-05-06', 'cán bộ thư viện', 10500000, 'đang làm', 'ND003'),
('ND010', 'NV010', '2021-10-04', 'cán bộ thư viện', NULL, 'nghỉ việc', 'ND002'),
('ND008', 'NV008', '2022-09-12', 'cán bộ thư viện', 11500000, 'nghỉ việc', 'ND004');

-- THE_THU_VIEN
--    TH001-TH050: thẻ 1:1 với độc giả, hạn thẻ = ngày cấp + 12 tháng (BR28)
--    TH043 đã hết hạn nhưng trạng thái vẫn 'hoạt động' (TH008 đã gia hạn 2026-03-05 vì ND018 có đặt trước DT001);
--    TH015 hết hạn đúng 2026-11-10; TH012, TH036 bị khóa; TH020 báo mất.
INSERT INTO THE_THU_VIEN (so_the, ngay_cap, ngay_het_han, trang_thai, ma_doc_gia) VALUES
('TH001', '2026-07-26', '2027-07-26', 'hoạt động', 'ND011'),
('TH002', '2026-09-18', '2027-09-18', 'hoạt động', 'ND012'),
('TH003', '2026-01-19', '2027-01-19', 'hoạt động', 'ND013'),
('TH004', '2026-01-22', '2027-01-22', 'hoạt động', 'ND014'),
('TH005', '2026-01-17', '2027-01-17', 'hoạt động', 'ND015'),
('TH006', '2026-02-24', '2027-02-24', 'hoạt động', 'ND016'),
('TH007', '2026-01-23', '2027-01-23', 'hoạt động', 'ND017'),
('TH008', '2026-03-05', '2027-03-05', 'hoạt động', 'ND018'),
('TH009', '2026-08-30', '2027-08-30', 'hoạt động', 'ND019'),
('TH010', '2025-12-09', '2026-12-09', 'hoạt động', 'ND020'),
('TH011', '2026-08-22', '2027-08-22', 'hoạt động', 'ND021'),
('TH012', '2026-01-12', '2027-01-12', 'khóa', 'ND022'),
('TH013', '2026-01-07', '2027-01-07', 'hoạt động', 'ND023'),
('TH014', '2026-06-16', '2027-06-16', 'hoạt động', 'ND024'),
('TH015', '2025-11-10', '2026-11-10', 'hoạt động', 'ND025'),
('TH016', '2025-12-21', '2026-12-21', 'hoạt động', 'ND026'),
('TH017', '2026-07-11', '2027-07-11', 'hoạt động', 'ND027'),
('TH018', '2026-01-03', '2027-01-03', 'hoạt động', 'ND028'),
('TH019', '2026-07-29', '2027-07-29', 'hoạt động', 'ND029'),
('TH020', '2026-02-03', '2027-02-03', 'báo mất', 'ND030'),
('TH021', '2026-09-24', '2027-09-24', 'hoạt động', 'ND031'),
('TH022', '2026-04-13', '2027-04-13', 'hoạt động', 'ND032'),
('TH023', '2026-07-28', '2027-07-28', 'hoạt động', 'ND033'),
('TH024', '2026-09-18', '2027-09-18', 'hoạt động', 'ND034'),
('TH025', '2026-02-27', '2027-02-27', 'hoạt động', 'ND035'),
('TH026', '2026-08-29', '2027-08-29', 'hoạt động', 'ND036'),
('TH027', '2026-08-17', '2027-08-17', 'hoạt động', 'ND037'),
('TH028', '2026-01-27', '2027-01-27', 'hoạt động', 'ND038'),
('TH029', '2026-02-27', '2027-02-27', 'hoạt động', 'ND039'),
('TH030', '2026-06-30', '2027-06-30', 'hoạt động', 'ND040'),
('TH031', '2026-09-30', '2027-09-30', 'hoạt động', 'ND041'),
('TH032', '2026-06-30', '2027-06-30', 'hoạt động', 'ND042'),
('TH033', '2026-06-12', '2027-06-12', 'hoạt động', 'ND043'),
('TH034', '2026-05-24', '2027-05-24', 'hoạt động', 'ND044'),
('TH035', '2026-09-15', '2027-09-15', 'hoạt động', 'ND045'),
('TH036', '2026-03-18', '2027-03-18', 'khóa', 'ND046'),
('TH037', '2026-06-18', '2027-06-18', 'hoạt động', 'ND047'),
('TH038', '2025-12-29', '2026-12-29', 'hoạt động', 'ND048'),
('TH039', '2026-04-03', '2027-04-03', 'hoạt động', 'ND049'),
('TH040', '2026-09-06', '2027-09-06', 'hoạt động', 'ND050'),
('TH041', '2026-01-17', '2027-01-17', 'hoạt động', 'ND051'),
('TH042', '2026-10-22', '2027-10-22', 'hoạt động', 'ND052'),
('TH043', '2025-05-12', '2026-05-12', 'hoạt động', 'ND053'),
('TH044', '2026-03-10', '2027-03-10', 'hoạt động', 'ND054'),
('TH045', '2026-10-20', '2027-10-20', 'hoạt động', 'ND055'),
('TH046', '2026-04-21', '2027-04-21', 'hoạt động', 'ND056'),
('TH047', '2026-04-16', '2027-04-16', 'hoạt động', 'ND057'),
('TH048', '2026-02-24', '2027-02-24', 'hoạt động', 'ND058'),
('TH049', '2026-01-05', '2027-01-05', 'hoạt động', 'ND004'),
('TH050', '2026-02-09', '2027-02-09', 'hoạt động', 'ND009');

-- THAM_SO_HE_THONG
--    Khóa chính (ma_tham_so, pham_vi_ap_dung)
INSERT INTO THAM_SO_HE_THONG (ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta) VALUES
('SO_CUON_TOI_DA', 'sinh viên', '5', 'cuốn', 'Số cuốn được mượn đồng thời (BR06)'),
('SO_CUON_TOI_DA', 'giảng viên', '10', 'cuốn', 'Số cuốn được mượn đồng thời (BR06)'),
('SO_CUON_TOI_DA', 'nhân viên khác', '10', 'cuốn', 'Số cuốn được mượn đồng thời (BR06)'),
('SO_NGAY_MUON', 'sinh viên', '14', 'ngày', 'Thời hạn mượn, han_tra = ngay_muon + giá trị (BR07)'),
('SO_NGAY_MUON', 'giảng viên', '30', 'ngày', 'Thời hạn mượn (BR07)'),
('SO_NGAY_MUON', 'nhân viên khác', '30', 'ngày', 'Thời hạn mượn (BR07)'),
('SO_LAN_GIA_HAN_TOI_DA', 'sinh viên', '2', 'lần', 'Số lần gia hạn tối đa mỗi dòng mượn (BR11)'),
('SO_LAN_GIA_HAN_TOI_DA', 'giảng viên', '2', 'lần', 'Số lần gia hạn tối đa mỗi dòng mượn (BR11)'),
('SO_LAN_GIA_HAN_TOI_DA', 'nhân viên khác', '2', 'lần', 'Số lần gia hạn tối đa mỗi dòng mượn (BR11)'),
('MUC_PHAT_QUA_HAN', 'tất cả', '2000', 'đồng', 'Phạt quá hạn mỗi cuốn mỗi ngày (BR15)'),
('TY_LE_PHAT_MAT', 'tất cả', '150', '%', 'Phạt mất sách theo % giá bìa, tối thiểu 100 (BR16, BR28)'),
('NGUONG_NO_PHAT', 'tất cả', '50000', 'đồng', 'Nợ phạt chưa thu vượt ngưỡng này thì chặn mượn (BR10)'),
('SO_NGAY_GIU_CHO', 'tất cả', '3', 'ngày', 'Số ngày giữ chỗ đặt trước (BR14)'),
('SO_KHU_VUC_TOI_DA_MOI_CA', 'tất cả', '2', 'khu vực', 'Số khu vực tối đa mỗi nhân viên trong một ca (BR20)'),
('THOI_HAN_THE', 'tất cả', '12', 'tháng', 'Thời hạn thẻ thư viện khi cấp (BR28)'),
('GIO_BAT_DAU', 'ca sáng', '07:00', 'giờ', 'Giờ bắt đầu mặc định của ca sáng'),
('GIO_BAT_DAU', 'ca chiều', '12:30', 'giờ', 'Giờ bắt đầu mặc định của ca chiều'),
('GIO_BAT_DAU', 'ca tối', '17:00', 'giờ', 'Giờ bắt đầu mặc định của ca tối'),
('GIO_KET_THUC', 'ca sáng', '11:30', 'giờ', 'Giờ kết thúc mặc định của ca sáng'),
('GIO_KET_THUC', 'ca chiều', '17:00', 'giờ', 'Giờ kết thúc mặc định của ca chiều'),
('GIO_KET_THUC', 'ca tối', '21:00', 'giờ', 'Giờ kết thúc mặc định của ca tối');

-- KIỂM TRA SAU KHI CHÈN
SELECT 'NGUOI_DUNG' AS bang, COUNT(*) AS so_dong, 58 AS mong_doi FROM NGUOI_DUNG
UNION ALL SELECT 'NGUOI_DUNG_SDT',   COUNT(*), 72 FROM NGUOI_DUNG_SDT
UNION ALL SELECT 'DIA_CHI_LIEN_HE',  COUNT(*), 71 FROM DIA_CHI_LIEN_HE
UNION ALL SELECT 'DOC_GIA',          COUNT(*), 50 FROM DOC_GIA
UNION ALL SELECT 'SINH_VIEN',        COUNT(*), 30 FROM SINH_VIEN
UNION ALL SELECT 'GIANG_VIEN',       COUNT(*), 10 FROM GIANG_VIEN
UNION ALL SELECT 'NHAN_VIEN_KHAC',   COUNT(*), 10 FROM NHAN_VIEN_KHAC
UNION ALL SELECT 'NHAN_VIEN',        COUNT(*), 10 FROM NHAN_VIEN
UNION ALL SELECT 'THE_THU_VIEN',     COUNT(*), 50 FROM THE_THU_VIEN
UNION ALL SELECT 'THAM_SO_HE_THONG', COUNT(*), 21 FROM THAM_SO_HE_THONG;

-- mỗi độc giả thuộc đúng 1 lớp con. Mong đợi: 0 dòng.
SELECT d.ma_nguoi_dung
FROM DOC_GIA d
WHERE (SELECT COUNT(*) FROM SINH_VIEN s WHERE s.ma_nguoi_dung = d.ma_nguoi_dung)
    + (SELECT COUNT(*) FROM GIANG_VIEN g WHERE g.ma_nguoi_dung = d.ma_nguoi_dung)
    + (SELECT COUNT(*) FROM NHAN_VIEN_KHAC c WHERE c.ma_nguoi_dung = d.ma_nguoi_dung) <> 1;

-- Mật khẩu đã hash.
SELECT mat_khau_ma_hoa, COUNT(*) AS so_nguoi FROM NGUOI_DUNG GROUP BY mat_khau_ma_hoa;
GO
GO

-- ######################################################################
-- ##### NGUỒN: seed/B_tai_lieu.sql
-- ######################################################################

USE libms;
GO

-- THE_LOAI
--    TLO01, TLO04: Thể loại gốc (ma_the_loai_cha = NULL)
--    TLO02, TLO05: Thể loại cấp 2
--    TLO03, TLO06: Thể loại cấp 3
INSERT INTO THE_LOAI (ma_the_loai, ten_the_loai, mo_ta, ma_the_loai_cha) VALUES
('TLO01', N'Khoa học Công nghệ', N'Các tài liệu thuộc lĩnh vực khoa học tự nhiên, kỹ thuật và công nghệ', NULL),
('TLO02', N'Công nghệ thông tin', N'Tài liệu về công nghệ thông tin, hệ thống máy tính và ứng dụng công nghệ', 'TLO01'),
('TLO03', N'Kỹ thuật Lập trình', N'Các tài liệu về lập trình có cấu trúc, lập trình hướng đối tượng và phát triển phần mềm', 'TLO02'),
('TLO04', N'Khoa học Cơ bản', N'Các tài liệu thuộc lĩnh vực toán học, vật lý, hóa học và khoa học tự nhiên cơ bản', NULL),
('TLO05', N'Toán cao cấp', N'Tài liệu về toán học đại cương, đại số tuyến tính và các phương pháp toán học', 'TLO04'),
('TLO06', N'Giải tích', N'Các tài liệu về giải tích toán học, giới hạn, đạo hàm và tích phân', 'TLO04'),
('TLO07', N'Văn học', N'Các tài liệu thuộc lĩnh vực văn học Việt Nam và văn học thế giới', NULL),
('TLO08', N'Văn học Việt Nam', N'Tác phẩm văn học của các tác giả Việt Nam qua các thời kỳ', 'TLO07'),
('TLO09', N'Tiểu thuyết', N'Các tác phẩm tiểu thuyết thuộc văn học Việt Nam qua các thời kỳ', 'TLO08'),
('TLO10', N'Kinh tế và Quản trị', N'Tài liệu về kinh tế học, quản trị và hoạt động kinh doanh', NULL),
('TLO11', N'Quản trị kinh doanh', N'Tài liệu về quản lý, điều hành doanh nghiệp và hoạch định chiến lược kinh doanh', 'TLO10'),
('TLO12', N'Marketing', N'Tài liệu về tiếp thị, nghiên cứu thị trường và xây dựng thương hiệu', 'TLO11');
GO

-- NHA_XUAT_BAN
--    NXB01: NXB trong nước
--    NXB02: NXB trong nước
--    NXB03: NXB quốc tế
INSERT INTO NHA_XUAT_BAN (ma_nxb, ten_nxb, email, so_nha, duong, phuong_xa, tinh_thanh) VALUES
('NXB01', N'NXB Đại học Quốc gia TP.HCM', 'ttmtien.nxb@vnuhcm.edu.vn', '1', N'Võ Trường Toản', N'Thủ Đức', N'Thành phố Hồ Chí Minh'),
('NXB02', N'NXB Khoa học và Kỹ thuật', 'nhaxuatbankhkt@gmail.com', '70', N'Trần Hưng Đạo', N'Cửa Nam', N'Hà Nội'),
('NXB03', N'Cengage Learning', 'contact@cengage.com', '200', N'Pier 4 Boulevard', N'Boston', N'Massachusetts'),
('NXB04', N'NXB Trẻ', NULL, NULL, NULL, NULL, NULL),
('NXB05', N'NXB Kim Đồng', NULL, NULL, NULL, NULL, NULL),
('NXB06', N'NXB Giáo dục Việt Nam', NULL, NULL, NULL, NULL, NULL);
GO

-- NXB_SDT
INSERT INTO NXB_SDT (ma_nxb, so_dien_thoai) VALUES
('NXB01', '02862726361'),
('NXB02', '0982435558'),
('NXB03', '18003549706');
GO

-- TAC_GIA
INSERT INTO TAC_GIA (ma_tac_gia, ho, ten_dem, ten, quoc_tich, nam_sinh, tieu_su) VALUES
('TG001', N'Nguyễn', N'Trung', N'Trực', N'Việt Nam', NULL, N'Tác giả sách Kỹ thuật Lập trình'),
('TG002', N'Nguyễn', N'Hoàng', N'Hiếu', N'Việt Nam', NULL, N'Học viên Cao học HCMUT'),
('TG003', N'Elmasri', N'', N'Ramez', N'Mỹ', 1950, N'Tác giả sách Fundamentals of Database Systems'),
('TG004', N'Fruton', N'S.', N'Joseph', N'Mỹ', NULL, N'Tác giả sách Molecules and life'),
('TG005', N'Stewart', N'', N'James', N'Canada', 1941, N'Giáo sư toán học, tác giả sách Calculus'),
-- Nhóm tác giả CNTT & Lập trình (TLO01 - TLO03)
('TG006', N'Navathe', N'B.', N'Shamkant', N'Mỹ', 1947, N'Đồng tác giả giáo trình Fundamentals of Database Systems'),
('TG007', N'Martin', N'C.', N'Robert', N'Mỹ', 1952, N'Kỹ sư phần mềm, tác giả sách Clean Code'),
('TG008', N'Cormen', N'H.', N'Thomas', N'Mỹ', 1956, N'Giáo sư khoa học máy tính, đồng tác giả Introduction to Algorithms'),
('TG009', N'Lê', N'Minh', N'Hoàng', N'Việt Nam', 1965, N'Tác giả sách Giải thuật và Lập trình'),
('TG010', N'Trần', N'Đan', N'Thư', N'Việt Nam', NULL, N'Giảng viên CNTT, chủ biên giáo trình Nhập môn Lập trình'),
-- Nhóm tác giả Toán học & Khoa học cơ bản (TLO04 - TLO06)
('TG011', N'Nguyễn', N'Đình', N'Trí', N'Việt Nam', 1933, N'Giáo sư toán học, chủ biên bộ giáo trình Toán học cao cấp'),
('TG012', N'Đỗ', N'Công', N'Khanh', N'Việt Nam', NULL, N'Giảng viên Đại học Bách Khoa TP.HCM, tác giả giáo trình Giải tích'),
('TG013', N'Lay', N'C.', N'David', N'Mỹ', 1940, N'Tác giả sách Đại số tuyến tính và ứng dụng'),
('TG014', N'Phạm', N'Hoàng', N'Quân', N'Việt Nam', 1978, N'Nghiên cứu sinh chuyên ngành Toán ứng dụng'),
-- Nhóm tác giả Văn học & Tiểu thuyết (TLO07 - TLO09)
('TG015', N'Nguyễn', N'Nhật', N'Ánh', N'Việt Nam', 1955, N'Nhà văn Việt Nam chuyên viết truyện dài và tiểu thuyết'),
('TG016', N'Nam', N'', N'Cao', N'Việt Nam', 1915, N'Nhà văn hiện thực xuất sắc của văn học Việt Nam hiện đại'),
('TG017', N'Vũ', N'Trọng', N'Phụng', N'Việt Nam', 1912, N'Nhà văn, nhà báo nổi tiếng với các tiểu thuyết trào phúng'),
('TG018', N'Tô', N'', N'Hoài', N'Việt Nam', 1920, N'Nhà văn lớn của văn học hiện đại Việt Nam'),
('TG019', N'Murakami', N'', N'Haruki', N'Nhật Bản', 1949, N'Tiểu thuyết gia đương đại nổi tiếng người Nhật Bản'),
('TG020', N'Lương', N'Việt', N'Dũng', N'Việt Nam', 1982, N'Dịch giả các tác phẩm văn học Nhật Bản và Âu Mỹ'),
-- Nhóm tác giả Kinh tế, Quản trị & Marketing (TLO10 - TLO12)
('TG021', N'Kotler', N'', N'Philip', N'Mỹ', 1931, N'Giáo sư Marketing, tác giả sách Principles of Marketing'),
('TG022', N'Armstrong', N'', N'Gary', N'Mỹ', 1945, N'Đồng tác giả sách Principles of Marketing'),
('TG023', N'Drucker', N'F.', N'Peter', N'Áo', 1909, N'Chuyên gia tư vấn quản trị, cha đẻ của quản trị kinh doanh hiện đại'),
('TG024', N'Nguyễn', N'Thị', N'Liên', N'Việt Nam', 1972, N'Giảng viên kinh tế, chủ biên giáo trình Quản trị học'),
('TG025', N'Vũ', N'Minh', N'Khang', N'Việt Nam', 1985, N'Dịch giả chuyên ngành kinh tế và quản trị kinh doanh');
GO

-- TAI_LIEU
--    TL001-TL035 (dải quy định TL001-TL040)
--    TL001 - TL005: Bộ mẫu biên phủ đủ 4 loại tài liệu & trạng thái ngừng phục vụ
--    TL006 - TL013: Nhánh Công nghệ thông tin & Kỹ thuật Lập trình (TLO01 - TLO03)
--    TL014 - TL020: Nhánh Khoa học Cơ bản & Toán cao cấp (TLO04 - TLO06)
--    TL021 - TL028: Nhánh Văn học Việt Nam & Tiểu thuyết (TLO07 - TLO09)
--    TL029 - TL035: Nhánh Kinh tế, Quản trị & Marketing (TLO10 - TLO12)
INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, lan_tai_ban, so_trang, ngon_ngu, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, tom_tat, duong_dan_dien_tu, ma_nxb) VALUES
-- Nhóm nền tảng (TL001 - TL005)
('TL001', NULL, N'Molecules and life', 1972, 1, 579, N'Tiếng Anh', 'sách in', 'đang phục vụ', 800000, N'Tuyển tập tiểu luận về lịch sử ngành hóa sinh', NULL, 'NXB02'),
('TL002', '9786047362844', N'Kỹ thuật Lập trình', 2018, 1, 945, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 155000, N'Giáo trình chuẩn HCMUT', NULL, 'NXB01'),
('TL003', NULL, N'Giảm vị đắng của dịch thủy phân protein thịt hến (Corbiculidae sp.)', 2025, 1, 123, N'Tiếng Việt', 'luận văn', 'đang phục vụ', NULL, N'Nghiên cứu khoa học công nghệ thực phẩm', NULL, NULL),
('TL004', '9780495841333', N'Calculus, 6E', 2008, 6, 1386, N'Tiếng Anh', 'e-book', 'đang phục vụ', 0, N'Bản biên soạn riêng cho Đại học Vanderbilt', 'https://archive.org/details/isbn_9780495841333', 'NXB03'),
('TL005', '9789999999999', N'Sách cũ ngừng lưu hành', 2000, 1, 100, N'Tiếng Việt', 'sách in', 'ngừng phục vụ', 50000, N'Tài liệu đã lỗi thời', NULL, 'NXB01'),
-- Nhánh Công nghệ thông tin & Lập trình (TL006 - TL013)
('TL006', '9780133970777', N'Fundamentals of Database Systems (7th Edition)', 2015, 7, 1272, N'Tiếng Anh', 'giáo trình', 'đang phục vụ', 950000, N'Giáo trình kinh điển về hệ quản trị cơ sở dữ liệu quan hệ', NULL, 'NXB03'),
('TL007', '9780132350884', N'Clean Code: A Handbook of Agile Software Craftsmanship', 2008, 1, 464, N'Tiếng Anh', 'sách in', 'đang phục vụ', 620000, N'Nguyên tắc viết mã nguồn sạch và tái cấu trúc phần mềm', NULL, 'NXB03'),
('TL008', '9780262033848', N'Introduction to Algorithms (3rd Edition)', 2009, 3, 1312, N'Tiếng Anh', 'giáo trình', 'đang phục vụ', 1100000, N'Tài liệu chuyên sâu về cấu trúc dữ liệu và thiết kế giải thuật', NULL, 'NXB03'),
('TL009', '9786047351121', N'Giải thuật và Lập trình', 2020, 4, 420, N'Tiếng Việt', 'sách in', 'đang phục vụ', 145000, N'Tài liệu hướng dẫn thuật toán và lập trình thi đấu', NULL, 'NXB01'),
('TL010', '9786047380190', N'Nhập môn Lập trình C/C++', 2022, 2, 380, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 120000, N'Giáo trình nhập môn lập trình dành cho sinh viên năm nhất', NULL, 'NXB01'),
('TL011', '9786046721055', N'Cơ sở dữ liệu quan hệ và SQL Server', 2023, 1, 410, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 135000, N'Thiết kế lược đồ CSDL, chuẩn hóa và lập trình T-SQL', NULL, 'NXB02'),
('TL012', NULL, N'Xây dựng hệ thống phát hiện buồn ngủ tài xế theo thời gian thực bằng mạng nơ-ron tích chập 2D', 2026, 1, 98, N'Tiếng Việt', 'luận văn', 'đang phục vụ', NULL, N'Luận văn tốt nghiệp ngành Khoa học Máy tính', NULL, NULL),
('TL013', '9786046798811', N'Giáo trình Mạng máy tính nâng cao (Bản điện tử)', 2024, 1, 350, N'Tiếng Việt', 'e-book', 'đang phục vụ', 0, N'Tài liệu điện tử về định tuyến, chuyển mạch và bảo mật mạng', 'https://libms.hcmut.edu.vn/ebooks/mang-may-tinh-nang-cao.pdf', 'NXB02'),
-- Nhánh Khoa học Cơ bản & Toán cao cấp (TL014 - TL020)
('TL014', '9786040215406', N'Toán học cao cấp - Tập 1: Đại số và Hình học giải tích', 2021, 12, 400, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 95000, N'Giáo trình đại cương dành cho sinh viên các trường đại học kỹ thuật', NULL, 'NXB06'),
('TL015', '9786040215413', N'Toán học cao cấp - Tập 2: Phép tính giải tích một biến số', 2021, 12, 416, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 98000, N'Giới hạn, đạo hàm, vi phân và tích phân hàm một biến', NULL, 'NXB06'),
('TL016', '9786047369126', N'Giáo trình Giải tích 1', 2020, 3, 360, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 115000, N'Giáo trình giải tích hàm một biến tại Đại học Bách Khoa', NULL, 'NXB01'),
('TL017', '9786047369133', N'Giáo trình Giải tích 2', 2020, 3, 340, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 110000, N'Giải tích hàm nhiều biến, tích phân bội và giải tích vectơ', NULL, 'NXB01'),
('TL018', '9780321982384', N'Linear Algebra and Its Applications (5th Edition)', 2016, 5, 576, N'Tiếng Anh', 'sách in', 'đang phục vụ', 780000, N'Giáo trình đại số tuyến tính và ứng dụng trong khoa học dữ liệu', NULL, 'NXB03'),
('TL019', NULL, N'Ứng dụng phương pháp phần tử hữu hạn giải bài toán truyền nhiệt phi tuyến', 2025, 1, 112, N'Tiếng Việt', 'luận văn', 'đang phục vụ', NULL, N'Luận văn thạc sĩ chuyên ngành Toán ứng dụng', NULL, NULL),
('TL020', '9786046755012', N'Sổ tay công thức Toán cao cấp (Bản điện tử)', 2023, 2, 180, N'Tiếng Việt', 'e-book', 'đang phục vụ', 0, N'Tổng hợp công thức đạo hàm, tích phân và chuỗi số', 'https://libms.hcmut.edu.vn/ebooks/so-tay-toan-cao-cap.pdf', 'NXB02'),
-- Nhánh Văn học Việt Nam & Tiểu thuyết (TL021 - TL028)
('TL021', '9786041142015', N'Mắt biếc', 2019, 45, 300, N'Tiếng Việt', 'sách in', 'đang phục vụ', 110000, N'Truyện dài nổi tiếng của nhà văn Nguyễn Nhật Ánh', NULL, 'NXB04'),
('TL022', '9786041158924', N'Cho tôi xin một vé đi tuổi thơ', 2020, 60, 208, N'Tiếng Việt', 'sách in', 'đang phục vụ', 85000, N'Tác phẩm đoạt giải thưởng Văn học ASEAN', NULL, 'NXB04'),
('TL023', '9786042241106', N'Dế Mèn phiêu lưu ký', 2021, 30, 168, N'Tiếng Việt', 'sách in', 'đang phục vụ', 75000, N'Tác phẩm văn học thiếu nhi kinh điển của nhà văn Tô Hoài', NULL, 'NXB05'),
('TL024', '9786041098763', N'Chí Phèo - Tuyển tập truyện ngắn Nam Cao', 2018, 15, 256, N'Tiếng Việt', 'sách in', 'đang phục vụ', 90000, N'Tuyển tập các truyện ngắn hiện thực phê phán tiêu biểu của Nam Cao', NULL, 'NXB04'),
('TL025', '9786041112346', N'Số đỏ', 2019, 20, 240, N'Tiếng Việt', 'sách in', 'đang phục vụ', 88000, N'Tiểu thuyết trào phúng nổi tiếng của Vũ Trọng Phụng', NULL, 'NXB04'),
('TL026', '9786041187658', N'Rừng Na Uy (Norwegian Wood)', 2021, 18, 520, N'Tiếng Việt', 'sách in', 'đang phục vụ', 165000, N'Tiểu thuyết nổi tiếng của nhà văn Nhật Bản Haruki Murakami', NULL, 'NXB04'),
('TL027', '9786041201149', N'Kafka bên bờ biển', 2022, 10, 610, N'Tiếng Việt', 'sách in', 'đang phục vụ', 185000, N'Tiểu thuyết hiện thực huyền ảo của Haruki Murakami', NULL, 'NXB04'),
('TL028', '9786042299015', N'Tuyển tập truyện ngắn Việt Nam 1930-1945 (Bản điện tử)', 2023, 1, 320, N'Tiếng Việt', 'e-book', 'đang phục vụ', 0, N'Bản điện tử phục vụ tra cứu văn học Việt Nam hiện đại', 'https://libms.hcmut.edu.vn/ebooks/truyen-ngan-1930-1945.pdf', 'NXB05'),
-- Nhánh Kinh tế, Quản trị & Marketing (TL029 - TL035)
('TL029', '9780134492513', N'Principles of Marketing (17th Edition)', 2018, 17, 736, N'Tiếng Anh', 'giáo trình', 'đang phục vụ', 890000, N'Giáo trình nguyên lý Marketing hiện đại của Philip Kotler và Gary Armstrong', NULL, 'NXB03'),
('TL030', '9786041167896', N'Nguyên lý tiếp thị (Bản dịch tiếng Việt)', 2021, 5, 680, N'Tiếng Việt', 'sách in', 'đang phục vụ', 290000, N'Bản dịch tiếng Việt từ giáo trình Principles of Marketing', NULL, 'NXB04'),
('TL031', '9786041134560', N'Quản trị của tương lai', 2019, 4, 390, N'Tiếng Việt', 'sách in', 'đang phục vụ', 175000, N'Tác phẩm kinh điển về tư duy quản trị hiện đại của Peter Drucker', NULL, 'NXB04'),
('TL032', '9786047374458', N'Giáo trình Quản trị học đại cương', 2022, 2, 310, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 115000, N'Các chức năng hoạch định, tổ chức, lãnh đạo và kiểm soát trong doanh nghiệp', NULL, 'NXB01'),
('TL033', '9786047388905', N'Kinh tế vi mô và ứng dụng trong doanh nghiệp', 2023, 1, 345, N'Tiếng Việt', 'giáo trình', 'đang phục vụ', 125000, N'Phân tích cung cầu, hành vi người tiêu dùng và cấu trúc thị trường', NULL, 'NXB01'),
('TL034', NULL, N'Chiến lược Marketing số cho doanh nghiệp thương mại điện tử vừa và nhỏ tại TP.HCM', 2026, 1, 105, N'Tiếng Việt', 'luận văn', 'đang phục vụ', NULL, N'Luận văn thạc sĩ ngành Quản trị kinh doanh', NULL, NULL),
('TL035', '9786041055110', N'Cẩm nang Quản trị kinh doanh cũ (Ngừng lưu hành)', 2005, 1, 210, N'Tiếng Việt', 'sách in', 'ngừng phục vụ', 65000, N'Ấn bản cũ đã ngừng phục vụ tại thư viện', NULL, 'NXB04');
GO

-- VIET
--    Các bảng liên kết tài liệu: VIET, THUOC, TAI_LIEU_TU_KHOA
INSERT INTO VIET (ma_tac_gia, ma_tai_lieu, vai_tro, thu_tu_tac_gia) VALUES
-- Nhóm nền tảng (TL001 - TL005)
('TG004', 'TL001', 'tác giả chính', 1),
('TG001', 'TL002', 'chủ biên', 1),
('TG002', 'TL003', 'tác giả chính', 1),
('TG005', 'TL004', 'tác giả chính', 1),
('TG001', 'TL005', 'tác giả chính', 1),
-- Nhánh CNTT & Lập trình (TL006 - TL013)
('TG003', 'TL006', 'tác giả chính', 1),
('TG006', 'TL006', 'đồng tác giả', 2),
('TG007', 'TL007', 'tác giả chính', 1),
('TG008', 'TL008', 'tác giả chính', 1),
('TG009', 'TL009', 'tác giả chính', 1),
('TG010', 'TL010', 'chủ biên', 1),
('TG001', 'TL010', 'đồng tác giả', 2),
('TG001', 'TL011', 'tác giả chính', 1),
('TG010', 'TL011', 'đồng tác giả', 2),
('TG002', 'TL012', 'tác giả chính', 1),
('TG010', 'TL013', 'chủ biên', 1),
-- Nhánh Khoa học Cơ bản & Toán cao cấp (TL014 - TL020)
('TG011', 'TL014', 'chủ biên', 1),
('TG011', 'TL015', 'chủ biên', 1),
('TG012', 'TL016', 'tác giả chính', 1),
('TG014', 'TL016', 'đồng tác giả', 2),
('TG012', 'TL017', 'tác giả chính', 1),
('TG013', 'TL018', 'tác giả chính', 1),
('TG014', 'TL019', 'tác giả chính', 1),
('TG014', 'TL020', 'tác giả chính', 1),
-- Nhánh Văn học Việt Nam & Tiểu thuyết (TL021 - TL028)
('TG015', 'TL021', 'tác giả chính', 1),
('TG015', 'TL022', 'tác giả chính', 1),
('TG018', 'TL023', 'tác giả chính', 1),
('TG016', 'TL024', 'tác giả chính', 1),
('TG017', 'TL025', 'tác giả chính', 1),
('TG019', 'TL026', 'tác giả chính', 1),
('TG020', 'TL026', 'dịch giả', 2),
('TG019', 'TL027', 'tác giả chính', 1),
('TG020', 'TL027', 'dịch giả', 2),
('TG016', 'TL028', 'tác giả chính', 1),
('TG017', 'TL028', 'đồng tác giả', 2),
-- Nhánh Kinh tế, Quản trị & Marketing (TL029 - TL035)
('TG021', 'TL029', 'tác giả chính', 1),
('TG022', 'TL029', 'đồng tác giả', 2),
('TG021', 'TL030', 'tác giả chính', 1),
('TG022', 'TL030', 'đồng tác giả', 2),
('TG025', 'TL030', 'dịch giả', 3),
('TG023', 'TL031', 'tác giả chính', 1),
('TG025', 'TL031', 'dịch giả', 2),
('TG024', 'TL032', 'chủ biên', 1),
('TG024', 'TL033', 'tác giả chính', 1),
('TG025', 'TL034', 'tác giả chính', 1),
('TG023', 'TL035', 'tác giả chính', 1);

-- THUOC
INSERT INTO THUOC (ma_tai_lieu, ma_the_loai) VALUES
-- Nhóm nền tảng
('TL001', 'TLO04'),
('TL002', 'TLO03'),
('TL003', 'TLO01'),
('TL004', 'TLO06'),
('TL005', 'TLO01'),
-- Nhánh CNTT & Lập trình
('TL006', 'TLO02'),
('TL007', 'TLO03'),
('TL008', 'TLO02'),
('TL008', 'TLO03'),
('TL009', 'TLO03'),
('TL010', 'TLO03'),
('TL011', 'TLO02'),
('TL012', 'TLO02'),
('TL013', 'TLO02'),
-- Nhánh Khoa học Cơ bản & Toán cao cấp
('TL014', 'TLO05'),
('TL015', 'TLO06'),
('TL016', 'TLO06'),
('TL017', 'TLO06'),
('TL018', 'TLO05'),
('TL019', 'TLO04'),
('TL019', 'TLO05'),
('TL020', 'TLO05'),
-- Nhánh Văn học Việt Nam & Tiểu thuyết
('TL021', 'TLO08'),
('TL021', 'TLO09'),
('TL022', 'TLO08'),
('TL023', 'TLO08'),
('TL024', 'TLO08'),
('TL025', 'TLO09'),
('TL026', 'TLO07'),
('TL026', 'TLO09'),
('TL027', 'TLO09'),
('TL028', 'TLO08'),
-- Nhánh Kinh tế, Quản trị & Marketing
('TL029', 'TLO12'),
('TL030', 'TLO12'),
('TL031', 'TLO11'),
('TL032', 'TLO11'),
('TL033', 'TLO10'),
('TL034', 'TLO12'),
('TL035', 'TLO11');

-- TAI_LIEU_TU_KHOA
INSERT INTO TAI_LIEU_TU_KHOA (ma_tai_lieu, tu_khoa) VALUES
('TL001', N'Hóa sinh'),
('TL001', N'Sinh học phân tử'),
('TL002', N'Lập trình cơ bản'),
('TL003', N'Protein thịt hến'),
('TL004', N'Giải tích'),
('TL006', N'Hệ quản trị cơ sở dữ liệu'),
('TL006', N'Cơ sở dữ liệu'),
('TL007', N'Clean Code'),
('TL007', N'Công nghệ phần mềm'),
('TL008', N'Cấu trúc dữ liệu'),
('TL008', N'Giải thuật'),
('TL009', N'Lập trình thi đấu'),
('TL010', N'Lập trình C++'),
('TL011', N'SQL Server'),
('TL011', N'Cơ sở dữ liệu quan hệ'),
('TL012', N'Học sâu'),
('TL012', N'Thị giác máy tính'),
('TL013', N'Mạng máy tính'),
('TL014', N'Đại số tuyến tính'),
('TL015', N'Giải tích một biến'),
('TL016', N'Giải tích 1'),
('TL017', N'Giải tích 2'),
('TL018', N'Đại số tuyến tính'),
('TL019', N'Phần tử hữu hạn'),
('TL020', N'Toán cao cấp'),
('TL021', N'Văn học Việt Nam'),
('TL021', N'Truyện dài'),
('TL022', N'Tuổi thơ'),
('TL023', N'Văn học thiếu nhi'),
('TL024', N'Truyện ngắn hiện thực'),
('TL025', N'Tiểu thuyết trào phúng'),
('TL026', N'Văn học Nhật Bản'),
('TL027', N'Tiểu thuyết'),
('TL028', N'Văn học 1930-1945'),
('TL029', N'Marketing'),
('TL030', N'Tiếp thị'),
('TL031', N'Quản trị hiện đại'),
('TL032', N'Quản trị học'),
('TL033', N'Kinh tế vi mô'),
('TL034', N'Marketing số'),
('TL034', N'Thương mại điện tử');
GO

-- KHU_VUC
--    KV01-KV06
--    Phủ đủ 4 loại khu vực: 'mượn về', 'đọc tại chỗ', 'tham khảo', 'luận văn'
--    KV01 - KV04: Khu vực nền tảng cho các chuyên ngành khoa học - kỹ thuật
--    KV05 - KV06: Mở rộng không gian lưu trữ cho mảng Văn học, Kinh tế & Ngoại văn
INSERT INTO KHU_VUC (ma_khu_vuc, ten_khu_vuc, tang, suc_chua, loai_khu_vuc) VALUES
('KV01', N'Kho mượn về Khoa học & Kỹ thuật', 1, 5000, 'mượn về'),
('KV02', N'Phòng đọc tự học tầng 2', 2, 200, 'đọc tại chỗ'),
('KV03', N'Phòng tài liệu chuyên ngành', 3, 100, 'tham khảo'),
('KV04', N'Kho Lưu chiểu & Luận văn', 4, 500, 'luận văn'),
('KV05', N'Kho mượn về Văn học & Kinh tế', 2, 4000, 'mượn về'),
('KV06', N'Phòng tham khảo Giáo trình Ngoại văn', 3, 300, 'tham khảo');
GO

-- NHA_CUNG_CAP
--    Phủ 2 trạng thái ('đang hợp tác', 'ngừng hợp tác')
INSERT INTO NHA_CUNG_CAP (ma_ncc, ten_ncc, ma_so_thue, nguoi_lien_he, email, so_nha, duong, phuong_xa, tinh_thanh, trang_thai_hop_tac) VALUES
('NCC01', N'Nhà sách Fahasa', '0304201111', N'Nguyễn Văn An', 'contact@fahasa.com', '387', N'Hai Bà Trưng', N'Phường 8, Quận 3', N'Thành phố Hồ Chí Minh', 'đang hợp tác'),
('NCC02', N'Công ty Sách Phương Nam', '0304202222', N'Lê Thị Bình', 'info@pnc.com.vn', '12', N'Lê Duẩn', N'Bến Nghé, Quận 1', N'Thành phố Hồ Chí Minh', 'ngừng hợp tác'),
('NCC03', N'Công ty Phát hành Sách Ngoại văn Xunhasaba', '0100108888', N'Trần Quốc Cường', 'sales@xunhasaba.com.vn', '32', N'Hai Bà Trưng', N'Tràng Tiền, Hoàn Kiếm', N'Hà Nội', 'đang hợp tác'),
('NCC04', N'Trung tâm Sách Giáo dục & Đại học Miền Nam', '0305129999', N'Phạm Minh Dũng', 'kinhdoanh@sachgiaoduc.vn', '240', N'Trần Bình Trọng', N'Phường 4, Quận 5', N'Thành phố Hồ Chí Minh', 'đang hợp tác'),
('NCC05', N'Công ty Văn hóa Trí Việt (First News)', '0301447777', N'Võ Thanh Hằng', 'support@firstnews.com.vn', '11H', N'Nguyễn Thị Minh Khai', N'Bến Nghé, Quận 1', N'Thành phố Hồ Chí Minh', 'ngừng hợp tác');

-- NCC_SDT
INSERT INTO NCC_SDT (ma_ncc, so_dien_thoai) VALUES
('NCC01', '1900636467'),
('NCC02', '1900123456'),
('NCC03', '02438252860'),
('NCC04', '02838353120'),
('NCC05', '02838227979');

-- PHIEU_NHAP
--    Phủ 3 hình thức nhập:
--    - 'mua' (bắt buộc có ma_ncc: PN001, PN004, PN005, PN006, PN007)
--    - 'nộp lưu chiểu' (ma_ncc = NULL: PN002, PN008)
--    - 'biếu tặng' (ma_ncc = NULL: PN003)
INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ghi_chu, ma_ncc, ma_nv_lap) VALUES
('PN001', '2026-01-05', 'mua', N'Nhập đợt 1 - Tài liệu nền tảng', 'NCC01', 'ND001'),
('PN002', '2026-10-15', 'nộp lưu chiểu', N'Sinh viên nộp luận văn đợt 1', NULL, 'ND001'),
('PN003', '2026-10-20', 'biếu tặng', N'Đối tác trao tặng sách chuyên ngành CNTT', NULL, 'ND001'),
('PN004', '2026-10-25', 'mua', N'Nhập bổ sung giáo trình & sách CNTT', 'NCC03', 'ND001'),
('PN005', '2026-10-28', 'mua', N'Nhập số lượng lớn giáo trình Toán cao cấp & Giải tích', 'NCC04', 'ND001'),
('PN006', '2026-11-02', 'mua', N'Nhập bổ sung sách Văn học & Tiểu thuyết', 'NCC01', 'ND001'),
('PN007', '2026-11-05', 'mua', N'Nhập bổ sung tài liệu Kinh tế, Quản trị & Marketing', 'NCC03', 'ND001'),
('PN008', '2026-11-08', 'nộp lưu chiểu', N'Nộp lưu chiểu luận văn tốt nghiệp & thạc sĩ năm 2025-2026', NULL, 'ND001');

-- CHI_TIET_PHIEU_NHAP
INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu) VALUES
-- PN001: Nhập nền tảng
('PN001', 1, 5, 800000, 'TL001'),
('PN001', 2, 2, 155000, 'TL002'),
-- PN002: Nộp lưu chiểu luận văn TL003
('PN002', 1, 1, 0, 'TL003'),
-- PN003: Biếu tặng sách Clean Code (TL007)
('PN003', 1, 4, 0, 'TL007'),
-- PN004: Nhập lô sách CNTT & Lập trình
('PN004', 1, 5, 950000, 'TL006'),
('PN004', 2, 4, 1100000, 'TL008'),
('PN004', 3, 5, 145000, 'TL009'),
('PN004', 4, 6, 120000, 'TL010'),
('PN004', 5, 5, 135000, 'TL011'),
-- PN005: Nhập lô giáo trình Toán & Khoa học cơ bản
('PN005', 1, 5, 95000, 'TL014'),
('PN005', 2, 5, 98000, 'TL015'),
('PN005', 3, 5, 115000, 'TL016'),
('PN005', 4, 5, 110000, 'TL017'),
('PN005', 5, 3, 780000, 'TL018'),
-- PN006: Nhập lô sách Văn học Việt Nam & Tiểu thuyết
('PN006', 1, 5, 110000, 'TL021'),
('PN006', 2, 4, 85000, 'TL022'),
('PN006', 3, 4, 75000, 'TL023'),
('PN006', 4, 3, 90000, 'TL024'),
('PN006', 5, 3, 88000, 'TL025'),
('PN006', 6, 4, 165000, 'TL026'),
('PN006', 7, 4, 185000, 'TL027'),
-- PN007: Nhập lô sách Kinh tế, Quản trị & Marketing
('PN007', 1, 4, 890000, 'TL029'),
('PN007', 2, 5, 290000, 'TL030'),
('PN007', 3, 4, 175000, 'TL031'),
('PN007', 4, 5, 115000, 'TL032'),
('PN007', 5, 5, 125000, 'TL033'),
('PN007', 6, 1, 65000, 'TL035'),
-- PN008: Nộp lưu chiểu các luận văn mới (TL012, TL019, TL034)
('PN008', 1, 2, 0, 'TL012'),
('PN008', 2, 2, 0, 'TL019'),
('PN008', 3, 2, 0, 'TL034');
GO

-- BAN_SAO
--    Phủ đủ 6 trạng thái: 'sẵn sàng', 'đang mượn', 'đang giữ chỗ', 'hư hỏng', 'mất', 'thanh lý'
--    Các quy tắc nghiệp vụ:
--    - BR23: Tổng số bản sao tạo ra khớp đúng so_luong trên CHI_TIET_PHIEU_NHAP
--    - BR26: Tuyệt đối KHÔNG tạo bản sao vật lý cho e-book (TL004, TL013, TL020, TL028)
--    - BR32: Bản sao luận văn (TL003, TL012, TL019, TL034) chỉ xếp ở khu 'luận văn'
--    Nhóm nền tảng (TL001 - TL003, TL005)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL001 5 trạng thái lưu thông
('TL001', 1, 'sẵn sàng', '2026-01-05', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 2, 'đang mượn', '2026-01-05', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 3, 'đang giữ chỗ', '2026-01-05', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 4, 'hư hỏng', '2026-01-05', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 5, 'mất', '2026-01-05', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
-- TL002: 1 bản thanh lý, 1 bản đang mượn (PM001 của mảng C)
('TL002', 1, 'thanh lý', '2026-01-05', 155000, N'Kệ B2', 'KV03', 'PN001', 2),
('TL002', 2, 'đang mượn', '2026-01-05', 155000, N'Kệ B1', 'KV01', 'PN001', 2),
-- TL003: Bắt buộc xếp ở KV04 (loai_khu_vuc = 'luận văn')
('TL003', 1, 'sẵn sàng', '2026-10-15', 0, N'Kệ LV01', 'KV04', 'PN002', 1);

-- BAN_SAO
--    Nhánh Công nghệ thông tin & Lập trình (TL006 - TL012)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL006 (5 bản từ PN004-1)
('TL006', 1, 'sẵn sàng', '2026-10-25', 950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 2, 'sẵn sàng', '2026-10-25', 950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 3, 'sẵn sàng', '2026-10-25', 950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 4, 'sẵn sàng', '2026-10-25', 950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 5, 'sẵn sàng', '2026-10-25', 950000, N'Kệ NV01', 'KV06', 'PN004', 1),
-- TL007 (4 bản biếu tặng từ PN003-1)
('TL007', 1, 'đang mượn', '2026-10-20', 0, N'Kệ CN02', 'KV01', 'PN003', 1),
('TL007', 2, 'sẵn sàng', '2026-10-20', 0, N'Kệ CN02', 'KV01', 'PN003', 1),
('TL007', 3, 'sẵn sàng', '2026-10-20', 0, N'Kệ CN02', 'KV01', 'PN003', 1),
('TL007', 4, 'sẵn sàng', '2026-10-20', 0, N'Kệ NV01', 'KV06', 'PN003', 1),
-- TL008 (4 bản từ PN004-2)
('TL008', 1, 'sẵn sàng', '2026-10-25', 1100000, N'Kệ CN03', 'KV01', 'PN004', 2),
('TL008', 2, 'sẵn sàng', '2026-10-25', 1100000, N'Kệ CN03', 'KV01', 'PN004', 2),
('TL008', 3, 'sẵn sàng', '2026-10-25', 1100000, N'Kệ CN03', 'KV01', 'PN004', 2),
('TL008', 4, 'sẵn sàng', '2026-10-25', 1100000, N'Kệ NV02', 'KV06', 'PN004', 2),
-- TL009 (5 bản từ PN004-3)
('TL009', 1, 'hư hỏng', '2026-10-25', 145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 2, 'sẵn sàng', '2026-10-25', 145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 3, 'sẵn sàng', '2026-10-25', 145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 4, 'sẵn sàng', '2026-10-25', 145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 5, 'hư hỏng', '2026-10-25', 145000, N'Kệ CN04', 'KV01', 'PN004', 3),
-- TL010 (6 bản từ PN004-4)
('TL010', 1, 'sẵn sàng', '2026-10-25', 120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 2, 'sẵn sàng', '2026-10-25', 120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 3, 'đang mượn', '2026-10-25', 120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 4, 'sẵn sàng', '2026-10-25', 120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 5, 'sẵn sàng', '2026-10-25', 120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 6, 'sẵn sàng', '2026-10-25', 120000, N'Kệ ĐT01', 'KV02', 'PN004', 4),
-- TL011 (5 bản từ PN004-5)
('TL011', 1, 'sẵn sàng', '2026-10-25', 135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 2, 'sẵn sàng', '2026-10-25', 135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 3, 'sẵn sàng', '2026-10-25', 135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 4, 'sẵn sàng', '2026-10-25', 135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 5, 'sẵn sàng', '2026-10-25', 135000, N'Kệ TK01', 'KV03', 'PN004', 5),
-- TL012 (2 bản luận văn từ PN008-1 -> KV04)
('TL012', 1, 'sẵn sàng', '2026-11-08', 0, N'Kệ LV02', 'KV04', 'PN008', 1),
('TL012', 2, 'sẵn sàng', '2026-11-08', 0, N'Kệ LV02', 'KV04', 'PN008', 1);

-- BAN_SAO
--    Nhánh Khoa học Cơ bản & Toán cao cấp (TL014 - TL019)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL014 (5 bản từ PN005-1)
('TL014', 1, 'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 2, 'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 3, 'đang mượn', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 4, 'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 5, 'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
-- TL015 (5 bản từ PN005-2)
('TL015', 1, 'sẵn sàng', '2026-10-28', 98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 2, 'đang mượn', '2026-10-28', 98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 3, 'sẵn sàng', '2026-10-28', 98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 4, 'sẵn sàng', '2026-10-28', 98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 5, 'sẵn sàng', '2026-10-28', 98000, N'Kệ TH02', 'KV01', 'PN005', 2),
-- TL016 (5 bản từ PN005-3)
('TL016', 1, 'sẵn sàng', '2026-10-28', 115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 2, 'đang mượn', '2026-10-28', 115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 3, 'sẵn sàng', '2026-10-28', 115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 4, 'sẵn sàng', '2026-10-28', 115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 5, 'sẵn sàng', '2026-10-28', 115000, N'Kệ TH03', 'KV01', 'PN005', 3),
-- TL017 (5 bản từ PN005-4)
('TL017', 1, 'sẵn sàng', '2026-10-28', 110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 2, 'đang mượn', '2026-10-28', 110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 3, 'sẵn sàng', '2026-10-28', 110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 4, 'sẵn sàng', '2026-10-28', 110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 5, 'sẵn sàng', '2026-10-28', 110000, N'Kệ TH04', 'KV01', 'PN005', 4),
-- TL018 (3 bản từ PN005-5)
('TL018', 1, 'đang mượn', '2026-10-28', 780000, N'Kệ TH05', 'KV01', 'PN005', 5),
('TL018', 2, 'đang mượn', '2026-10-28', 780000, N'Kệ TH05', 'KV01', 'PN005', 5),
('TL018', 3, 'sẵn sàng', '2026-10-28', 780000, N'Kệ NV03', 'KV06', 'PN005', 5),
-- TL019 (2 bản luận văn từ PN008-2 -> KV04)
('TL019', 1, 'sẵn sàng', '2026-11-08', 0, N'Kệ LV03', 'KV04', 'PN008', 2),
('TL019', 2, 'sẵn sàng', '2026-11-08', 0, N'Kệ LV03', 'KV04', 'PN008', 2);

-- BAN_SAO
--    Nhánh Văn học Việt Nam & Tiểu thuyết (TL021 - TL027 -> KV05)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL021 (5 bản từ PN006-1)
('TL021', 1, 'sẵn sàng', '2026-11-02', 110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 2, 'đang mượn', '2026-11-02', 110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 3, 'sẵn sàng', '2026-11-02', 110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 4, 'sẵn sàng', '2026-11-02', 110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 5, 'sẵn sàng', '2026-11-02', 110000, N'Kệ VH01', 'KV05', 'PN006', 1),
-- TL022 (4 bản từ PN006-2)
('TL022', 1, 'sẵn sàng', '2026-11-02', 85000, N'Kệ VH02', 'KV05', 'PN006', 2),
('TL022', 2, 'đang mượn', '2026-11-02', 85000, N'Kệ VH02', 'KV05', 'PN006', 2),
('TL022', 3, 'sẵn sàng', '2026-11-02', 85000, N'Kệ VH02', 'KV05', 'PN006', 2),
('TL022', 4, 'sẵn sàng', '2026-11-02', 85000, N'Kệ VH02', 'KV05', 'PN006', 2),
-- TL023 (4 bản từ PN006-3)
('TL023', 1, 'sẵn sàng', '2026-11-02', 75000, N'Kệ VH03', 'KV05', 'PN006', 3),
('TL023', 2, 'đang mượn', '2026-11-02', 75000, N'Kệ VH03', 'KV05', 'PN006', 3),
('TL023', 3, 'sẵn sàng', '2026-11-02', 75000, N'Kệ VH03', 'KV05', 'PN006', 3),
('TL023', 4, 'sẵn sàng', '2026-11-02', 75000, N'Kệ VH03', 'KV05', 'PN006', 3),
-- TL024 (3 bản từ PN006-4)
('TL024', 1, 'đang mượn', '2026-11-02', 90000, N'Kệ VH04', 'KV05', 'PN006', 4),
('TL024', 2, 'đang mượn', '2026-11-02', 90000, N'Kệ VH04', 'KV05', 'PN006', 4),
('TL024', 3, 'đang giữ chỗ', '2026-11-02', 90000, N'Kệ VH04', 'KV05', 'PN006', 4),
-- TL025 (3 bản từ PN006-5)
('TL025', 1, 'đang mượn', '2026-11-02', 88000, N'Kệ VH05', 'KV05', 'PN006', 5),
('TL025', 2, 'đang mượn', '2026-11-02', 88000, N'Kệ VH05', 'KV05', 'PN006', 5),
('TL025', 3, 'đang mượn', '2026-11-02', 88000, N'Kệ VH05', 'KV05', 'PN006', 5),
-- TL026 (4 bản từ PN006-6)
('TL026', 1, 'sẵn sàng', '2026-11-02', 165000, N'Kệ VH06', 'KV05', 'PN006', 6),
('TL026', 2, 'đang mượn', '2026-11-02', 165000, N'Kệ VH06', 'KV05', 'PN006', 6),
('TL026', 3, 'sẵn sàng', '2026-11-02', 165000, N'Kệ VH06', 'KV05', 'PN006', 6),
('TL026', 4, 'sẵn sàng', '2026-11-02', 165000, N'Kệ VH06', 'KV05', 'PN006', 6),
-- TL027 (4 bản từ PN006-7)
('TL027', 1, 'sẵn sàng', '2026-11-02', 185000, N'Kệ VH07', 'KV05', 'PN006', 7),
('TL027', 2, 'sẵn sàng', '2026-11-02', 185000, N'Kệ VH07', 'KV05', 'PN006', 7),
('TL027', 3, 'sẵn sàng', '2026-11-02', 185000, N'Kệ VH07', 'KV05', 'PN006', 7),
('TL027', 4, 'sẵn sàng', '2026-11-02', 185000, N'Kệ VH07', 'KV05', 'PN006', 7);

-- BAN_SAO
--    Nhánh Kinh tế, Quản trị & Marketing (TL029 - TL035)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL029 (4 bản từ PN007-1)
('TL029', 1, 'sẵn sàng', '2026-11-05', 890000, N'Kệ KT01', 'KV05', 'PN007', 1),
('TL029', 2, 'đang mượn', '2026-11-05', 890000, N'Kệ KT01', 'KV05', 'PN007', 1),
('TL029', 3, 'sẵn sàng', '2026-11-05', 890000, N'Kệ KT01', 'KV05', 'PN007', 1),
('TL029', 4, 'sẵn sàng', '2026-11-05', 890000, N'Kệ NV04', 'KV06', 'PN007', 1),
-- TL030 (5 bản từ PN007-2)
('TL030', 1, 'sẵn sàng', '2026-11-05', 290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 2, 'đang mượn', '2026-11-05', 290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 3, 'sẵn sàng', '2026-11-05', 290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 4, 'sẵn sàng', '2026-11-05', 290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 5, 'sẵn sàng', '2026-11-05', 290000, N'Kệ KT02', 'KV05', 'PN007', 2),
-- TL031 (4 bản từ PN007-3)
('TL031', 1, 'sẵn sàng', '2026-11-05', 175000, N'Kệ KT03', 'KV05', 'PN007', 3),
('TL031', 2, 'đang mượn', '2026-11-05', 175000, N'Kệ KT03', 'KV05', 'PN007', 3),
('TL031', 3, 'sẵn sàng', '2026-11-05', 175000, N'Kệ KT03', 'KV05', 'PN007', 3),
('TL031', 4, 'sẵn sàng', '2026-11-05', 175000, N'Kệ KT03', 'KV05', 'PN007', 3),
-- TL032 (5 bản từ PN007-4)
('TL032', 1, 'sẵn sàng', '2026-11-05', 115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 2, 'sẵn sàng', '2026-11-05', 115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 3, 'sẵn sàng', '2026-11-05', 115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 4, 'sẵn sàng', '2026-11-05', 115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 5, 'sẵn sàng', '2026-11-05', 115000, N'Kệ KT04', 'KV05', 'PN007', 4),
-- TL033 (5 bản từ PN007-5)
('TL033', 1, 'sẵn sàng', '2026-11-05', 125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 2, 'sẵn sàng', '2026-11-05', 125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 3, 'sẵn sàng', '2026-11-05', 125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 4, 'sẵn sàng', '2026-11-05', 125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 5, 'sẵn sàng', '2026-11-05', 125000, N'Kệ KT05', 'KV05', 'PN007', 5),
-- TL034 (2 bản luận văn từ PN008-3 -> KV04)
('TL034', 1, 'sẵn sàng', '2026-11-08', 0, N'Kệ LV04', 'KV04', 'PN008', 3),
('TL034', 2, 'sẵn sàng', '2026-11-08', 0, N'Kệ LV04', 'KV04', 'PN008', 3),
-- TL035 (1 bản sách ngừng phục vụ từ PN007-6 -> trạng thái 'thanh lý')
('TL035', 1, 'thanh lý', '2026-11-05', 65000, N'Kệ TK02', 'KV03', 'PN007', 6);
GO
GO

-- ######################################################################
-- ##### NGUỒN: seed/C_muon_tra.sql
-- ######################################################################

USE libms;
GO

-- PHIEU_MUON
--    Khoảng mã: PM001 - PM036
--    Tham chiếu ma_doc_gia từ DOC_GIA (ND011 - ND054) và ma_nv_xu_ly từ NHAN_VIEN (ND003 - ND007)
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly) VALUES
('PM001', '2026-11-20', 'Mượn giáo trình - Đang mượn còn hạn', 'ND011', 'ND003'),
('PM002', '2026-10-01', 'Mượn sách in - Đang quá hạn', 'ND012', 'ND003'),
('PM003', '2026-04-10', 'Mượn sách in - Đã trả đúng hạn', 'ND013', 'ND004'),
('PM004', '2026-03-15', 'Mượn giáo trình - Trả trễ hạn', 'ND014', 'ND004'),
('PM005', '2026-03-20', 'Mượn sách in - Trả bị hư hỏng', 'ND015', 'ND005'),
('PM006', '2026-03-01', 'Mượn sách in - Báo mất sách', 'ND016', 'ND005'),
('PM007', '2026-04-05', 'Mượn sách in - Đã gia hạn tối đa 2 lần và đã trả', 'ND017', 'ND003'),
-- Lịch sử mượn trả (PM008 - PM026)
('PM008', '2026-10-26', 'Mượn giáo trình CSDL và giải thuật - Trả đúng hạn', 'ND019', 'ND003'),
('PM009', '2026-10-28', 'Mượn giáo trình lập trình - Trả đúng hạn', 'ND020', 'ND005'),
('PM010', '2026-11-02', 'Mượn 3 giáo trình Toán - Trả đúng hạn', 'ND021', 'ND006'),
('PM011', '2026-11-03', 'Mượn tiểu thuyết - Trả đúng hạn', 'ND023', 'ND007'),
('PM012', '2026-11-04', 'Mượn 2 tác phẩm văn học - Trả đúng hạn', 'ND024', 'ND003'),
('PM013', '2026-11-05', 'Giảng viên mượn tài liệu giảng dạy - Gia hạn 1 lần rồi trả', 'ND042', 'ND005'),
('PM014', '2026-11-06', 'Mượn giáo trình Marketing - Trả sớm', 'ND025', 'ND006'),
('PM015', '2026-11-07', 'Mượn sách Marketing bản dịch - Trả đúng hạn', 'ND026', 'ND007'),
('PM016', '2026-11-08', 'Mượn 2 sách Kinh tế - Quản trị - Trả đúng hạn', 'ND027', 'ND003'),
('PM017', '2026-11-09', 'Mượn giáo trình Kinh tế vi mô - Trả trễ 2 ngày', 'ND028', 'ND005'),
('PM018', '2026-11-09', 'Giảng viên mượn 2 giáo trình lập trình - Trả đúng hạn', 'ND043', 'ND006'),
('PM019', '2026-11-10', 'Mượn tiểu thuyết Nhật Bản - Trả trễ 2 ngày', 'ND029', 'ND007'),
('PM020', '2026-11-10', 'Mượn tiểu thuyết Murakami - Trả trễ 6 ngày', 'ND031', 'ND003'),
('PM021', '2026-11-12', 'Mượn giáo trình Giải thuật - Trả bị hư hỏng', 'ND032', 'ND005'),
('PM022', '2026-11-13', 'Mượn giáo trình Giải tích 2 - Trả đúng hạn', 'ND034', 'ND006'),
('PM023', '2026-11-14', 'Giảng viên nhận bản sao đã đặt trước (DT014)', 'ND044', 'ND007'),
('PM024', '2026-11-16', 'Mượn giáo trình Toán cao cấp - Trả đúng hạn', 'ND035', 'ND003'),
('PM025', '2026-11-04', 'Mượn giáo trình Đại số tuyến tính - Trả đúng hạn', 'ND020', 'ND007'),
('PM026', '2026-11-04', 'Mượn giáo trình Đại số tuyến tính - Trả đúng hạn', 'ND021', 'ND003'),
-- Đang mượn còn hạn (PM027 - PM034)
('PM027', '2026-11-24', 'Mượn Chí Phèo - Đang mượn còn hạn', 'ND036', 'ND005'),
('PM028', '2026-11-25', 'Mượn Chí Phèo - Đang mượn còn hạn', 'ND037', 'ND006'),
('PM029', '2026-11-26', 'Mượn Số đỏ và Đại số tuyến tính - Đang mượn còn hạn', 'ND038', 'ND007'),
('PM030', '2026-11-27', 'Mượn Số đỏ - Đang mượn còn hạn', 'ND039', 'ND003'),
('PM031', '2026-11-29', 'Mượn Số đỏ và Đại số tuyến tính - Đang mượn còn hạn', 'ND040', 'ND005'),
('PM032', '2026-11-20', 'Nhân viên khác mượn 4 tiểu thuyết - Đang mượn còn hạn', 'ND054', 'ND006'),
('PM033', '2026-11-22', 'Giảng viên mượn 6 tài liệu giảng dạy - Đang mượn còn hạn', 'ND049', 'ND007'),
('PM034', '2026-11-18', 'Giảng viên mượn Quản trị của tương lai - Đã gia hạn 1 lần', 'ND050', 'ND003'),
-- Đang mượn quá hạn (PM035 - PM036)
('PM035', '2026-10-30', 'Giảng viên mượn Clean Code - Đang quá hạn', 'ND045', 'ND005'),
('PM036', '2026-10-26', 'Nhân viên khác mượn giáo trình lập trình - Đang quá hạn', 'ND052', 'ND006');

-- CHI_TIET_PHIEU_MUON
--    Tham chiếu (ma_tai_lieu, so_thu_tu_ban_sao) tồn tại trong seed/B_tai_lieu.sql
--    và ma_nv_nhan_tra từ NHAN_VIEN (ND003 - ND007) cho các dòng đã trả.
--    Ghi chú (khớp BAN_SAO của mảng B):
--      TL001 #1 'sẵn sàng' (PM007 đã trả), TL001 #2 'đang mượn' (PM002; trước đó PM003 đã trả),
--      TL001 #4 'hư hỏng' (PM005), TL001 #5 'mất' (PM006),
--      TL002 #2 'đang mượn' (PM001; trước đó PM004 nhận theo yêu cầu đặt trước DT005).
--      Một bản sao không có hai dòng mượn chồng thời gian.
INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te, so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra) VALUES
-- Ca 1: Đang mượn còn hạn (14 ngày theo quy định sinh viên)
('PM001', 1, '2026-12-04', NULL, 0, NULL, 'TL002', 2, NULL),
-- Ca 2: Đang quá hạn (bản sao TL001 #2 đang ở trạng thái 'đang mượn' bên mảng B)
('PM002', 1, '2026-10-15', NULL, 0, NULL, 'TL001', 2, NULL),
-- Ca 3: Đã trả đúng hạn (TL001 #2, không trùng thời gian với PM007 trên TL001 #1)
('PM003', 1, '2026-04-24', '2026-04-20', 0, 'bình thường', 'TL001', 2, 'ND004'),
-- Ca 4: Trả trễ hạn 7 ngày (nhận bản TL002 #2 đang giữ chỗ cho DT005)
('PM004', 1, '2026-03-29', '2026-04-05', 0, 'bình thường', 'TL002', 2, 'ND004'),
-- Ca 5: Trả bị hư hỏng (khớp trạng thái 'hư hỏng' của TL001 #4 bên mảng B)
('PM005', 1, '2026-04-03', '2026-04-02', 0, 'hư hỏng', 'TL001', 4, 'ND005'),
-- Ca 6: Báo mất sách (khớp trạng thái 'mất' của TL001 #5 bên mảng B)
('PM006', 1, '2026-03-15', '2026-03-14', 0, 'mất', 'TL001', 5, 'ND005'),
-- Ca 7: Đã gia hạn tối đa 2 lần (14 + 14 + 14 = 42 ngày từ 2026-04-05 -> 2026-05-17)
('PM007', 1, '2026-05-17', '2026-05-15', 2, 'bình thường', 'TL001', 1, 'ND003'),
-- Lịch sử mượn trả (PM008 - PM026)
('PM008', 1, '2026-11-09', '2026-11-05', 0, 'bình thường', 'TL006', 1, 'ND005'),
('PM008', 2, '2026-11-09', '2026-11-08', 0, 'bình thường', 'TL008', 1, 'ND005'),
('PM009', 1, '2026-11-11', '2026-11-10', 0, 'bình thường', 'TL010', 1, 'ND006'),
('PM010', 1, '2026-11-16', '2026-11-12', 0, 'bình thường', 'TL014', 1, 'ND007'),
('PM010', 2, '2026-11-16', '2026-11-12', 0, 'bình thường', 'TL015', 1, 'ND007'),
('PM010', 3, '2026-11-16', '2026-11-14', 0, 'bình thường', 'TL016', 1, 'ND007'),
('PM011', 1, '2026-11-17', '2026-11-16', 0, 'bình thường', 'TL021', 1, 'ND003'),
('PM012', 1, '2026-11-18', '2026-11-17', 0, 'bình thường', 'TL022', 1, 'ND005'),
('PM012', 2, '2026-11-18', '2026-11-17', 0, 'bình thường', 'TL023', 1, 'ND005'),
('PM013', 1, '2027-01-04', '2026-11-30', 1, 'bình thường', 'TL006', 2, 'ND003'),
('PM013', 2, '2027-01-04', '2026-11-30', 1, 'bình thường', 'TL008', 2, 'ND003'),
('PM014', 1, '2026-11-20', '2026-11-09', 0, 'bình thường', 'TL029', 1, 'ND007'),
('PM015', 1, '2026-11-21', '2026-11-20', 0, 'bình thường', 'TL030', 1, 'ND003'),
('PM016', 1, '2026-11-22', '2026-11-21', 0, 'bình thường', 'TL031', 1, 'ND005'),
('PM016', 2, '2026-11-22', '2026-11-21', 0, 'bình thường', 'TL032', 1, 'ND005'),
('PM017', 1, '2026-11-23', '2026-11-25', 0, 'bình thường', 'TL033', 1, 'ND006'),
('PM018', 1, '2026-12-09', '2026-11-25', 0, 'bình thường', 'TL011', 1, 'ND007'),
('PM018', 2, '2026-12-09', '2026-11-25', 0, 'bình thường', 'TL010', 2, 'ND007'),
('PM019', 1, '2026-11-24', '2026-11-26', 0, 'bình thường', 'TL026', 1, 'ND003'),
('PM020', 1, '2026-11-24', '2026-11-30', 0, 'bình thường', 'TL027', 1, 'ND005'),
('PM021', 1, '2026-11-26', '2026-11-20', 0, 'hư hỏng', 'TL009', 1, 'ND006'),
('PM022', 1, '2026-11-27', '2026-11-27', 0, 'bình thường', 'TL017', 1, 'ND007'),
('PM023', 1, '2026-12-14', '2026-11-28', 0, 'bình thường', 'TL018', 1, 'ND005'),
('PM024', 1, '2026-11-30', '2026-11-29', 0, 'bình thường', 'TL014', 2, 'ND006'),
('PM025', 1, '2026-11-18', '2026-11-13', 0, 'bình thường', 'TL018', 1, 'ND003'),
('PM026', 1, '2026-11-18', '2026-11-13', 0, 'bình thường', 'TL018', 2, 'ND003'),
-- Đang mượn còn hạn (PM027 - PM034)
('PM027', 1, '2026-12-08', NULL, 0, NULL, 'TL024', 1, NULL),
('PM028', 1, '2026-12-09', NULL, 0, NULL, 'TL024', 2, NULL),
('PM029', 1, '2026-12-10', NULL, 0, NULL, 'TL025', 1, NULL),
('PM029', 2, '2026-12-10', NULL, 0, NULL, 'TL018', 2, NULL),
('PM030', 1, '2026-12-11', NULL, 0, NULL, 'TL025', 2, NULL),
('PM031', 1, '2026-12-13', NULL, 0, NULL, 'TL025', 3, NULL),
('PM031', 2, '2026-12-13', NULL, 0, NULL, 'TL018', 1, NULL),
('PM032', 1, '2026-12-20', NULL, 0, NULL, 'TL021', 2, NULL),
('PM032', 2, '2026-12-20', NULL, 0, NULL, 'TL022', 2, NULL),
('PM032', 3, '2026-12-20', NULL, 0, NULL, 'TL023', 2, NULL),
('PM032', 4, '2026-12-20', NULL, 0, NULL, 'TL026', 2, NULL),
('PM033', 1, '2026-12-22', NULL, 0, NULL, 'TL014', 3, NULL),
('PM033', 2, '2026-12-22', NULL, 0, NULL, 'TL015', 2, NULL),
('PM033', 3, '2026-12-22', NULL, 0, NULL, 'TL016', 2, NULL),
('PM033', 4, '2026-12-22', NULL, 0, NULL, 'TL017', 2, NULL),
('PM033', 5, '2026-12-22', NULL, 0, NULL, 'TL029', 2, NULL),
('PM033', 6, '2026-12-22', NULL, 0, NULL, 'TL030', 2, NULL),
('PM034', 1, '2027-01-17', NULL, 1, NULL, 'TL031', 2, NULL),
-- Đang mượn quá hạn (PM035 - PM036)
('PM035', 1, '2026-11-29', NULL, 0, NULL, 'TL007', 1, NULL),
('PM036', 1, '2026-11-25', NULL, 0, NULL, 'TL010', 3, NULL);

-- KIỂM TRA SAU KHI CHÈN
SELECT 'PHIEU_MUON' AS bang, COUNT(*) AS so_dong, 36 AS mong_doi FROM PHIEU_MUON
UNION ALL SELECT 'CHI_TIET_PHIEU_MUON', COUNT(*), 53 FROM CHI_TIET_PHIEU_MUON;
GO
GO

-- ######################################################################
-- ##### NGUỒN: seed/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO

-- Seed D phụ thuộc seed B (BAN_SAO) và seed C (PHIEU_MUON, CHI_TIET_PHIEU_MUON), chạy sau hai file đó.
-- Chạy trong 1 transaction: có lỗi thì rollback toàn bộ.
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRAN;

    DECLARE @luc DATETIME = GETDATE();

    -- Điều kiện cần từ seed B: bản TL001 số 3 phải đang 'đang giữ chỗ'
    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 3 AND tinh_trang = 'đang giữ chỗ')
        THROW 51001, N'Seed D cần bản TL001 số 3 đang giữ chỗ từ B.', 1;

    -- Điều kiện cần từ seed B: bản TL024 số 3 phải đang 'đang giữ chỗ' (DT008)
    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL024' AND so_thu_tu_ban_sao = 3 AND tinh_trang = 'đang giữ chỗ')
        THROW 51002, N'Seed D cần bản TL024 số 3 đang giữ chỗ từ B.', 1;

    -- DAT_TRUOC
    INSERT INTO DAT_TRUOC (ma_dat_truoc, ngay_dat, trang_thai, han_nhan, ma_doc_gia, ma_tai_lieu, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho) VALUES
    ('DT001', DATEADD(day, -4, @luc), 'sẵn sàng nhận', DATEADD(day, 1, @luc), 'ND018', 'TL001', 'TL001', 3),
    ('DT002', DATEADD(day, -3, @luc), 'đang chờ', NULL, 'ND019', 'TL001', NULL, NULL),
    ('DT003', DATEADD(day, -2, @luc), 'đang chờ', NULL, 'ND020', 'TL001', NULL, NULL),
    ('DT004', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND021', 'TL001', NULL, NULL),
    ('DT005', '20260301', 'đã nhận', '20260315', 'ND014', 'TL002', 'TL002', 2),
    ('DT006', '20260301', 'đã hủy', NULL, 'ND017', 'TL001', NULL, NULL),
    ('DT007', '20260301', 'hết hạn', '20260305', 'ND013', 'TL001', 'TL001', 3),
    -- Đặt trước bổ sung: hàng đợi TL024, TL025, TL018 và lịch sử (đã nhận, hết hạn, đã hủy)
    ('DT008', DATEADD(day, -3, @luc), 'sẵn sàng nhận', DATEADD(day, 2, @luc), 'ND051', 'TL024', 'TL024', 3),
    ('DT009', DATEADD(day, -2, @luc), 'đang chờ', NULL, 'ND055', 'TL024', NULL, NULL),
    ('DT010', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND056', 'TL024', NULL, NULL),
    ('DT011', DATEADD(day, -2, @luc), 'đang chờ', NULL, 'ND057', 'TL025', NULL, NULL),
    ('DT012', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND058', 'TL025', NULL, NULL),
    ('DT013', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND023', 'TL018', NULL, NULL),
    ('DT014', '20261108', 'đã nhận', '20261116', 'ND044', 'TL018', 'TL018', 1),
    ('DT015', '20261109', 'hết hạn', '20261116', 'ND034', 'TL018', 'TL018', 2),
    ('DT016', '20261109', 'đã hủy', NULL, 'ND023', 'TL018', NULL, NULL);

    -- PHIEU_PHAT
    INSERT INTO PHIEU_PHAT (ma_phieu_phat, ma_phieu_muon, stt_chi_tiet, loai_phat, so_tien, ngay_lap, trang_thai, ngay_thu, ma_nv_thu, phuong_thuc_thu, ly_do_huy) VALUES
    ('PP001', 'PM004', 1, 'quá hạn', 14000, '20260405', 'đã thu', '20260407', 'ND003', 'tiền mặt', NULL),
    ('PP002', 'PM005', 1, 'hư hỏng', 60000, '20260403', 'đã hủy', NULL, NULL, NULL, 'Điều chỉnh biên bản hư hỏng'),
    ('PP003', 'PM006', 1, 'mất', 1200000, '20260314', 'chưa thu', NULL, NULL, NULL, NULL),
    -- Phiếu phạt bổ sung (quá hạn đã thu, quá hạn chưa thu, hư hỏng chưa thu)
    ('PP004', 'PM017', 1, 'quá hạn', 4000, '20261125', 'đã thu', '20261125', 'ND005', 'chuyển khoản', NULL),
    ('PP005', 'PM019', 1, 'quá hạn', 4000, '20261126', 'đã thu', '20261127', 'ND003', 'tiền mặt', NULL),
    ('PP006', 'PM020', 1, 'quá hạn', 12000, '20261130', 'chưa thu', NULL, NULL, NULL, NULL),
    ('PP007', 'PM021', 1, 'hư hỏng', 30000, '20261120', 'chưa thu', NULL, NULL, NULL, NULL);

    -- DANH_GIA
    INSERT INTO DANH_GIA (ma_doc_gia, ma_tai_lieu, so_sao, binh_luan, ngay_danh_gia, trang_thai_hien_thi) VALUES
    ('ND014', 'TL002', 5, 'Ví dụ dễ hiểu.', '20260406', 'hiện'),
    ('ND015', 'TL001', 3, 'Sách cũ, vài trang bị nhòe chữ.', '20260404', 'ẩn'),
    -- Đánh giá bổ sung (mỗi độc giả chỉ đánh giá tài liệu đã mượn, BR18)
    ('ND019', 'TL006', 5, 'Giáo trình rất đầy đủ, ví dụ SQL dễ làm theo.', '20261106', 'hiện'),
    ('ND019', 'TL008', 4, 'Nội dung sâu, hơi khó cho người mới.', '20261109', 'hiện'),
    ('ND020', 'TL010', 4, 'Phù hợp sinh viên năm nhất.', '20261111', 'hiện'),
    ('ND021', 'TL014', 5, 'Trình bày rõ ràng, bài tập đa dạng.', '20261113', 'hiện'),
    ('ND021', 'TL015', 3, 'Tạm ổn, thiếu lời giải chi tiết.', '20261113', 'hiện'),
    ('ND021', 'TL016', 4, 'Giáo trình chuẩn của trường.', '20261115', 'hiện'),
    ('ND023', 'TL021', 5, 'Truyện hay, đọc một mạch hết.', '20261117', 'hiện'),
    ('ND024', 'TL022', 4, 'Nhẹ nhàng, nhiều hoài niệm.', '20261118', 'hiện'),
    ('ND024', 'TL023', 5, 'Sách thiếu nhi kinh điển.', '20261118', 'hiện'),
    ('ND042', 'TL006', 4, 'Dùng làm tài liệu giảng dạy rất tốt.', '20261201', 'hiện'),
    ('ND042', 'TL008', 5, 'Tài liệu tham khảo bắt buộc cho môn giải thuật.', '20261201', 'hiện'),
    ('ND025', 'TL029', 3, 'Nội dung hay nhưng bản tiếng Anh khó đọc.', '20261110', 'hiện'),
    ('ND026', 'TL030', 4, 'Bản dịch dễ hiểu.', '20261121', 'hiện'),
    ('ND027', 'TL031', 5, 'Tư duy quản trị rất đáng đọc.', '20261122', 'hiện'),
    ('ND027', 'TL032', 3, 'Nhiều lý thuyết, ít ví dụ.', '20261122', 'hiện'),
    ('ND028', 'TL033', 4, 'Ví dụ thực tế giúp hiểu cung cầu.', '20261126', 'hiện'),
    ('ND029', 'TL026', 2, 'Cốt truyện chậm, khó theo dõi.', '20261127', 'hiện'),
    ('ND031', 'TL027', 5, 'Hấp dẫn, nhiều tầng ý nghĩa.', '20261201', 'hiện'),
    ('ND032', 'TL009', 2, 'Sách bị rách nhiều trang.', '20261121', 'ẩn'),
    ('ND034', 'TL017', 4, 'Giải tích nhiều biến trình bày rõ.', '20261128', 'hiện'),
    ('ND044', 'TL018', 5, 'Rất phù hợp cho khoa học dữ liệu.', '20261129', 'hiện'),
    ('ND035', 'TL014', 4, 'Cô đọng, dễ ôn thi.', '20261130', 'hiện'),
    ('ND043', 'TL011', 5, 'Chuẩn hóa và T-SQL được giải thích tốt.', '20261126', 'hiện'),
    ('ND043', 'TL010', 4, 'Hợp làm giáo trình nhập môn.', '20261126', 'hiện');

    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO
GO

-- ######################################################################
-- ##### NGUỒN: seed/E_ca_truc_thong_ke.sql
-- ######################################################################

-- =====================================================================
-- LibMS | seed/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: INSERT dữ liệu mẫu, chỉ dùng mã trong khoảng của mảng mình.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Khoảng mã: ca trực CA0001–, thông báo TB0001–
--   [ ] Phủ đủ: 2 tuần ca trực (sáng, chiều, tối), có nhân viên trực 2 khu vực trong một ca.

USE libms;
GO

-- CA_TRUC
--    CA0001-CA0084
INSERT INTO CA_TRUC (ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc) VALUES
('CA0001', 'sáng', '2026-11-23', '07:00', '11:30'),
('CA0002', 'chiều', '2026-11-23', '12:30', '17:00'),
('CA0003', 'tối', '2026-11-23', '17:00', '21:00'),
('CA0004', 'sáng', '2026-11-24', '07:00', '11:30'),
('CA0005', 'chiều', '2026-11-24', '12:30', '17:00'),
('CA0006', 'tối', '2026-11-24', '17:00', '21:00'),
('CA0007', 'sáng', '2026-11-25', '07:00', '11:30'),
('CA0008', 'chiều', '2026-11-25', '12:30', '17:00'),
('CA0009', 'tối', '2026-11-25', '17:00', '21:00'),
('CA0010', 'sáng', '2026-11-26', '07:00', '11:30'),
('CA0011', 'chiều', '2026-11-26', '12:30', '17:00'),
('CA0012', 'tối', '2026-11-26', '17:00', '21:00'),
('CA0013', 'sáng', '2026-11-27', '07:00', '11:30'),
('CA0014', 'chiều', '2026-11-27', '12:30', '17:00'),
('CA0015', 'tối', '2026-11-27', '17:00', '21:00'),
('CA0016', 'sáng', '2026-11-28', '07:00', '11:30'),
('CA0017', 'chiều', '2026-11-28', '12:30', '17:00'),
('CA0018', 'tối', '2026-11-28', '17:00', '21:00'),
('CA0019', 'sáng', '2026-11-29', '07:00', '11:30'),
('CA0020', 'chiều', '2026-11-29', '12:30', '17:00'),
('CA0021', 'tối', '2026-11-29', '17:00', '21:00'),
('CA0022', 'sáng', '2026-11-30', '07:00', '11:30'),
('CA0023', 'chiều', '2026-11-30', '12:30', '17:00'),
('CA0024', 'tối', '2026-11-30', '17:00', '21:00'),
('CA0025', 'sáng', '2026-12-01', '07:00', '11:30'),
('CA0026', 'chiều', '2026-12-01', '12:30', '17:00'),
('CA0027', 'tối', '2026-12-01', '17:00', '21:00'),
('CA0028', 'sáng', '2026-12-02', '07:00', '11:30'),
('CA0029', 'chiều', '2026-12-02', '12:30', '17:00'),
('CA0030', 'tối', '2026-12-02', '17:00', '21:00'),
('CA0031', 'sáng', '2026-12-03', '07:00', '11:30'),
('CA0032', 'chiều', '2026-12-03', '12:30', '17:00'),
('CA0033', 'tối', '2026-12-03', '17:00', '21:00'),
('CA0034', 'sáng', '2026-12-04', '07:00', '11:30'),
('CA0035', 'chiều', '2026-12-04', '12:30', '17:00'),
('CA0036', 'tối', '2026-12-04', '17:00', '21:00'),
('CA0037', 'sáng', '2026-12-05', '07:00', '11:30'),
('CA0038', 'chiều', '2026-12-05', '12:30', '17:00'),
('CA0039', 'tối', '2026-12-05', '17:00', '21:00'),
('CA0040', 'sáng', '2026-12-06', '07:00', '11:30'),
('CA0041', 'chiều', '2026-12-06', '12:30', '17:00'),
('CA0042', 'tối', '2026-12-06', '17:00', '21:00'),
-- Hai tuần tiếp theo (CA0043 - CA0084): 2026-12-07 đến 2026-12-20
('CA0043', 'sáng', '2026-12-07', '07:00', '11:30'),
('CA0044', 'chiều', '2026-12-07', '12:30', '17:00'),
('CA0045', 'tối', '2026-12-07', '17:00', '21:00'),
('CA0046', 'sáng', '2026-12-08', '07:00', '11:30'),
('CA0047', 'chiều', '2026-12-08', '12:30', '17:00'),
('CA0048', 'tối', '2026-12-08', '17:00', '21:00'),
('CA0049', 'sáng', '2026-12-09', '07:00', '11:30'),
('CA0050', 'chiều', '2026-12-09', '12:30', '17:00'),
('CA0051', 'tối', '2026-12-09', '17:00', '21:00'),
('CA0052', 'sáng', '2026-12-10', '07:00', '11:30'),
('CA0053', 'chiều', '2026-12-10', '12:30', '17:00'),
('CA0054', 'tối', '2026-12-10', '17:00', '21:00'),
('CA0055', 'sáng', '2026-12-11', '07:00', '11:30'),
('CA0056', 'chiều', '2026-12-11', '12:30', '17:00'),
('CA0057', 'tối', '2026-12-11', '17:00', '21:00'),
('CA0058', 'sáng', '2026-12-12', '07:00', '11:30'),
('CA0059', 'chiều', '2026-12-12', '12:30', '17:00'),
('CA0060', 'tối', '2026-12-12', '17:00', '21:00'),
('CA0061', 'sáng', '2026-12-13', '07:00', '11:30'),
('CA0062', 'chiều', '2026-12-13', '12:30', '17:00'),
('CA0063', 'tối', '2026-12-13', '17:00', '21:00'),
('CA0064', 'sáng', '2026-12-14', '07:00', '11:30'),
('CA0065', 'chiều', '2026-12-14', '12:30', '17:00'),
('CA0066', 'tối', '2026-12-14', '17:00', '21:00'),
('CA0067', 'sáng', '2026-12-15', '07:00', '11:30'),
('CA0068', 'chiều', '2026-12-15', '12:30', '17:00'),
('CA0069', 'tối', '2026-12-15', '17:00', '21:00'),
('CA0070', 'sáng', '2026-12-16', '07:00', '11:30'),
('CA0071', 'chiều', '2026-12-16', '12:30', '17:00'),
('CA0072', 'tối', '2026-12-16', '17:00', '21:00'),
('CA0073', 'sáng', '2026-12-17', '07:00', '11:30'),
('CA0074', 'chiều', '2026-12-17', '12:30', '17:00'),
('CA0075', 'tối', '2026-12-17', '17:00', '21:00'),
('CA0076', 'sáng', '2026-12-18', '07:00', '11:30'),
('CA0077', 'chiều', '2026-12-18', '12:30', '17:00'),
('CA0078', 'tối', '2026-12-18', '17:00', '21:00'),
('CA0079', 'sáng', '2026-12-19', '07:00', '11:30'),
('CA0080', 'chiều', '2026-12-19', '12:30', '17:00'),
('CA0081', 'tối', '2026-12-19', '17:00', '21:00'),
('CA0082', 'sáng', '2026-12-20', '07:00', '11:30'),
('CA0083', 'chiều', '2026-12-20', '12:30', '17:00'),
('CA0084', 'tối', '2026-12-20', '17:00', '21:00');
GO

-- PHAN_CONG
INSERT INTO PHAN_CONG (ma_nv, ma_ca, ma_khu_vuc, ghi_chu) VALUES
('ND002', 'CA0001', 'KV01', 'Trực quầy mượn trả'),
('ND003', 'CA0001', 'KV02', NULL),
('ND004', 'CA0001', 'KV03', NULL),
('ND005', 'CA0002', 'KV01', NULL),
('ND006', 'CA0002', 'KV02', NULL),
('ND007', 'CA0002', 'KV04', NULL),
('ND002', 'CA0003', 'KV01', NULL),
('ND003', 'CA0003', 'KV02', NULL),
('ND004', 'CA0004', 'KV01', NULL),
('ND005', 'CA0004', 'KV02', NULL),
('ND006', 'CA0004', 'KV03', NULL),
('ND007', 'CA0005', 'KV01', NULL),
('ND002', 'CA0005', 'KV02', NULL),
('ND003', 'CA0005', 'KV04', NULL),
('ND004', 'CA0006', 'KV01', NULL),
('ND004', 'CA0006', 'KV02', 'Kiêm nhiệm thêm khu đọc tại chỗ'),
('ND006', 'CA0007', 'KV01', NULL),
('ND007', 'CA0007', 'KV02', NULL),
('ND002', 'CA0007', 'KV03', NULL),
('ND003', 'CA0008', 'KV01', NULL),
('ND004', 'CA0008', 'KV02', NULL),
('ND005', 'CA0008', 'KV04', NULL),
('ND006', 'CA0009', 'KV01', NULL),
('ND007', 'CA0009', 'KV02', NULL),
('ND002', 'CA0010', 'KV01', NULL),
('ND003', 'CA0010', 'KV02', NULL),
('ND004', 'CA0010', 'KV03', NULL),
('ND005', 'CA0011', 'KV01', NULL),
('ND006', 'CA0011', 'KV02', NULL),
('ND007', 'CA0011', 'KV04', NULL),
('ND002', 'CA0012', 'KV01', NULL),
('ND002', 'CA0012', 'KV02', NULL),
('ND004', 'CA0013', 'KV01', NULL),
('ND005', 'CA0013', 'KV02', NULL),
('ND006', 'CA0013', 'KV03', NULL),
('ND007', 'CA0014', 'KV01', NULL),
('ND002', 'CA0014', 'KV02', NULL),
('ND003', 'CA0014', 'KV04', NULL),
('ND004', 'CA0015', 'KV01', NULL),
('ND005', 'CA0015', 'KV02', NULL),
('ND006', 'CA0016', 'KV01', NULL),
('ND007', 'CA0016', 'KV02', NULL),
('ND003', 'CA0017', 'KV01', NULL),
('ND004', 'CA0022', 'KV01', NULL),
('ND005', 'CA0022', 'KV02', NULL),
('ND006', 'CA0022', 'KV03', NULL),
('ND007', 'CA0023', 'KV01', NULL),
('ND002', 'CA0023', 'KV02', NULL),
('ND003', 'CA0023', 'KV04', NULL),
('ND004', 'CA0024', 'KV01', NULL),
('ND005', 'CA0024', 'KV02', NULL),
('ND006', 'CA0025', 'KV01', NULL),
('ND007', 'CA0025', 'KV02', NULL),
('ND002', 'CA0025', 'KV03', NULL),
('ND003', 'CA0026', 'KV01', NULL),
('ND004', 'CA0026', 'KV02', NULL),
('ND005', 'CA0026', 'KV04', NULL),
('ND006', 'CA0027', 'KV01', NULL),
('ND006', 'CA0027', 'KV02', NULL),
('ND002', 'CA0028', 'KV01', NULL),
('ND003', 'CA0028', 'KV02', NULL),
('ND004', 'CA0028', 'KV03', NULL),
('ND005', 'CA0029', 'KV01', NULL),
('ND006', 'CA0029', 'KV02', NULL),
('ND007', 'CA0029', 'KV04', NULL),
('ND002', 'CA0030', 'KV01', NULL),
('ND003', 'CA0030', 'KV02', NULL),
('ND004', 'CA0031', 'KV01', NULL),
('ND005', 'CA0031', 'KV02', NULL),
('ND006', 'CA0031', 'KV03', NULL),
('ND007', 'CA0032', 'KV01', NULL),
('ND002', 'CA0032', 'KV02', NULL),
('ND003', 'CA0032', 'KV04', NULL),
('ND004', 'CA0033', 'KV01', NULL),
('ND004', 'CA0033', 'KV02', NULL),
('ND006', 'CA0034', 'KV01', NULL),
('ND007', 'CA0034', 'KV02', NULL),
('ND002', 'CA0034', 'KV03', NULL),
('ND003', 'CA0035', 'KV01', NULL),
('ND004', 'CA0035', 'KV02', NULL),
('ND005', 'CA0035', 'KV04', NULL),
('ND006', 'CA0036', 'KV01', NULL),
('ND007', 'CA0036', 'KV02', NULL),
('ND002', 'CA0037', 'KV01', NULL),
('ND003', 'CA0037', 'KV02', NULL),
('ND005', 'CA0038', 'KV01', NULL),
-- Phân công 2 tuần tiếp theo (CA0043 - CA0084), có nhân viên kiêm 2 khu vực trong một ca (BR20)
('ND002', 'CA0043', 'KV01', 'Trực quầy mượn trả'),
('ND003', 'CA0043', 'KV02', NULL),
('ND004', 'CA0043', 'KV03', NULL),
('ND002', 'CA0043', 'KV04', 'Kiêm nhiệm thêm khu vực'),
('ND004', 'CA0044', 'KV01', NULL),
('ND005', 'CA0044', 'KV02', NULL),
('ND006', 'CA0044', 'KV04', NULL),
('ND006', 'CA0045', 'KV01', NULL),
('ND007', 'CA0045', 'KV02', NULL),
('ND009', 'CA0046', 'KV01', NULL),
('ND002', 'CA0046', 'KV02', NULL),
('ND003', 'CA0046', 'KV05', NULL),
('ND003', 'CA0047', 'KV01', NULL),
('ND004', 'CA0047', 'KV02', NULL),
('ND005', 'CA0047', 'KV04', NULL),
('ND005', 'CA0048', 'KV01', NULL),
('ND006', 'CA0048', 'KV02', NULL),
('ND005', 'CA0048', 'KV04', 'Kiêm nhiệm thêm khu vực'),
('ND007', 'CA0049', 'KV01', 'Trực quầy mượn trả'),
('ND009', 'CA0049', 'KV02', NULL),
('ND002', 'CA0049', 'KV03', NULL),
('ND002', 'CA0050', 'KV01', NULL),
('ND003', 'CA0050', 'KV02', NULL),
('ND004', 'CA0050', 'KV04', NULL),
('ND005', 'CA0050', 'KV05', NULL),
('ND004', 'CA0051', 'KV01', NULL),
('ND005', 'CA0051', 'KV02', NULL),
('ND006', 'CA0052', 'KV01', NULL),
('ND007', 'CA0052', 'KV02', NULL),
('ND009', 'CA0052', 'KV03', NULL),
('ND009', 'CA0053', 'KV01', NULL),
('ND002', 'CA0053', 'KV02', NULL),
('ND003', 'CA0053', 'KV04', NULL),
('ND009', 'CA0053', 'KV03', 'Kiêm nhiệm thêm khu vực'),
('ND003', 'CA0054', 'KV01', NULL),
('ND004', 'CA0054', 'KV02', NULL),
('ND005', 'CA0055', 'KV01', 'Trực quầy mượn trả'),
('ND006', 'CA0055', 'KV02', NULL),
('ND007', 'CA0055', 'KV05', NULL),
('ND007', 'CA0056', 'KV01', NULL),
('ND009', 'CA0056', 'KV02', NULL),
('ND002', 'CA0056', 'KV04', NULL),
('ND002', 'CA0057', 'KV01', NULL),
('ND003', 'CA0057', 'KV02', NULL),
('ND004', 'CA0058', 'KV01', NULL),
('ND005', 'CA0058', 'KV02', NULL),
('ND006', 'CA0058', 'KV03', NULL),
('ND004', 'CA0058', 'KV04', 'Kiêm nhiệm thêm khu vực'),
('ND006', 'CA0059', 'KV01', NULL),
('ND007', 'CA0059', 'KV02', NULL),
('ND009', 'CA0059', 'KV04', NULL),
('ND009', 'CA0060', 'KV01', NULL),
('ND002', 'CA0060', 'KV02', NULL),
('ND003', 'CA0061', 'KV01', 'Trực quầy mượn trả'),
('ND004', 'CA0061', 'KV02', NULL),
('ND005', 'CA0061', 'KV03', NULL),
('ND005', 'CA0062', 'KV01', NULL),
('ND006', 'CA0062', 'KV02', NULL),
('ND007', 'CA0062', 'KV04', NULL),
('ND009', 'CA0062', 'KV05', NULL),
('ND007', 'CA0063', 'KV01', NULL),
('ND009', 'CA0063', 'KV02', NULL),
('ND007', 'CA0063', 'KV04', 'Kiêm nhiệm thêm khu vực'),
('ND002', 'CA0064', 'KV01', NULL),
('ND003', 'CA0064', 'KV02', NULL),
('ND004', 'CA0064', 'KV05', NULL),
('ND004', 'CA0065', 'KV01', NULL),
('ND005', 'CA0065', 'KV02', NULL),
('ND006', 'CA0065', 'KV04', NULL),
('ND006', 'CA0066', 'KV01', NULL),
('ND007', 'CA0066', 'KV02', NULL),
('ND009', 'CA0067', 'KV01', 'Trực quầy mượn trả'),
('ND002', 'CA0067', 'KV02', NULL),
('ND003', 'CA0067', 'KV03', NULL),
('ND003', 'CA0068', 'KV01', NULL),
('ND004', 'CA0068', 'KV02', NULL),
('ND005', 'CA0068', 'KV04', NULL),
('ND003', 'CA0068', 'KV03', 'Kiêm nhiệm thêm khu vực'),
('ND005', 'CA0069', 'KV01', NULL),
('ND006', 'CA0069', 'KV02', NULL),
('ND007', 'CA0070', 'KV01', NULL),
('ND009', 'CA0070', 'KV02', NULL),
('ND002', 'CA0070', 'KV03', NULL),
('ND002', 'CA0071', 'KV01', NULL),
('ND003', 'CA0071', 'KV02', NULL),
('ND004', 'CA0071', 'KV04', NULL),
('ND004', 'CA0072', 'KV01', NULL),
('ND005', 'CA0072', 'KV02', NULL),
('ND006', 'CA0073', 'KV01', 'Trực quầy mượn trả'),
('ND007', 'CA0073', 'KV02', NULL),
('ND009', 'CA0073', 'KV05', NULL),
('ND006', 'CA0073', 'KV04', 'Kiêm nhiệm thêm khu vực'),
('ND009', 'CA0074', 'KV01', NULL),
('ND002', 'CA0074', 'KV02', NULL),
('ND003', 'CA0074', 'KV04', NULL),
('ND004', 'CA0074', 'KV05', NULL),
('ND003', 'CA0075', 'KV01', NULL),
('ND004', 'CA0075', 'KV02', NULL),
('ND005', 'CA0076', 'KV01', NULL),
('ND006', 'CA0076', 'KV02', NULL),
('ND007', 'CA0076', 'KV03', NULL),
('ND007', 'CA0077', 'KV01', NULL),
('ND009', 'CA0077', 'KV02', NULL),
('ND002', 'CA0077', 'KV04', NULL),
('ND002', 'CA0078', 'KV01', NULL),
('ND003', 'CA0078', 'KV02', NULL),
('ND002', 'CA0078', 'KV04', 'Kiêm nhiệm thêm khu vực'),
('ND004', 'CA0079', 'KV01', 'Trực quầy mượn trả'),
('ND005', 'CA0079', 'KV02', NULL),
('ND006', 'CA0079', 'KV03', NULL),
('ND006', 'CA0080', 'KV01', NULL),
('ND007', 'CA0080', 'KV02', NULL),
('ND009', 'CA0080', 'KV04', NULL),
('ND009', 'CA0081', 'KV01', NULL),
('ND002', 'CA0081', 'KV02', NULL),
('ND003', 'CA0082', 'KV01', NULL),
('ND004', 'CA0082', 'KV02', NULL),
('ND005', 'CA0082', 'KV05', NULL),
('ND005', 'CA0083', 'KV01', NULL),
('ND006', 'CA0083', 'KV02', NULL),
('ND007', 'CA0083', 'KV04', NULL),
('ND005', 'CA0083', 'KV03', 'Kiêm nhiệm thêm khu vực'),
('ND007', 'CA0084', 'KV01', NULL),
('ND009', 'CA0084', 'KV02', NULL);
GO

-- KIỂM TRA SAU KHI CHÈN
SELECT 'CA_TRUC' AS bang, COUNT(*) AS so_dong, 84 AS mong_doi FROM CA_TRUC
UNION ALL SELECT 'PHAN_CONG', COUNT(*), 210 FROM PHAN_CONG;

-- BR20: không (nhân viên, ca) nào trực quá 2 khu vực
SELECT ma_nv, ma_ca, COUNT(*) AS so_khu_vuc
FROM PHAN_CONG
GROUP BY ma_nv, ma_ca
HAVING COUNT(*) > 2;

-- BR20: không xếp nhân viên đã nghỉ việc
SELECT pc.ma_nv
FROM PHAN_CONG pc
JOIN NHAN_VIEN nv ON nv.ma_nguoi_dung = pc.ma_nv
WHERE nv.trang_thai_lam_viec = 'nghỉ việc';
GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
