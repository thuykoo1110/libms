-- =====================================================================
-- LibMS | triggers/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Trigger: chỉ kiểm tra và giữ bất biến, không chứa logic nhiều bước.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Tối đa 2 khu vực mỗi (nhân viên, ca), không phân công nhân viên nghỉ việc (BR20)

USE libms;
GO

-- BR20: (1) không phân công nhân viên đã nghỉ việc,
--       (2) một nhân viên chỉ trực tối đa N khu vực trong một ca (N lấy từ tham số hệ thống).
CREATE OR ALTER TRIGGER dbo.trg_phan_cong_br20
ON dbo.PHAN_CONG
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;   -- THROW làm hủy cả giao dịch, kể cả khi INSERT/UPDATE chạy trần ngoài thủ tục


    DECLARE @moi TABLE (ma_nv varchar(10), ma_ca varchar(10));
    INSERT INTO @moi (ma_nv, ma_ca)
    SELECT DISTINCT i.ma_nv, i.ma_ca
    FROM inserted i
    LEFT JOIN deleted d
           ON d.ma_nv = i.ma_nv AND d.ma_ca = i.ma_ca AND d.ma_khu_vuc = i.ma_khu_vuc
    WHERE d.ma_nv IS NULL;

    -- (1) Nhân viên đã nghỉ việc
    IF EXISTS (SELECT 1
               FROM @moi m
               JOIN NHAN_VIEN nv ON nv.ma_nguoi_dung = m.ma_nv
               WHERE nv.trang_thai_lam_viec = 'nghỉ việc')
        THROW 50020, N'BR20: Không thể phân công nhân viên đã nghỉ việc.', 1;

    -- (2) Số khu vực tối đa mỗi nhân viên trong một ca
    IF EXISTS (SELECT 1 FROM @moi)
    BEGIN
        DECLARE @toi_da int = TRY_CONVERT(int, dbo.fn_lay_tham_so('SO_KHU_VUC_TOI_DA_MOI_CA', 'tất cả'));
        IF @toi_da IS NULL OR @toi_da < 1
            THROW 50028, N'BR28: Thiếu hoặc sai tham số SO_KHU_VUC_TOI_DA_MOI_CA.', 1;

        -- Bảng PHAN_CONG lúc này đã chứa cả dòng mới, nên đếm lại là biết có vượt không
        IF EXISTS (SELECT 1
                   FROM PHAN_CONG pc
                   JOIN @moi m ON m.ma_nv = pc.ma_nv AND m.ma_ca = pc.ma_ca
                   GROUP BY pc.ma_nv, pc.ma_ca
                   HAVING COUNT(*) > @toi_da)
            THROW 50020, N'BR20: Nhân viên đã trực tối đa số khu vực cho phép trong một ca.', 1;
    END;
END
GO
