-- =====================================================================
-- LibMS | triggers/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: Trigger kiểm tra bất biến liên bảng và đồng bộ BAN_SAO, DAT_TRUOC (SQL Server).
-- =====================================================================

USE libms;
GO

-- ---------------------------------------------------------------------
-- 1. Trigger trên PHIEU_MUON (BR30, BR34)
--    - BR34: nhân viên xử lý không được là chính độc giả của phiếu.
--    - BR30: khi sửa ngay_muon, không được lớn hơn han_tra hoặc ngay_tra_thuc_te
--            của các dòng chi tiết thuộc phiếu đó.
-- ---------------------------------------------------------------------
CREATE OR ALTER TRIGGER dbo.trg_c_phieu_muon_iu
ON PHIEU_MUON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    -- BR34: nhân viên lập phiếu không được là chính độc giả
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE ma_nv_xu_ly = ma_doc_gia
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50034, 'BR34: Nhan vien khong duoc lap phieu muon cho chinh minh.', 1;
    END;

    -- BR30: ngay_muon <= han_tra và ngay_muon <= ngay_tra_thuc_te
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon = i.ma_phieu_muon
        WHERE ct.han_tra < i.ngay_muon
           OR (ct.ngay_tra_thuc_te IS NOT NULL AND ct.ngay_tra_thuc_te < i.ngay_muon)
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50030, 'BR30: Ngay muon khong duoc lon hon han tra hoac ngay tra thuc te.', 1;
    END;
END;
GO

-- ---------------------------------------------------------------------
-- 2. Trigger 2 (trên CHI_TIET_PHIEU_MUON, ảnh hưởng BAN_SAO và DAT_TRUOC)
--    BR liên quan: BR09, BR30, BR34.
--    Chức năng:
--      a) Kiểm tra BR30 (han_tra, ngay_tra_thuc_te >= ngay_muon).
--      b) Kiểm tra BR34 (ma_nv_nhan_tra <> ma_doc_gia).
--      c) Kiểm tra BR09:
--         - Mỗi bản sao có tối đa 1 dòng chưa trả.
--         - Độc giả không mượn cùng lúc >= 2 bản sao của cùng 1 tài liệu.
--      d) Đồng bộ BAN_SAO & DAT_TRUOC:
--         - Khi chèn dòng mượn mới (ngay_tra_thuc_te IS NULL):
--           kiểm tra bản sao đang 'sẵn sàng' hoặc 'đang giữ chỗ' cho đúng độc giả;
--           chuyển BAN_SAO.tinh_trang = 'đang mượn' và DAT_TRUOC ('sẵn sàng nhận') -> 'đã nhận'.
--         - Khi trả / báo mất / hư hỏng (chuyển từ NULL sang NOT NULL):
--           cập nhật BAN_SAO.tinh_trang thành 'sẵn sàng' / 'hư hỏng' / 'mất'.
--         - Khi tìm lại bản sao báo mất (tinh_trang_khi_tra từ 'mất' -> 'bình thường'):
--           cập nhật BAN_SAO.tinh_trang = 'sẵn sàng'.
-- ---------------------------------------------------------------------
USE libms;
GO

CREATE OR ALTER TRIGGER dbo.trg_c_ctpm_aiu
ON CHI_TIET_PHIEU_MUON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    -- a) BR30: han_tra và ngay_tra_thuc_te không nhỏ hơn ngay_muon
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = i.ma_phieu_muon
        WHERE i.han_tra < pm.ngay_muon
           OR (i.ngay_tra_thuc_te IS NOT NULL AND i.ngay_tra_thuc_te < pm.ngay_muon)
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50030, 'BR30: Han tra va ngay tra thuc te khong duoc nho hon ngay muon.', 1;
    END;

    -- b) BR34: nhân viên nhận trả không được là chính độc giả của phiếu mượn
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = i.ma_phieu_muon
        WHERE i.ma_nv_nhan_tra IS NOT NULL
          AND i.ma_nv_nhan_tra = pm.ma_doc_gia
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50034, 'BR34: Nhan vien khong duoc ghi nhan tra cho chinh minh.', 1;
    END;

    -- c1) BR09: một bản sao tối đa một dòng chưa trả
    IF EXISTS (
        SELECT 1
        FROM CHI_TIET_PHIEU_MUON ct
        WHERE ct.ngay_tra_thuc_te IS NULL
          AND EXISTS (
              SELECT 1
              FROM inserted i
              WHERE i.ngay_tra_thuc_te IS NULL
                AND i.ma_tai_lieu = ct.ma_tai_lieu
                AND i.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
          )
        GROUP BY ct.ma_tai_lieu, ct.so_thu_tu_ban_sao
        HAVING COUNT(*) > 1
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50009, 'BR09: Ban sao dang duoc muon va chua duoc tra.', 1;
    END;

    -- c2) BR09: độc giả không mượn cùng lúc 2 bản sao của cùng tài liệu
    IF EXISTS (
        SELECT 1
        FROM CHI_TIET_PHIEU_MUON ct
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE ct.ngay_tra_thuc_te IS NULL
          AND EXISTS (
              SELECT 1
              FROM inserted i
              JOIN PHIEU_MUON pm_i ON pm_i.ma_phieu_muon = i.ma_phieu_muon
              WHERE i.ngay_tra_thuc_te IS NULL
                AND pm_i.ma_doc_gia = pm.ma_doc_gia
                AND i.ma_tai_lieu = ct.ma_tai_lieu
          )
        GROUP BY pm.ma_doc_gia, ct.ma_tai_lieu
        HAVING COUNT(*) > 1
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50009, 'BR09: Doc gia khong duoc muon cung luc nhieu ban sao cua cung tai lieu.', 1;
    END;

    -- d) Khi chèn dòng mượn mới (chưa trả): chỉ kiểm tra điều kiện BR08, BR09, BR24
    --    (Phần cập nhật BAN_SAO và DAT_TRUOC do trg_chi_tiet_phieu_muon_br08_br27 đảm nhận)
    IF NOT EXISTS (SELECT 1 FROM deleted)
       AND EXISTS (SELECT 1 FROM inserted WHERE ngay_tra_thuc_te IS NULL)
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM inserted i
            JOIN BAN_SAO bs ON bs.ma_tai_lieu = i.ma_tai_lieu
                           AND bs.so_thu_tu_ban_sao = i.so_thu_tu_ban_sao
            JOIN KHU_VUC kv ON kv.ma_khu_vuc = bs.ma_khu_vuc
            JOIN TAI_LIEU tl ON tl.ma_tai_lieu = i.ma_tai_lieu
            WHERE i.ngay_tra_thuc_te IS NULL
              AND (kv.loai_khu_vuc <> 'mượn về'
                   OR tl.trang_thai_phuc_vu <> 'đang phục vụ'
                   OR tl.loai_tai_lieu = 'e-book')
        )
        BEGIN
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            THROW 50008, 'BR08: Ban sao khong thuoc khu vuc muon ve hoac tai lieu ngung phuc vu.', 1;
        END;

        IF EXISTS (
            SELECT 1
            FROM inserted i
            JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = i.ma_phieu_muon
            JOIN BAN_SAO bs ON bs.ma_tai_lieu = i.ma_tai_lieu
                           AND bs.so_thu_tu_ban_sao = i.so_thu_tu_ban_sao
            WHERE i.ngay_tra_thuc_te IS NULL
              AND bs.tinh_trang <> 'sẵn sàng'
              AND NOT (
                  bs.tinh_trang = 'đang giữ chỗ'
                  AND EXISTS (
                      SELECT 1
                      FROM DAT_TRUOC dt
                      WHERE dt.ma_doc_gia = pm.ma_doc_gia
                        AND dt.ma_tai_lieu_giu_cho = i.ma_tai_lieu
                        AND dt.so_thu_tu_giu_cho = i.so_thu_tu_ban_sao
                        AND dt.trang_thai = 'sẵn sàng nhận'
                  )
              )
        )
        BEGIN
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            THROW 50009, 'BR09: Ban sao khong san sang hoac dang giu cho doc gia khac.', 1;
        END;
    END;
END;
GO

-- Đảm bảo trigger kiểm tra điều kiện luôn chạy trước trigger đồng bộ trạng thái
EXEC sp_settriggerorder
    @triggername = 'dbo.trg_c_ctpm_aiu',
    @order       = 'First',
    @stmttype    = 'INSERT';
GO

-- ---------------------------------------------------------------------
-- 3. Trigger chặn xóa lịch sử mượn (BR19)
-- ---------------------------------------------------------------------
CREATE OR ALTER TRIGGER dbo.trg_c_ctpm_d
ON CHI_TIET_PHIEU_MUON
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM deleted) RETURN;

    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW 50019, 'BR19: Khong duoc xoa chi tiet phieu muon da ghi nhan.', 1;
END;
GO
