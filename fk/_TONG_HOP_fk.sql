SET NOEXEC ON;
GO

-- ######################################################################
-- ##### NGUỒN: fk/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO
-- Thuộc tính đa trị 
ALTER TABLE NGUOI_DUNG_SDT
    ADD CONSTRAINT fk_nguoi_dung_sdt_nguoi_dung
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG (ma_nguoi_dung);
 
ALTER TABLE DIA_CHI_LIEN_HE
    ADD CONSTRAINT fk_dia_chi_lien_he_nguoi_dung
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG (ma_nguoi_dung);
 
-- Chuyên biệt hóa 
ALTER TABLE DOC_GIA
    ADD CONSTRAINT fk_doc_gia_nguoi_dung
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG (ma_nguoi_dung);
 
ALTER TABLE NHAN_VIEN
    ADD CONSTRAINT fk_nhan_vien_nguoi_dung
    FOREIGN KEY (ma_nguoi_dung) REFERENCES NGUOI_DUNG (ma_nguoi_dung);
 
-- QUAN_LY đệ quy 1:N 
ALTER TABLE NHAN_VIEN
    ADD CONSTRAINT fk_nhan_vien_nhan_vien
    FOREIGN KEY (ma_nguoi_quan_ly) REFERENCES NHAN_VIEN (ma_nguoi_dung);
 
-- Chuyên biệt hóa cấp 2: trỏ về DOC_GIA, KHÔNG trỏ thẳng NGUOI_DUNG 
ALTER TABLE SINH_VIEN
    ADD CONSTRAINT fk_sinh_vien_doc_gia
    FOREIGN KEY (ma_nguoi_dung) REFERENCES DOC_GIA (ma_nguoi_dung);
 
ALTER TABLE GIANG_VIEN
    ADD CONSTRAINT fk_giang_vien_doc_gia
    FOREIGN KEY (ma_nguoi_dung) REFERENCES DOC_GIA (ma_nguoi_dung);
 
ALTER TABLE NHAN_VIEN_KHAC
    ADD CONSTRAINT fk_nhan_vien_khac_doc_gia
    FOREIGN KEY (ma_nguoi_dung) REFERENCES DOC_GIA (ma_nguoi_dung);
 
-- SO_HUU_THE 1:1 
ALTER TABLE THE_THU_VIEN
    ADD CONSTRAINT fk_the_thu_vien_doc_gia
    FOREIGN KEY (ma_doc_gia) REFERENCES DOC_GIA (ma_nguoi_dung);
GO

-- ######################################################################
-- ##### NGUỒN: fk/B_tai_lieu.sql
-- ######################################################################

USE libms;
GO

--   [x] Khóa ngoại của TAI_LIEU (xem mục 3.2 báo cáo BTL1)
ALTER TABLE TAI_LIEU
ADD CONSTRAINT fk_tai_lieu_nha_xuat_ban FOREIGN KEY (ma_nxb) REFERENCES NHA_XUAT_BAN(ma_nxb);

--   [x] Khóa ngoại của TAI_LIEU_TU_KHOA (xem mục 3.2 báo cáo BTL1)
ALTER TABLE TAI_LIEU_TU_KHOA
ADD CONSTRAINT fk_tai_lieu_tu_khoa_tai_lieu FOREIGN KEY (ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu);

--   [x] Khóa ngoại của TAC_GIA (xem mục 3.2 báo cáo BTL1)
--   [x] Khóa ngoại của VIET (xem mục 3.2 báo cáo BTL1)
ALTER TABLE VIET
ADD CONSTRAINT fk_viet_tac_gia FOREIGN KEY (ma_tac_gia) REFERENCES TAC_GIA(ma_tac_gia),
    CONSTRAINT fk_viet_tai_lieu FOREIGN KEY (ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu);

--   [x] Khóa ngoại của NHA_XUAT_BAN (xem mục 3.2 báo cáo BTL1)
--   [x] Khóa ngoại của NXB_SDT (xem mục 3.2 báo cáo BTL1)
ALTER TABLE NXB_SDT
ADD CONSTRAINT fk_nxb_sdt_nha_xuat_ban FOREIGN KEY (ma_nxb) REFERENCES NHA_XUAT_BAN(ma_nxb);

--   [x] Khóa ngoại của THE_LOAI (xem mục 3.2 báo cáo BTL1)
ALTER TABLE THE_LOAI
ADD CONSTRAINT fk_the_loai_the_loai FOREIGN KEY (ma_the_loai_cha) REFERENCES THE_LOAI(ma_the_loai);

--   [x] Khóa ngoại của THUOC (xem mục 3.2 báo cáo BTL1)
ALTER TABLE THUOC
ADD CONSTRAINT fk_thuoc_tai_lieu FOREIGN KEY (ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu),
    CONSTRAINT fk_thuoc_the_loai FOREIGN KEY (ma_the_loai) REFERENCES THE_LOAI(ma_the_loai);

--   [x] Khóa ngoại của KHU_VUC (xem mục 3.2 báo cáo BTL1)
--   [x] Khóa ngoại của BAN_SAO (xem mục 3.2 báo cáo BTL1)
ALTER TABLE BAN_SAO
ADD CONSTRAINT fk_ban_sao_tai_lieu FOREIGN KEY (ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu),
    CONSTRAINT fk_ban_sao_khu_vuc FOREIGN KEY (ma_khu_vuc) REFERENCES KHU_VUC(ma_khu_vuc),
    CONSTRAINT fk_ban_sao_chi_tiet_phieu_nhap FOREIGN KEY (ma_phieu_nhap_nguon, stt_nhap_nguon) REFERENCES CHI_TIET_PHIEU_NHAP(ma_phieu_nhap, stt);

--   [x] Khóa ngoại của NHA_CUNG_CAP (xem mục 3.2 báo cáo BTL1)
--   [x] Khóa ngoại của NCC_SDT (xem mục 3.2 báo cáo BTL1)
ALTER TABLE NCC_SDT
ADD CONSTRAINT fk_ncc_sdt_nha_cung_cap FOREIGN KEY (ma_ncc) REFERENCES NHA_CUNG_CAP(ma_ncc);

--   [x] Khóa ngoại của PHIEU_NHAP (xem mục 3.2 báo cáo BTL1)
ALTER TABLE PHIEU_NHAP
ADD CONSTRAINT fk_phieu_nhap_nha_cung_cap FOREIGN KEY (ma_ncc) REFERENCES NHA_CUNG_CAP(ma_ncc),
    CONSTRAINT fk_phieu_nhap_nhan_vien FOREIGN KEY (ma_nv_lap) REFERENCES NHAN_VIEN(ma_nguoi_dung);

--   [x] Khóa ngoại của CHI_TIET_PHIEU_NHAP (xem mục 3.2 báo cáo BTL1)
ALTER TABLE CHI_TIET_PHIEU_NHAP
ADD CONSTRAINT fk_chi_tiet_phieu_nhap_phieu_nhap FOREIGN KEY (ma_phieu_nhap) REFERENCES PHIEU_NHAP(ma_phieu_nhap),
    CONSTRAINT fk_chi_tiet_phieu_nhap_tai_lieu FOREIGN KEY (ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu);
GO
GO

-- ######################################################################
-- ##### NGUỒN: fk/C_muon_tra.sql
-- ######################################################################

-- =====================================================================
-- LibMS | fk/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY cho mảng C.
-- =====================================================================

USE libms;
GO

-- Liên kết ma_doc_gia trong PHIEU_MUON trỏ tới khóa chính ma_nguoi_dung bảng DOC_GIA
ALTER TABLE PHIEU_MUON
    ADD CONSTRAINT fk_phieu_muon_doc_gia
    FOREIGN KEY (ma_doc_gia) REFERENCES DOC_GIA (ma_nguoi_dung);

-- Liên kết ma_nv_xu_ly trong PHIEU_MUON trỏ tới khóa chính ma_nguoi_dung bảng NHAN_VIEN
ALTER TABLE PHIEU_MUON
    ADD CONSTRAINT fk_phieu_muon_nhan_vien
    FOREIGN KEY (ma_nv_xu_ly) REFERENCES NHAN_VIEN (ma_nguoi_dung);

-- Liên kết ma_phieu_muon trong CHI_TIET_PHIEU_MUON trỏ tới PHIEU_MUON
ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT fk_ctpm_phieu_muon
    FOREIGN KEY (ma_phieu_muon) REFERENCES PHIEU_MUON (ma_phieu_muon);

-- Liên kết khóa ngoại tổ hợp (ma_tai_lieu, so_thu_tu_ban_sao) trỏ tới khóa chính BAN_SAO
ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT fk_ctpm_ban_sao
    FOREIGN KEY (ma_tai_lieu, so_thu_tu_ban_sao)
    REFERENCES BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao);

-- Liên kết ma_nv_nhan_tra (người ghi nhận trả, M3) trỏ tới NHAN_VIEN, cho phép NULL khi dòng chưa trả
ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT fk_ctpm_nv_nhan_tra
    FOREIGN KEY (ma_nv_nhan_tra) REFERENCES NHAN_VIEN (ma_nguoi_dung);
GO
GO

-- ######################################################################
-- ##### NGUỒN: fk/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO
ALTER TABLE DAT_TRUOC
 ADD CONSTRAINT fk_d_dt_reader FOREIGN KEY(ma_doc_gia) REFERENCES DOC_GIA(ma_nguoi_dung),
 CONSTRAINT fk_d_dt_title FOREIGN KEY(ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu),
 CONSTRAINT fk_d_dt_copy FOREIGN KEY(ma_tai_lieu_giu_cho,so_thu_tu_giu_cho)
 REFERENCES BAN_SAO(ma_tai_lieu,so_thu_tu_ban_sao);
ALTER TABLE PHIEU_PHAT
 ADD CONSTRAINT fk_d_pp_loan FOREIGN KEY(ma_phieu_muon,stt_chi_tiet)
 REFERENCES CHI_TIET_PHIEU_MUON(ma_phieu_muon,stt),
 CONSTRAINT fk_d_pp_staff FOREIGN KEY(ma_nv_thu) REFERENCES NHAN_VIEN(ma_nguoi_dung);
ALTER TABLE DANH_GIA
 ADD CONSTRAINT fk_d_dg_reader FOREIGN KEY(ma_doc_gia) REFERENCES DOC_GIA(ma_nguoi_dung),
 CONSTRAINT fk_d_dg_title FOREIGN KEY(ma_tai_lieu) REFERENCES TAI_LIEU(ma_tai_lieu);
GO
GO

-- ######################################################################
-- ##### NGUỒN: fk/E_ca_truc_thong_ke.sql
-- ######################################################################

-- =====================================================================
-- LibMS | fk/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY cho các bảng của mảng này.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Khóa ngoại của CA_TRUC (xem mục 3.2 báo cáo BTL1)
--   [ ] Khóa ngoại của PHAN_CONG (xem mục 3.2 báo cáo BTL1)

USE libms;
GO
ALTER TABLE PHAN_CONG
    ADD CONSTRAINT fk_phan_cong_nhan_vien
    FOREIGN KEY (ma_nv) REFERENCES NHAN_VIEN (ma_nguoi_dung);
ALTER TABLE PHAN_CONG
    ADD CONSTRAINT fk_phan_cong_ca_truc
    FOREIGN KEY (ma_ca) REFERENCES CA_TRUC (ma_ca);
ALTER TABLE PHAN_CONG
    ADD CONSTRAINT fk_phan_cong_khu_vuc
    FOREIGN KEY (ma_khu_vuc) REFERENCES KHU_VUC (ma_khu_vuc);
GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
