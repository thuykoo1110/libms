-- Chọn database demo trong SSMS trước khi chạy.
GO
-- 01   2.1.a Thêm
BEGIN TRY
 BEGIN TRAN;
 SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='KY_TEST';
EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='KY_TEST',
      @pham_vi_ap_dung='tất cả', @gia_tri='3';
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='KY_TEST';IF NOT (EXISTS(SELECT 1 FROM THAM_SO_HE_THONG WHERE ma_tham_so='KY_TEST' AND gia_tri='3')) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 01: 2.1.a Thêm';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 02   Sai quyền
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND003', @ma_tham_so='KY_TEST',
      @pham_vi_ap_dung='tất cả', @gia_tri='3';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50021 OR CHARINDEX(N'Chỉ quản trị viên', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 02' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 03   Trùng khóa
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='SO_NGAY_GIU_CHO',
      @pham_vi_ap_dung='tất cả', @gia_tri='3';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Tham số đã tồn tại', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 03' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 04   Sai phạm vi
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='KY_TEST',
      @pham_vi_ap_dung='abc', @gia_tri='3';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Phạm vi áp dụng không hợp lệ', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 04' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 05   Giờ sai
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='GIO_BAT_DAU',
      @pham_vi_ap_dung='ca sáng', @gia_tri='27:61';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Giờ phải có dạng HH:MM', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 05' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06   Sai tỷ lệ
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='TY_LE_PHAT_MAT',
      @pham_vi_ap_dung='tất cả', @gia_tri='99';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'tối thiểu 100%', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 06' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06a Giờ bắt đầu phải trước
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='GIO_BAT_DAU',
        @pham_vi_ap_dung='ca sáng', @gia_tri='11:30';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Giờ bắt đầu phải trước', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06a' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06b Quy định mượn
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='SO_NGAY_MUON',
        @pham_vi_ap_dung='tất cả', @gia_tri='7';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Quy định mượn', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06b' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06c phải lớn hơn 0
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='MUC_PHAT_QUA_HAN',
        @pham_vi_ap_dung='tất cả', @gia_tri='0';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'phải lớn hơn 0', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06c' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06d Giờ kết thúc phải sau
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='GIO_KET_THUC',
        @pham_vi_ap_dung='ca sáng', @gia_tri='06:59';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Giờ kết thúc phải sau', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06d' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06e Tham số dùng chung
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='NGUONG_NO_PHAT',
        @pham_vi_ap_dung='sinh viên', @gia_tri='5';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Tham số dùng chung', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06e' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 07   2.2.a INSERT hợp lệ
BEGIN TRY
 BEGIN TRAN;
 INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet) VALUES('PPTEST','quá hạn',2000,GETDATE(),'PM006',1); SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST';
 ROLLBACK;
 PRINT N'PASS 07: 2.2.a INSERT hợp lệ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 08   INSERT mới đã thu
BEGIN TRY
 BEGIN TRAN;
 INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet,trang_thai,ngay_thu,phuong_thuc_thu,ma_nv_thu) VALUES('PPTEST','quá hạn',2000,GETDATE(),'PM006',1,'đã thu',GETDATE(),'tiền mặt','ND003');
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 THROW;
 SELECT 'PASS 08' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 09   Thu đúng
BEGIN TRY
 BEGIN TRAN;
 SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003'; EXEC dbo.sp_thu_phat 'PP003','ND003','tiền mặt'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003';IF NOT (EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003' AND trang_thai='đã thu')) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 09: Thu đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 10   Sửa nhiều dòng gồm phiếu đã thu
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET so_tien=so_tien+1 WHERE ma_phieu_phat IN ('PP001','PP003');
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50017 THROW;
 SELECT 'PASS 10' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 11   Xóa đã thu
BEGIN TRY
 BEGIN TRAN;
 DELETE PHIEU_PHAT WHERE ma_phieu_phat='PP001';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50019 THROW;
 SELECT 'PASS 11' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 12   Xóa chưa thu
BEGIN TRY
 BEGIN TRAN;
 DELETE PHIEU_PHAT WHERE ma_phieu_phat='PP003'; IF @@ROWCOUNT<>1 THROW 51998,N'Sai số dòng.',1;
 ROLLBACK;
 PRINT N'PASS 12: Xóa chưa thu';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 13   Hủy đúng
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_phieu_phat 'PP003','ND003',N'Điều chỉnh'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 PRINT N'PASS 13: Hủy đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 14   Hủy lại
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_phieu_phat 'PP002','ND003','Test';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 THROW;
 SELECT 'PASS 14' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 15   Thu lại
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_thu_phat 'PP001','ND003','tiền mặt';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50017 THROW;
 SELECT 'PASS 15' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- Kiểm tra trực tiếp trigger khi mở lại phiếu đã hủy, không đi qua thủ tục.
BEGIN TRY
 BEGIN TRAN;
 UPDATE dbo.PHIEU_PHAT SET trang_thai='chua_thu', ly_do_huy=NULL WHERE ma_phieu_phat='PP002';
 ROLLBACK;
 THROW 51999,N'Trigger chưa chặn mở lại phiếu đã hủy.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 THROW;
 PRINT N'ĐẠT: trigger đã chặn mở lại phiếu.';
END CATCH;
GO

-- 16   Đánh giá đúng
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_danh_gia 'ND014','TL002',4,N'Rõ ràng'; SELECT * FROM DANH_GIA WHERE ma_doc_gia='ND014';
 ROLLBACK;
 PRINT N'PASS 16: Đánh giá đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 17   BR18 ghi trực tiếp
BEGIN TRY
 BEGIN TRAN;
 INSERT DANH_GIA(ma_doc_gia,ma_tai_lieu,so_sao,ngay_danh_gia) VALUES('ND018','TL001',5,GETDATE());
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50018 THROW;
 SELECT 'PASS 17' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 18   Hủy và cấp lại FIFO
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_dat_truoc 'DT001','ND018';IF NOT (EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_dat_truoc='DT002' AND trang_thai='sẵn sàng nhận')) THROW 51998,N'Sai kết quả mong đợi.',1; SELECT * FROM DAT_TRUOC WHERE ma_dat_truoc IN ('DT001','DT002');
 ROLLBACK;
 PRINT N'PASS 18: Hủy và cấp lại FIFO';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 19   Sai chủ yêu cầu
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_dat_truoc 'DT001','ND011';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50014 THROW;
 SELECT 'PASS 19' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 20   Sai mã bản sao
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_phan_bo_ban_sao 'TL002',-1;
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50012 THROW;
 SELECT 'PASS 20' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 21   Đặt hợp lệ
BEGIN TRY
 BEGIN TRAN;
 UPDATE THE_THU_VIEN SET ngay_cap=DATEADD(day,-1,GETDATE()),ngay_het_han=DATEADD(day,60,GETDATE()),trang_thai='hoạt động' WHERE ma_doc_gia='ND022';
UPDATE BAN_SAO SET tinh_trang='đang mượn' WHERE ma_tai_lieu='TL001' AND tinh_trang='sẵn sàng' AND so_thu_tu_ban_sao=1;
EXEC dbo.sp_dat_truoc 'DTTEST','ND022','TL001'; SELECT * FROM DAT_TRUOC WHERE ma_dat_truoc='DTTEST';
 ROLLBACK;
 PRINT N'PASS 21: Đặt hợp lệ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 22   Sai tài liệu
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_dat_truoc 'DTTEST','ND022','TLNONE';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50013 THROW;
 SELECT 'PASS 22' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 23   Phần thêm lập phạt thật
BEGIN TRY
 BEGIN TRAN;
 UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te=DATEADD(day,3,han_tra),ma_nv_nhan_tra='ND003',tinh_trang_khi_tra='bình thường' WHERE ma_phieu_muon='PM002' AND stt=1; EXEC dbo.sp_lap_phieu_phat 'PPTEST','PM002',1,'quá hạn',NULL,'ND003'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST';IF NOT (EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST' AND so_tien=6000)) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 23: Phần thêm lập phạt thật';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 24   Chưa trả
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_lap_phieu_phat 'PPTEST','PM002',1,'quá hạn',NULL,'ND003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50029 THROW;
 SELECT 'PASS 24' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 25   Trần hư hỏng
BEGIN TRY
 BEGIN TRAN;
 UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te=DATEADD(day,400,han_tra),ma_nv_nhan_tra='ND003',tinh_trang_khi_tra='hư hỏng' WHERE ma_phieu_muon='PM002' AND stt=1; EXEC dbo.sp_lap_phieu_phat 'PPT1','PM002',1,'quá hạn',NULL,'ND003'; EXEC dbo.sp_lap_phieu_phat 'PPT2','PM002',1,'hư hỏng',999999,'ND003'; DECLARE @gia_bia decimal(18,0), @ngay_phat decimal(18,4), @ty_le decimal(18,4);
 SELECT @gia_bia=t.gia_bia FROM CHI_TIET_PHIEU_MUON c JOIN TAI_LIEU t ON t.ma_tai_lieu=c.ma_tai_lieu WHERE c.ma_phieu_muon='PM002' AND c.stt=1;
 SELECT @ngay_phat=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('MUC_PHAT_QUA_HAN','tất cả')),
        @ty_le=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('TY_LE_PHAT_MAT','tất cả'));
 DECLARE @qh decimal(18,0)=CASE WHEN 400*@ngay_phat>@gia_bia THEN @gia_bia ELSE 400*@ngay_phat END;
 DECLARE @hh decimal(18,0);
 SELECT @hh=MIN(v) FROM (VALUES (CAST(999999 AS decimal(18,0))),(@gia_bia),(ROUND(@gia_bia*@ty_le/100,0)-@qh)) x(v);
 IF NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPT1' AND so_tien=@qh)
 OR NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPT2' AND so_tien=@hh)
 THROW 51998,N'BR16: Số tiền lưu trên phiếu khác mức trần dự kiến.',1;
 SELECT * FROM PHIEU_PHAT WHERE ma_phieu_muon='PM002';
 ROLLBACK;
 PRINT N'PASS 25: Trần hư hỏng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 26   CHECK DAT_TRUOC dt_title
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET ma_tai_lieu_giu_cho='TL001' WHERE ma_dat_truoc='DT005';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_title',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 26' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 27   CHECK DAT_TRUOC dt_state
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET trang_thai='sai' WHERE ma_dat_truoc='DT006';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_state',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 27' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 28   CHECK DAT_TRUOC dt_date
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET han_nhan=DATEADD(day,-1,ngay_dat) WHERE ma_dat_truoc='DT007';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_date',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 28' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 29   CHECK DAT_TRUOC dt_pair
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET so_thu_tu_giu_cho=NULL WHERE ma_dat_truoc='DT007';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_pair',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 29' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 30   CHECK DAT_TRUOC dt_ready
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET han_nhan=NULL WHERE ma_dat_truoc='DT001';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_ready',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 30' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 31   CHECK DAT_TRUOC dt_wait
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET han_nhan=DATEADD(day,1,ngay_dat) WHERE ma_dat_truoc='DT002';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_wait',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 31' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 32   CHECK DAT_TRUOC so_thu_tu_giu_cho=0
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET so_thu_tu_giu_cho=0 WHERE ma_dat_truoc='DT007';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 THROW;
 SELECT 'PASS 32' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 33   CHECK PHIEU_PHAT pp_money
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET so_tien=-1 WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_money',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 33' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 34   CHECK PHIEU_PHAT pp_type
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET loai_phat='sai' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_type',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 34' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 35   CHECK PHIEU_PHAT stt_chi_tiet=0
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET stt_chi_tiet=0 WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 THROW;
 SELECT 'PASS 35' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 36   CHECK PHIEU_PHAT trang_thai='sai'
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='sai' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 THROW;
 SELECT 'PASS 36' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 37   CHECK PHIEU_PHAT pp_cancel
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã hủy' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_cancel',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 37' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 38   CHECK PHIEU_PHAT pp_payment
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=GETDATE(),phuong_thuc_thu='tiền mặt' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_payment',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 38' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 39   CHECK PHIEU_PHAT pp_method
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=GETDATE(),phuong_thuc_thu='sai',ma_nv_thu='ND003' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_method',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 39' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 40   CHECK PHIEU_PHAT pp_date
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=DATEADD(day,-1,ngay_lap),phuong_thuc_thu='tiền mặt',ma_nv_thu='ND003' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_date',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 40' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 41   CHECK DANH_GIA dg_star
BEGIN TRY
 BEGIN TRAN;
 UPDATE DANH_GIA SET so_sao=6 WHERE ma_doc_gia='ND014';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dg_star',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 41' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 42   CHECK DANH_GIA dg_state
BEGIN TRY
 BEGIN TRAN;
 UPDATE DANH_GIA SET trang_thai_hien_thi='sai' WHERE ma_doc_gia='ND014';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dg_state',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 42' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 43   Khóa thẻ tài khoản và hủy giữ chỗ
BEGIN TRY
 BEGIN TRAN;
 UPDATE NGUOI_DUNG SET trang_thai_tai_khoan='khóa' WHERE ma_nguoi_dung='ND018'; EXEC dbo.sp_d_huy_dat_truoc_he_thong 'ND018',NULL;IF NOT (EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_dat_truoc='DT001' AND trang_thai='đã hủy')) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 43: Khóa thẻ tài khoản và hủy giữ chỗ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 44   Từ chối hủy hệ thống khi tài khoản còn hoạt động
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_d_huy_dat_truoc_he_thong 'ND018',NULL;
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50014 THROW;
 SELECT 'PASS 44' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 45   Hàm tổng nợ và vị trí đầu hàng
BEGIN TRY
 BEGIN TRAN;
 SELECT dbo.fn_tong_no_phat('ND016') AS no,dbo.fn_thu_tu_hang_doi('DT002') AS vi_tri;IF NOT (dbo.fn_tong_no_phat('ND016')=1200000 AND ISNULL(dbo.fn_thu_tu_hang_doi('DT002'),0)=1) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 45: Hàm tổng nợ và vị trí đầu hàng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO

-- 46   BR18 - đổi đánh giá qua tài liệu chưa từng mượn
BEGIN TRY
 BEGIN TRAN;
 UPDATE DANH_GIA SET ma_tai_lieu='TL002' WHERE ma_doc_gia='ND015' AND ma_tai_lieu='TL001';
 ROLLBACK;
 THROW 51999,N'FAIL: Đổi được tài liệu chưa từng mượn.',1;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50018 THROW;
END CATCH;
GO
-- 47   FR33 - kiểm tra tổng hai tháng trên seed đã chốt
IF NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ngay_lap>='20260301' AND ngay_lap<'20260401' AND trang_thai<>'đã hủy' AND loai_phat='mất' HAVING SUM(so_tien)=1200000)
 OR NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ngay_lap>='20260401' AND ngay_lap<'20260501' AND trang_thai<>'đã hủy' AND loai_phat='quá hạn' HAVING SUM(so_tien)=12000)
 THROW 51998,N'FR33: Kiểm tra seed và tổng tháng.',1;
GO
-- 48   BR13 - còn bản khả dụng thì không cho đặt
BEGIN TRY
 BEGIN TRAN;
 UPDATE THE_THU_VIEN SET ngay_cap=DATEADD(day,-1,GETDATE()),ngay_het_han=DATEADD(day,60,GETDATE()),trang_thai='hoạt động' WHERE ma_doc_gia='ND022';
 UPDATE BAN_SAO SET tinh_trang='sẵn sàng' WHERE ma_tai_lieu='TL001' AND so_thu_tu_ban_sao=1;
 EXEC dbo.sp_dat_truoc 'DTTEST','ND022','TL001';
 ROLLBACK;
 THROW 51999,N'FAIL: Cho đặt khi còn bản khả dụng.',1;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50013 THROW;
END CATCH;
GO
-- 49   Hàm fn_phat_tam_tinh - ca lỗi đầu vào (NULL, rỗng, không tồn tại)
BEGIN TRY
 DECLARE @p_null DECIMAL(18,0) = dbo.fn_phat_tam_tinh(NULL);
 DECLARE @p_rong DECIMAL(18,0) = dbo.fn_phat_tam_tinh('   ');
 DECLARE @p_khong_ton_tai DECIMAL(18,0) = dbo.fn_phat_tam_tinh('ND999');
 SELECT @p_null AS ket_qua_null, @p_rong AS ket_qua_rong, @p_khong_ton_tai AS ket_qua_khong_ton_tai;
 IF NOT (@p_null = -1 AND @p_rong = -1 AND @p_khong_ton_tai = -1)
  THROW 51998, N'Sai kết quả mong đợi cho ca lỗi fn_phat_tam_tinh.', 1;
 PRINT N'PASS 49: fn_phat_tam_tinh ca lỗi trả về -1';
END TRY
BEGIN CATCH
 THROW;
END CATCH;
GO
-- 50   Hàm fn_phat_tam_tinh - ca đúng (độc giả quá hạn ND012 và không quá hạn ND004)
BEGIN TRY
 DECLARE @p_qua_han DECIMAL(18,0) = dbo.fn_phat_tam_tinh('ND012');
 DECLARE @p_khong_qua_han DECIMAL(18,0) = dbo.fn_phat_tam_tinh('ND004');
 DECLARE @ky_vong_nd012 DECIMAL(18,0) = DATEDIFF(DAY, '2026-10-15', CAST(GETDATE() AS DATE)) * 2000;
 SELECT @p_qua_han AS phat_nd012, @ky_vong_nd012 AS ky_vong_nd012, @p_khong_qua_han AS phat_nd004;
 IF NOT (@p_qua_han = @ky_vong_nd012 AND @p_khong_qua_han = 0)
  THROW 51998, N'Sai kết quả mong đợi cho ca đúng fn_phat_tam_tinh.', 1;
 PRINT N'PASS 50: fn_phat_tam_tinh ca đúng hợp lệ';
END TRY
BEGIN CATCH
 THROW;
END CATCH;
GO
