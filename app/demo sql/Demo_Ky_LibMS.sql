-- Demo_Ky_LibMS.sql - Nguyễn Khang Kỳ
-- Bám PROJECT_CONTEXT(2).txt ngày 08/12/2026.
-- Thống nhất database libms với các script demo của nhóm.
-- SSMS: tạo và nạp đầy đủ CSDL libms demo trước khi chạy.
-- Chạy toàn bộ bằng F5 trong New Query hoặc bôi đen từ IF DB_NAME() đến END CATCH của ca. Mỗi ca ROLLBACK, không dùng trên CSDL thật.
USE libms;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT<>0 THROW 51990,N'Mở New Query không có giao dịch đang chạy.',1;
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF CONVERT(sysname,DATABASEPROPERTYEX(DB_NAME(),'Collation')) <> N'Vietnamese_100_CI_AS_SC_UTF8'
 THROW 51990,N'CSDL libms chưa dùng đúng collation UTF-8 của nhóm.',1;
IF OBJECT_ID('dbo.sp_them_tham_so','P') IS NULL
 OR OBJECT_ID('dbo.sp_cap_nhat_tham_so','P') IS NULL
 OR OBJECT_ID('dbo.sp_xoa_tham_so','P') IS NULL
 OR OBJECT_ID('dbo.sp_dang_ky_doc_gia','P') IS NULL
 OR OBJECT_ID('dbo.sp_lap_phieu_phat','P') IS NULL
 OR OBJECT_ID('dbo.sp_thu_phat','P') IS NULL
 OR OBJECT_ID('dbo.sp_huy_phieu_phat','P') IS NULL
 OR OBJECT_ID('dbo.fn_ngay_het_han_the','FN') IS NULL
 OR OBJECT_ID('dbo.fn_kiem_tra_quan_tri','FN') IS NULL
 OR OBJECT_ID('dbo.fn_kiem_tra_tham_so','FN') IS NULL
 OR NOT EXISTS(SELECT 1 FROM sys.triggers WHERE object_id=OBJECT_ID('dbo.trg_d_phieu_phat') AND is_disabled=0)
 THROW 51990,N'Cần nạp đủ thủ tục, hàm và trigger bản mới.',1;
IF EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so IN ('KY_TEST','KY_DEMO_M11'))
 OR EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PPTEST')
 THROW 51990,N'Mã demo đã tồn tại. Không tự động xóa.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_PHIEU_MUON WHERE ma_phieu_muon='PM002' AND stt=1 AND ngay_tra_thuc_te IS NULL)
 OR NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PP001' AND trang_thai='đã thu')
 OR NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PP002' AND trang_thai='đã hủy')
 OR NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PP003' AND trang_thai='chưa thu')
 THROW 51990,N'Dữ liệu mẫu đã thay đổi. Dùng bản demo sạch.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so='MUC_PHAT_QUA_HAN' AND pham_vi_ap_dung='tất cả' AND TRY_CONVERT(decimal(18,4),gia_tri)=2000)
 THROW 51990,N'Mức phạt mẫu phải là 2000 đồng/ngày.',1;
SELECT DB_NAME() AS ten_csdl, CAST(GETDATE() AS DATE) AS ngay_may_chu;
SELECT o.name,o.type_desc,t.is_disabled FROM sys.objects o
LEFT JOIN sys.triggers t ON t.object_id=o.object_id
WHERE o.name IN ('sp_them_tham_so','sp_cap_nhat_tham_so','sp_xoa_tham_so','sp_dang_ky_doc_gia','sp_lap_phieu_phat','sp_thu_phat','sp_huy_phieu_phat','trg_d_phieu_phat');
SELECT name AS ten_tham_so,parameter_id FROM sys.parameters
WHERE object_id=OBJECT_ID('dbo.sp_them_tham_so') ORDER BY parameter_id;
SELECT ma_tham_so,pham_vi_ap_dung,gia_tri FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so IN ('GIO_BAT_DAU','GIO_KET_THUC','MUC_PHAT_QUA_HAN','TY_LE_PHAT_MAT','THOI_HAN_THE','SO_NGAY_GIU_CHO');
SELECT ma_phieu_phat,loai_phat,so_tien,trang_thai FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat IN ('PP001','PP002','PP003');


IF NOT EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so='GIO_BAT_DAU' AND pham_vi_ap_dung='ca sáng' AND gia_tri='07:00')
 OR NOT EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so='GIO_KET_THUC' AND pham_vi_ap_dung='ca sáng' AND gia_tri='11:30')
 THROW 51990,N'Giờ ca sáng khác seed mẫu 07:00–11:30.',1;
IF dbo.fn_kiem_tra_quan_tri('ND001') IS NOT NULL
 OR ISNULL(dbo.fn_kiem_tra_quan_tri('ND003'),N'') NOT LIKE N'%Chỉ quản trị viên%'
 THROW 51990,N'Quyền ND001/ND003 khác dữ liệu mẫu.',1;

/* 01. INSERT - 2.1.a */
-- 01   2.1.a Thêm
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 02   Sai quyền
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 03   Trùng khóa
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 04   Sai phạm vi
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 05   Giờ sai
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 06   Sai tỷ lệ
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 06a Giờ bắt đầu phải trước
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 06b Quy định mượn
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 06c phải lớn hơn 0
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 06d Giờ kết thúc phải sau
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 06e Tham số dùng chung
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

/* 02. TRIGGER PHIEU_PHAT - 2.2.a */
-- 07   2.2.a INSERT hợp lệ
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet) VALUES('PPTEST','quá hạn',2000,GETDATE(),'PM006',1); SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST';
 IF NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PPTEST' AND trang_thai='chưa thu') THROW 51998,N'Thiếu phiếu phạt mới.',1;
 ROLLBACK;
 PRINT N'PASS 07: 2.2.a INSERT hợp lệ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 IF NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PPTEST' AND trang_thai='chưa thu') THROW 51998,N'Thiếu phiếu phạt mới.',1;
 ROLLBACK;
 THROW;
END CATCH;

-- 08   INSERT mới đã thu
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 09   Thu đúng
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 10   Sửa nhiều dòng gồm phiếu đã thu
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 11   Xóa đã thu
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 12   Xóa chưa thu
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 13   Hủy đúng
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_phieu_phat 'PP003','ND003',N'Điều chỉnh'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003';
 IF NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PP003' AND trang_thai='đã hủy') THROW 51998,N'Hủy phiếu không thành công.',1;
 ROLLBACK;
 PRINT N'PASS 13: Hủy đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 IF NOT EXISTS(SELECT 1 FROM dbo.PHIEU_PHAT WHERE ma_phieu_phat='PP003' AND trang_thai='đã hủy') THROW 51998,N'Hủy phiếu không thành công.',1;
 ROLLBACK;
 THROW;
END CATCH;

-- 14   Hủy lại
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 15   Thu lại
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

-- 15a   Trigger trực tiếp: không mở lại phiếu đã hủy
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 UPDATE dbo.PHIEU_PHAT SET trang_thai='chưa thu',ly_do_huy=NULL WHERE ma_phieu_phat='PP002';
 ROLLBACK;
 THROW 51999,N'FAIL: Trigger chưa chặn mở lại phiếu đã hủy.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 OR CHARINDEX(N'Không mở lại phiếu đã hủy',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 15a' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;

/* 03. PHẦN THÊM 4 - LẬP PHIẾU PHẠT */
-- 23   Phần thêm lập phạt thật
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 SELECT ma_phieu_muon,stt,han_tra,ngay_tra_thuc_te FROM dbo.CHI_TIET_PHIEU_MUON WHERE ma_phieu_muon='PM002' AND stt=1;
 UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te=DATEADD(day,3,han_tra),ma_nv_nhan_tra='ND003',tinh_trang_khi_tra='bình thường' WHERE ma_phieu_muon='PM002' AND stt=1;
 SELECT ma_phieu_muon,stt,han_tra,ngay_tra_thuc_te,DATEDIFF(day,han_tra,ngay_tra_thuc_te) AS so_ngay_tre FROM dbo.CHI_TIET_PHIEU_MUON WHERE ma_phieu_muon='PM002' AND stt=1;
 EXEC dbo.sp_lap_phieu_phat 'PPTEST','PM002',1,'quá hạn',NULL,'ND003'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST';IF NOT (EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST' AND so_tien=6000)) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 23: Phần thêm lập phạt thật';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;

-- 24   Chưa trả
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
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

/* 04. M11 - M12 */
-- M11 - Thêm, sửa, xóa (FR37)
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_tham_so='KY_DEMO_M11',@pham_vi_ap_dung='tất cả',@gia_tri='3',@ma_nv_thuc_hien='ND001',@don_vi='lần',@mo_ta='Demo M11';
 IF NOT EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so='KY_DEMO_M11' AND pham_vi_ap_dung='tất cả' AND gia_tri='3') THROW 51998,N'M11: Thêm sai.',1;
 EXEC dbo.sp_cap_nhat_tham_so @ma_tham_so='KY_DEMO_M11',@pham_vi_ap_dung='tất cả',@gia_tri='4',@ma_nv_thuc_hien='ND001';
 IF NOT EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so='KY_DEMO_M11' AND pham_vi_ap_dung='tất cả' AND gia_tri='4') THROW 51998,N'M11: Sửa sai.',1;
 EXEC dbo.sp_xoa_tham_so @ma_tham_so='KY_DEMO_M11',@pham_vi_ap_dung='tất cả',@ma_nv_thuc_hien='ND001';
 IF EXISTS(SELECT 1 FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so='KY_DEMO_M11' AND pham_vi_ap_dung='tất cả') THROW 51998,N'M11: Xóa sai.',1;
 ROLLBACK;
 SELECT 'PASS M11' AS ket_qua;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;

-- M12 - Đăng ký độc giả sinh viên và cấp thẻ (FR02)
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 DECLARE @ky_suffix varchar(12)=LEFT(REPLACE(CONVERT(varchar(36),NEWID()),'-',''),12);
 DECLARE @ky_login varchar(50)='ky.demo.'+@ky_suffix,@ky_email varchar(100)='ky.demo.'+@ky_suffix+'@example.org',@ky_mssv varchar(20)='KY'+@ky_suffix;
 EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien='ND003',@ho='Nguyễn',@ten_dem='Khang',@ten='Kỳ',@email=@ky_email,@ten_dang_nhap=@ky_login,@mat_khau='DemoKy2026!',@loai_doc_gia='sinh viên',@ma_dinh_danh=@ky_mssv,@ngay_sinh='2005-12-07',@don_vi='CNTT',@lop='L09';
 IF NOT EXISTS(SELECT 1 FROM dbo.NGUOI_DUNG n JOIN dbo.SINH_VIEN s ON s.ma_nguoi_dung=n.ma_nguoi_dung JOIN dbo.THE_THU_VIEN t ON t.ma_doc_gia=n.ma_nguoi_dung WHERE n.ten_dang_nhap=@ky_login AND s.mssv=@ky_mssv AND t.trang_thai='hoạt động' AND t.ngay_het_han=dbo.fn_ngay_het_han_the(NULL,t.ngay_cap)) THROW 51998,N'M12: Thiếu sinh viên hoặc thẻ.',1;
 SELECT n.ma_nguoi_dung,n.ten_dang_nhap,s.mssv,t.so_the,t.ngay_cap,t.ngay_het_han,t.trang_thai FROM dbo.NGUOI_DUNG n JOIN dbo.SINH_VIEN s ON s.ma_nguoi_dung=n.ma_nguoi_dung JOIN dbo.THE_THU_VIEN t ON t.ma_doc_gia=n.ma_nguoi_dung WHERE n.ten_dang_nhap=@ky_login;
 ROLLBACK;
 SELECT 'PASS M12' AS ket_qua;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;

-- M12 - ca lỗi email không hợp lệ (kiểm tra đầu vào)
IF DB_NAME() <> N'libms' THROW 51990,N'Chỉ chạy trên CSDL libms demo.',1;
IF @@TRANCOUNT<>0 THROW 51990,N'Hãy dùng cửa sổ New Query không có giao dịch đang mở.',1;
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien='ND003',@ho='Nguyễn',@ten='Kỳ',@email='email-sai',@ten_dang_nhap='ky.demo.invalid',@mat_khau='DemoKy2026!',@loai_doc_gia='sinh viên',@ma_dinh_danh='KYINVALID',@don_vi='CNTT',@lop='L09';
 ROLLBACK;
 THROW 51999,N'FAIL: Email sai được chấp nhận.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50002 OR CHARINDEX(N'Email không hợp lệ',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS M12-LOI' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;

-- DEMO TRÊN WEB (thực hiện riêng nếu giảng viên yêu cầu):
-- M11: đăng nhập quản trị nv001, vào Cấu hình quy định.
-- Thêm KY_REPORT_01 / Tất cả / 3 / lần / Thử nghiệm M11;
-- thêm lại cùng khóa để thấy lỗi; sửa 3 thành 4, Lưu; cuối cùng Xóa.
-- M12: đăng nhập cán bộ nv003, vào Đăng ký độc giả.
-- Điền sinh viên, họ Nguyễn, tên đệm Khang, tên Kỳ, khoa CNTT, lớp L09,
-- ngày sinh 07/12/2005, email và login riêng chưa có, mật khẩu demo >= 8 ký tự,
-- mã sinh viên riêng chưa có; nhấn Đăng ký và cấp thẻ.
-- Web ghi dữ liệu thật vào CSDL demo; các giao dịch SQL ở trên không thay web.
SELECT N'HOÀN TẤT DEMO KỲ - Đã rollback các ca thử' AS ket_qua;
