-- =====================================================================
-- LibMS | functions/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: Hàm tính thuộc tính dẫn xuất và hàm tra cứu dùng lại (SQL Server).
--
-- Lưu ý T-SQL:
--   - Hàm không được dùng THROW/RAISERROR hay sửa bảng; trả NULL khi không hợp lệ
--     để thủ tục gọi kiểm tra và THROW mã BR tương ứng.
--   - Khi gọi hàm vô hướng trong SQL Server cần kèm schema dbo.fn_...
-- =====================================================================

USE libms;
GO

-- ---------------------------------------------------------------------
-- 1. fn_so_ngay_qua_han(@ma_phieu_muon, @stt)
--    Thuộc tính dẫn xuất /so_ngay_qua_han (BR25, BR27).
--    Nếu đã trả: tính DATEDIFF(DAY, han_tra, ngay_tra_thuc_te).
--    Nếu chưa trả: tính DATEDIFF(DAY, han_tra, CAST(GETDATE() AS DATE)).
--    Trả 0 nếu chưa quá hạn; trả NULL nếu không tìm thấy dòng mượn.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_so_ngay_qua_han (
    @ma_phieu_muon  VARCHAR(10),
    @stt            SMALLINT
)
RETURNS INT
AS
BEGIN
    DECLARE @han_tra DATE;
    DECLARE @ngay_moc DATE;
    DECLARE @so_ngay INT;

    SELECT
        @han_tra  = han_tra,
        @ngay_moc = ISNULL(ngay_tra_thuc_te, CAST(GETDATE() AS DATE))
    FROM CHI_TIET_PHIEU_MUON
    WHERE ma_phieu_muon = @ma_phieu_muon
      AND stt = @stt;

    IF @han_tra IS NULL
        RETURN NULL;

    SET @so_ngay = DATEDIFF(DAY, @han_tra, @ngay_moc);
    RETURN CASE WHEN @so_ngay > 0 THEN @so_ngay ELSE 0 END;
END;
GO

-- ---------------------------------------------------------------------
-- 2. fn_so_sach_dang_muon(@ma_doc_gia)
--    Thuộc tính dẫn xuất /so_sach_dang_muon, dùng kiểm tra hạn mức BR06.
--    Trả về số dòng CHI_TIET_PHIEU_MUON chưa trả của độc giả;
--    trả NULL nếu @ma_doc_gia không tồn tại trong DOC_GIA.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_so_sach_dang_muon (
    @ma_doc_gia VARCHAR(10)
)
RETURNS INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DOC_GIA WHERE ma_nguoi_dung = @ma_doc_gia)
        RETURN NULL;

    RETURN (
        SELECT COUNT(*)
        FROM CHI_TIET_PHIEU_MUON ct
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE pm.ma_doc_gia = @ma_doc_gia
          AND ct.ngay_tra_thuc_te IS NULL
    );
END;
GO

-- ---------------------------------------------------------------------
-- 3. fn_c_loai_doc_gia(@ma_doc_gia)
--    Hàm hỗ trợ nội bộ mảng C: xác định đúng 1 lớp con của độc giả (BR04)
--    để tra cứu tham số hạn mức/số ngày mượn/số lần gia hạn.
--    Trả NULL nếu không thuộc DOC_GIA hoặc vi phạm BR04 (0 hoặc >1 lớp con).
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_c_loai_doc_gia (
    @ma_doc_gia VARCHAR(10)
)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @dem INT = 0;
    DECLARE @loai VARCHAR(20) = NULL;

    IF NOT EXISTS (SELECT 1 FROM DOC_GIA WHERE ma_nguoi_dung = @ma_doc_gia)
        RETURN NULL;

    IF EXISTS (SELECT 1 FROM SINH_VIEN WHERE ma_nguoi_dung = @ma_doc_gia)
    BEGIN
        SET @dem += 1;
        SET @loai = 'sinh viên';
    END;

    IF EXISTS (SELECT 1 FROM GIANG_VIEN WHERE ma_nguoi_dung = @ma_doc_gia)
    BEGIN
        SET @dem += 1;
        SET @loai = 'giảng viên';
    END;

    IF EXISTS (SELECT 1 FROM NHAN_VIEN_KHAC WHERE ma_nguoi_dung = @ma_doc_gia)
    BEGIN
        SET @dem += 1;
        SET @loai = 'nhân viên khác';
    END;

    IF @dem <> 1
        RETURN NULL;

    RETURN @loai;
END;
GO

-- ---------------------------------------------------------------------
-- 4. fn_c_tham_so_so(@ma_tham_so, @pham_vi)
--    Hàm hỗ trợ nội bộ mảng C: đọc tham số dạng số từ THAM_SO_HE_THONG (BR33),
--    ưu tiên @pham_vi rồi lùi về 'tất cả'. Trả NULL nếu thiếu hoặc không hợp lệ.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_c_tham_so_so (
    @ma_tham_so VARCHAR(30),
    @pham_vi    VARCHAR(20)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @gia_tri_str VARCHAR(20) = NULL;

    SELECT TOP 1 @gia_tri_str = gia_tri
    FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = @ma_tham_so
      AND pham_vi_ap_dung = @pham_vi;

    IF @gia_tri_str IS NULL
    BEGIN
        SELECT TOP 1 @gia_tri_str = gia_tri
        FROM THAM_SO_HE_THONG
        WHERE ma_tham_so = @ma_tham_so
          AND pham_vi_ap_dung = 'tất cả';
    END;

    IF @gia_tri_str IS NULL
        RETURN NULL;

    RETURN TRY_CAST(@gia_tri_str AS DECIMAL(12,2));
END;
GO
