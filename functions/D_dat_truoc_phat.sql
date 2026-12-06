USE libms;
GO
CREATE OR ALTER FUNCTION dbo.fn_tong_no_phat(@dg varchar(10)) RETURNS decimal(18,0) AS
BEGIN
 RETURN (SELECT COALESCE(SUM(p.so_tien),0) FROM PHIEU_PHAT p JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon
 WHERE m.ma_doc_gia=@dg AND p.trang_thai='chưa thu');
END
GO
CREATE OR ALTER FUNCTION dbo.fn_thu_tu_hang_doi(@dt varchar(10)) RETURNS int AS
BEGIN
 RETURN (SELECT NULLIF(COUNT(*),0) FROM DAT_TRUOC d JOIN DAT_TRUOC x ON x.ma_dat_truoc=@dt AND d.ma_tai_lieu=x.ma_tai_lieu
 WHERE d.trang_thai='đang chờ' AND x.trang_thai='đang chờ' AND (d.ngay_dat<x.ngay_dat OR (d.ngay_dat=x.ngay_dat AND d.ma_dat_truoc<=x.ma_dat_truoc)));
END
GO
CREATE OR ALTER FUNCTION dbo.fn_diem_danh_gia_tb(@tl varchar(10)) RETURNS decimal(3,2) AS
BEGIN
 RETURN (SELECT AVG(CAST(so_sao AS decimal(3,2))) FROM DANH_GIA WHERE ma_tai_lieu=@tl AND trang_thai_hien_thi='hiện');
END
GO

-- ---------------------------------------------------------------------
-- fn_phat_tam_tinh(@ma_doc_gia)
-- Tính tổng tiền phạt tạm tính cho các bản sao đang mượn quá hạn của độc giả
-- theo BR15 (mỗi cuốn không vượt quá giá bìa) và BR29 (tính toán, không lưu).
-- Có kiểm tra đầu vào (trả -1 nếu NULL/rỗng/không tồn tại trong DOC_GIA),
-- sử dụng IF và vòng lặp WHILE + CURSOR.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_phat_tam_tinh (
    @ma_doc_gia VARCHAR(10)
)
RETURNS DECIMAL(18, 0)
AS
BEGIN
    IF @ma_doc_gia IS NULL
       OR LTRIM(RTRIM(@ma_doc_gia)) = ''
       OR NOT EXISTS (SELECT 1 FROM DOC_GIA WHERE ma_nguoi_dung = @ma_doc_gia)
        RETURN -1;

    DECLARE @hom_nay   DATE           = CAST(GETDATE() AS DATE);
    DECLARE @muc_phat  DECIMAL(18, 0);
    DECLARE @tong_phat DECIMAL(18, 0) = 0;
    DECLARE @han_tra   DATE;
    DECLARE @gia_bia   DECIMAL(18, 0);
    DECLARE @so_ngay   INT;
    DECLARE @phat_cuon DECIMAL(18, 0);

    SELECT TOP 1 @muc_phat = TRY_CAST(gia_tri AS DECIMAL(18, 0))
    FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN'
      AND pham_vi_ap_dung = N'tất cả';

    IF @muc_phat IS NULL OR @muc_phat < 0
        SET @muc_phat = 2000;

    DECLARE cur_qua_han CURSOR LOCAL FAST_FORWARD FOR
        SELECT ct.han_tra, tl.gia_bia
        FROM CHI_TIET_PHIEU_MUON ct
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        JOIN TAI_LIEU   tl ON tl.ma_tai_lieu   = ct.ma_tai_lieu
        WHERE pm.ma_doc_gia = @ma_doc_gia
          AND ct.ngay_tra_thuc_te IS NULL;

    OPEN cur_qua_han;
    FETCH NEXT FROM cur_qua_han INTO @han_tra, @gia_bia;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @so_ngay = DATEDIFF(DAY, @han_tra, @hom_nay);
        IF @so_ngay > 0
        BEGIN
            SET @phat_cuon = @so_ngay * @muc_phat;
            IF @gia_bia IS NOT NULL AND @phat_cuon > @gia_bia
                SET @phat_cuon = @gia_bia;
            SET @tong_phat = @tong_phat + @phat_cuon;
        END;

        FETCH NEXT FROM cur_qua_han INTO @han_tra, @gia_bia;
    END;

    CLOSE cur_qua_han;
    DEALLOCATE cur_qua_han;

    RETURN @tong_phat;
END;
GO
