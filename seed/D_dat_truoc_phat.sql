USE libms;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
 DECLARE @luc datetime=GETDATE();
 IF NOT EXISTS(SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu='TL001' AND so_thu_tu_ban_sao=3 AND tinh_trang='dang_giu_cho')
 THROW 51001,N'Seed D cần bản TL001 số 3 đang giữ chỗ từ B.',1;
 INSERT INTO DAT_TRUOC(ma_dat_truoc,ngay_dat,trang_thai,han_nhan,ma_doc_gia,ma_tai_lieu,ma_tai_lieu_giu_cho,so_thu_tu_giu_cho) VALUES
 ('DT001',DATEADD(day,-4,@luc),'san_sang_nhan',DATEADD(day,1,@luc),'ND018','TL001','TL001',3),
 ('DT002',DATEADD(day,-3,@luc),'dang_cho',NULL,'ND019','TL001',NULL,NULL),
 ('DT003',DATEADD(day,-2,@luc),'dang_cho',NULL,'ND020','TL001',NULL,NULL),
 ('DT004',DATEADD(day,-1,@luc),'dang_cho',NULL,'ND021','TL001',NULL,NULL),
 ('DT005','20260301','da_nhan','20260315','ND014','TL002','TL002',2),
 ('DT006','20260301','da_huy',NULL,'ND017','TL001',NULL,NULL),
 ('DT007','20260301','het_han','20260305','ND013','TL001','TL001',3);
 INSERT INTO PHIEU_PHAT(ma_phieu_phat,ma_phieu_muon,stt_chi_tiet,loai_phat,so_tien,ngay_lap,trang_thai,ngay_thu,ma_nv_thu,phuong_thuc_thu,ly_do_huy) VALUES
 ('PP001','PM004',1,'qua_han',14000,'20260405','da_thu','20260407','ND003','tien_mat',NULL),
 ('PP002','PM005',1,'hu_hong',60000,'20260403','da_huy',NULL,NULL,NULL,'Điều chỉnh biên bản hư hỏng'),
 ('PP003','PM006',1,'mat',1200000,'20260314','chua_thu',NULL,NULL,NULL,NULL);
 INSERT INTO DANH_GIA(ma_doc_gia,ma_tai_lieu,so_sao,binh_luan,ngay_danh_gia,trang_thai_hien_thi) VALUES
 ('ND014','TL002',5,'Ví dụ dễ hiểu.','20260406','hien'),
 ('ND015','TL001',3,'Sách cũ, vài trang bị nhòe chữ.','20260404','an');
 COMMIT;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
GO
