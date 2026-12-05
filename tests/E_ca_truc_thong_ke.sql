-- =====================================================================
-- LibMS | tests/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Ca thử: mỗi thủ tục ít nhất 1 ca chạy đúng và 1 ca bị chặn đúng BR.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Ca thử cho từng thủ tục, hàm, trigger của mảng E

-- demo insert
-- Ca lỗi 1: Mã tham số để trống
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = '',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 2: Phạm vi áp dụng không hợp lệ
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'DEMO_LINH',
        @pham_vi_ap_dung = 'không hợp lệ',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- Ca lỗi 3: Giá trị tham số để trống
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'DEMO_LINH',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 4: Tỉ lệ phạt mất nhỏ hơn 100%
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'TY_LE_PHAT_MAT',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '50';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- Ca lỗi 5: Thêm tham số đã tồn tại
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'SO_CUON_TOI_DA',
        @pham_vi_ap_dung = 'sinh viên',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- THÀNH CÔNG
BEGIN TRANSACTION;

SELECT *
FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'DEMO_LINH_INSERT';
EXEC dbo.sp_them_tham_so
    @ma_tham_so = 'DEMO_LINH_INSERT',
    @pham_vi_ap_dung = 'tất cả',
    @gia_tri = '10',
    @don_vi = N'đơn vị',
    @mo_ta = N'Tham số dùng để demo INSERT';

ROLLBACK TRANSACTION;
GO

-- demo update
-- Ca lỗi 1: Giá trị tham số không đúng định dạng số
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'SO_CUON_TOI_DA',
        @pham_vi_ap_dung = 'sinh viên',
        @gia_tri = 'abc';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 2: Mã tham số không tồn tại
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'DEMO_KHONG_TON_TAI',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- Ca lỗi 3: Phạm vi áp dụng không hợp lệ
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'SO_CUON_TOI_DA',
        @pham_vi_ap_dung = 'không hợp lệ',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 4: Tỉ lệ phạt mất nhỏ hơn 100%
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'TY_LE_PHAT_MAT',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '50';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- thành công
BEGIN TRANSACTION;

-- Kiểm tra giá trị trước khi cập nhật
SELECT *
FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'SO_CUON_TOI_DA'
  AND pham_vi_ap_dung = 'sinh viên';

-- Cập nhật tham số
EXEC dbo.sp_cap_nhat_tham_so
    @ma_tham_so = 'SO_CUON_TOI_DA',
    @pham_vi_ap_dung = 'sinh viên',
    @gia_tri = '6';

-- Kiểm tra giá trị sau khi cập nhật
SELECT *
FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'SO_CUON_TOI_DA'
  AND pham_vi_ap_dung = 'sinh viên';

-- Hoàn tác dữ liệu demo
ROLLBACK TRANSACTION;
GO



-- demo 2.3
-- lỗi 
BEGIN TRY
    EXEC dbo.sp_het_han_giu_cho
        @ngay_xet = NULL;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- thành công
BEGIN TRANSACTION;

-- Kiểm tra các yêu cầu đang sẵn sàng nhận
SELECT *
FROM dbo.DAT_TRUOC
WHERE trang_thai = N'sẵn sàng nhận';

-- Tính ngày xét trước khi gọi stored procedure
DECLARE @ngay_xet_demo DATETIME = DATEADD(DAY, 4, GETDATE());

-- Thực hiện xét hết hạn
EXEC dbo.sp_het_han_giu_cho
    @ngay_xet = @ngay_xet_demo;

-- Kiểm tra các yêu cầu sau khi xử lý
SELECT *
FROM dbo.DAT_TRUOC
WHERE trang_thai IN (N'hết hạn', N'sẵn sàng nhận');

-- Hoàn tác toàn bộ thay đổi của demo
ROLLBACK TRANSACTION;
GO

