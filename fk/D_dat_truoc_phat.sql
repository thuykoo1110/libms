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
