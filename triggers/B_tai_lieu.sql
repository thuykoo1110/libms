-- =====================================================================
-- LibMS | triggers/B_tai_lieu.sql
-- Mảng B: Tài liệu, bản sao, nhập kho
-- Người phụ trách: Châu Mạnh Phát
-- Nội dung: Trigger: chỉ kiểm tra và giữ bất biến, không chứa logic nhiều bước.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm (Hàng 1.1 - Mảng B):
--   [x] Thể loại cha không tạo chu trình (BR22)
--   [x] E-book không có bản sao, không nằm trong chi tiết phiếu nhập (BR26)
--   [x] Bản sao luận văn không được xếp vào khu 'mượn về' (BR32)
--   [x] Chuyển tình trạng bản sao đúng bước, không đổi khu vực khi đang mượn/giữ chỗ (BR36)
--
-- Việc cần làm (Hàng 2.2.b - Trigger 2):
--   [x] Dòng mượn mới -> cập nhật BAN_SAO ('đang mượn') và DAT_TRUOC ('đã nhận');
--       ghi nhận trả/mất -> cập nhật tình trạng BAN_SAO tương ứng (BR08, BR27)

USE libms;
GO

-- =====================================================================
-- 1. Trigger trên THE_LOAI (BR22):
--    Kiểm tra cây thể loại cha - con không tạo thành chu trình (vòng lặp).
-- =====================================================================
CREATE OR ALTER TRIGGER trg_the_loai_br22
ON THE_LOAI
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM inserted i
        WHERE i.ma_the_loai_cha IS NOT NULL
    ) RETURN;

    DECLARE @bi_lap BIT = 0;

    ;WITH CayTheLoai AS (
        SELECT
            i.ma_the_loai_cha AS ma_hien_tai,
            CAST(',' + i.ma_the_loai + ',' + i.ma_the_loai_cha + ',' AS VARCHAR(MAX)) AS duong_di,
            CASE WHEN i.ma_the_loai_cha = i.ma_the_loai
                THEN 1 ELSE 0
            END AS bi_lap
        FROM inserted i
        WHERE i.ma_the_loai_cha IS NOT NULL

        UNION ALL

        SELECT
            tl.ma_the_loai_cha,
            CAST(c.duong_di + tl.ma_the_loai_cha + ',' AS VARCHAR(MAX)),
            CASE WHEN CHARINDEX(',' + tl.ma_the_loai_cha + ',', c.duong_di) > 0
                THEN 1 ELSE 0
            END
        FROM CayTheLoai c
        JOIN THE_LOAI tl ON c.ma_hien_tai = tl.ma_the_loai
        WHERE c.bi_lap = 0 AND tl.ma_the_loai_cha IS NOT NULL
    )
    SELECT TOP 1 @bi_lap = 1
    FROM CayTheLoai
    WHERE bi_lap = 1;

    IF @bi_lap = 1
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50022, N'BR22: Cây thể loại không được tạo vòng lặp.', 1;
    END
END;
GO

-- =====================================================================
-- 2. Trigger trên CHI_TIET_PHIEU_NHAP (BR26):
--    Tài liệu điện tử (e-book) không có bản sao vật lý nên không được nhập kho.
-- =====================================================================
CREATE OR ALTER TRIGGER trg_ctpn_br26
ON CHI_TIET_PHIEU_NHAP
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM inserted i
        JOIN TAI_LIEU tl ON i.ma_tai_lieu = tl.ma_tai_lieu
        WHERE tl.loai_tai_lieu = 'e-book'
    ) RETURN;

    ROLLBACK TRANSACTION;
    THROW 50026, N'BR26: Tài liệu điện tử (e-book) không được nhập kho bản sao vật lý.', 1;
END;
GO

-- =====================================================================
-- 3. Trigger trên BAN_SAO (BR26, BR32, BR36):
--    - BR26: E-book không có bản sao vật lý.
--    - BR32: Bản sao luận văn không được xếp vào khu vực 'mượn về'.
--    - BR36: Chỉ chuyển tình trạng bản sao theo bước hợp lệ;
--            không đổi khu vực khi đang 'đang mượn' hoặc 'đang giữ chỗ'.
-- =====================================================================
CREATE OR ALTER TRIGGER trg_ban_sao_br26_br32_br36
ON BAN_SAO
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- BR26: E-book không có bản sao vật lý
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN TAI_LIEU tl ON i.ma_tai_lieu = tl.ma_tai_lieu
        WHERE tl.loai_tai_lieu = 'e-book'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50026, N'BR26: Tài liệu điện tử (e-book) không được tạo bản sao vật lý.', 1;
    END

    -- BR32: Bản sao luận văn không được xếp vào khu 'mượn về'
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN TAI_LIEU tl ON i.ma_tai_lieu = tl.ma_tai_lieu
        JOIN KHU_VUC kv ON i.ma_khu_vuc = kv.ma_khu_vuc
        WHERE tl.loai_tai_lieu = 'luận văn' AND kv.loai_khu_vuc = 'mượn về'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50032, N'BR32: Bản sao luận văn không được xếp vào khu vực mượn về.', 1;
    END

    -- Kiểm tra BR36 - chỉ áp dụng khi UPDATE bản sao đã có
    IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        -- 3a. Không đổi khu vực khi bản sao đang mượn hoặc đang giữ chỗ
        IF EXISTS (
            SELECT 1
            FROM inserted i
            JOIN deleted d
                ON i.ma_tai_lieu = d.ma_tai_lieu AND i.so_thu_tu_ban_sao = d.so_thu_tu_ban_sao
            WHERE d.tinh_trang IN ('đang mượn', 'đang giữ chỗ') AND i.ma_khu_vuc <> d.ma_khu_vuc
        )
        BEGIN
            ROLLBACK TRANSACTION;
            THROW 50036, N'BR36: Không được đổi khu vực khi bản sao đang mượn hoặc đang giữ chỗ.', 1;
        END

        -- 3b. Kiểm tra bước chuyển tình trạng bản sao hợp lệ
        IF EXISTS (
            SELECT 1
            FROM inserted i
            JOIN deleted d
                ON i.ma_tai_lieu = d.ma_tai_lieu AND i.so_thu_tu_ban_sao = d.so_thu_tu_ban_sao
            WHERE i.tinh_trang <> d.tinh_trang
              AND NOT (
                  (d.tinh_trang = 'sẵn sàng'     AND i.tinh_trang IN ('đang mượn', 'đang giữ chỗ', 'hư hỏng', 'mất', 'thanh lý'))
               OR (d.tinh_trang = 'đang giữ chỗ' AND i.tinh_trang IN ('đang mượn', 'sẵn sàng', 'hư hỏng', 'mất'))
               OR (d.tinh_trang = 'đang mượn'    AND i.tinh_trang IN ('sẵn sàng', 'đang giữ chỗ', 'hư hỏng', 'mất'))
               OR (d.tinh_trang = 'hư hỏng'      AND i.tinh_trang IN ('sẵn sàng', 'mất', 'thanh lý'))
               OR (d.tinh_trang = 'mất'          AND i.tinh_trang IN ('sẵn sàng', 'đang giữ chỗ', 'hư hỏng', 'thanh lý'))
              )
        )
        BEGIN
            ROLLBACK TRANSACTION;
            THROW 50036, N'BR36: Bước chuyển tình trạng bản sao không hợp lệ.', 1;
        END
    END
END;
GO

-- =====================================================================
-- 4. Trigger trên CHI_TIET_PHIEU_MUON (BR08, BR27):
--    - INSERT: Cập nhật BAN_SAO sang 'đang mượn' và DAT_TRUOC sang 'đã nhận' (BR08).
--    - UPDATE: Cập nhật tình trạng BAN_SAO theo kết quả trả/hư hỏng/mất (BR27).
-- =====================================================================
CREATE OR ALTER TRIGGER trg_chi_tiet_phieu_muon_br08_br27
ON CHI_TIET_PHIEU_MUON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Nhánh 1: Dòng mượn mới (INSERT) -> BR08
    IF NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        UPDATE bs
        SET bs.tinh_trang = 'đang mượn'
        FROM BAN_SAO bs
        JOIN inserted i
        ON bs.ma_tai_lieu = i.ma_tai_lieu
        AND bs.so_thu_tu_ban_sao = i.so_thu_tu_ban_sao
        WHERE i.ngay_tra_thuc_te IS NULL;

        UPDATE dt
        SET dt.trang_thai = 'đã nhận'
        FROM DAT_TRUOC dt
        JOIN PHIEU_MUON pm
            ON dt.ma_doc_gia = pm.ma_doc_gia
        JOIN inserted i
            ON i.ma_phieu_muon = pm.ma_phieu_muon
           AND dt.ma_tai_lieu = i.ma_tai_lieu
        WHERE i.ngay_tra_thuc_te IS NULL AND dt.trang_thai IN ('đang chờ', 'sẵn sàng nhận');
    END
    -- Nhánh 2: Cập nhật dòng mượn (UPDATE) -> BR27
    ELSE
    BEGIN
        UPDATE bs
        SET bs.tinh_trang = CASE i.tinh_trang_khi_tra
                                WHEN 'bình thường' THEN 'sẵn sàng'
                                WHEN 'hư hỏng'     THEN 'hư hỏng'
                                WHEN 'mất'         THEN 'mất'
                                ELSE bs.tinh_trang
                            END
        FROM BAN_SAO bs
        JOIN inserted i
            ON bs.ma_tai_lieu = i.ma_tai_lieu
           AND bs.so_thu_tu_ban_sao = i.so_thu_tu_ban_sao
        JOIN deleted d
            ON i.ma_phieu_muon = d.ma_phieu_muon
           AND i.stt = d.stt
        WHERE i.tinh_trang_khi_tra IS NOT NULL
          AND (d.tinh_trang_khi_tra IS NULL OR i.tinh_trang_khi_tra <> d.tinh_trang_khi_tra);
    END
END;
GO