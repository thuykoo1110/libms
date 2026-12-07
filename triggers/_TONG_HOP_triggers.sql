
SET NOEXEC ON;
GO

-- ######################################################################
-- ##### NGUỒN: triggers/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO
-- =====================================================================
--  nhân viên nghỉ việc thì khóa tài khoản
-- =====================================================================
CREATE OR ALTER TRIGGER dbo.trg_nhan_vien_br21
ON dbo.NHAN_VIEN
AFTER INSERT, UPDATE
AS
BEGIN
  SET NOCOUNT ON;

  IF NOT UPDATE(trang_thai_lam_viec) RETURN;

  UPDATE nd
  SET    nd.trang_thai_tai_khoan = 'khóa'
  FROM   dbo.NGUOI_DUNG AS nd
  JOIN   inserted       AS i ON i.ma_nguoi_dung = nd.ma_nguoi_dung
  LEFT JOIN deleted     AS d ON d.ma_nguoi_dung = i.ma_nguoi_dung   -- NULL khi INSERT
  WHERE  i.trang_thai_lam_viec = 'nghỉ việc'
    AND (d.ma_nguoi_dung IS NULL OR d.trang_thai_lam_viec <> 'nghỉ việc')
    AND  nd.trang_thai_tai_khoan <> 'khóa';                          -- khóa rồi thì bỏ qua
END
GO

-- =====================================================================
-- QUAN_LY không tạo chu trình
-- =====================================================================
CREATE OR ALTER TRIGGER dbo.trg_nhan_vien_br22
ON dbo.NHAN_VIEN
AFTER INSERT, UPDATE
AS
BEGIN
  SET NOCOUNT ON;

  IF NOT UPDATE(ma_nguoi_quan_ly) RETURN;

  DECLARE @co_chu_trinh INT = 0;

  ;WITH LenTren AS (
      -- goc = nhân viên vừa sửa, cha = người quản lý của họ
      SELECT i.ma_nguoi_dung     AS goc,
              i.ma_nguoi_quan_ly  AS cha,
              1                   AS cap
      FROM   inserted AS i
      WHERE  i.ma_nguoi_quan_ly IS NOT NULL

      UNION ALL

      -- Đi lên một cấp: cha mới = người quản lý của cha hiện tại
      SELECT l.goc,
              nv.ma_nguoi_quan_ly,
              l.cap + 1
      FROM   LenTren AS l
      JOIN   dbo.NHAN_VIEN AS nv ON nv.ma_nguoi_dung = l.cha
      WHERE  nv.ma_nguoi_quan_ly IS NOT NULL   -- tới đỉnh cây thì dừng
        AND  l.cha <> l.goc                    -- đã quay về chính mình thì dừng
        AND  l.cap < 50
  )
  SELECT @co_chu_trinh = 1
  FROM   LenTren
  WHERE  cha = goc;                            -- gặp lại nhân viên xuất phát

  IF @co_chu_trinh = 1
  BEGIN
      IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
      THROW 50022, N'BR22: Người quản lý không được là chính nhân viên đó hoặc cấp dưới của họ (chu trình QUAN_LY).', 1;
  END
END
GO
GO

-- ######################################################################
-- ##### NGUỒN: triggers/B_tai_lieu.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: triggers/C_muon_tra.sql
-- ######################################################################

USE libms;
GO

-- ---------------------------------------------------------------------
-- 1. Trigger trên PHIEU_MUON 
-- ---------------------------------------------------------------------
CREATE OR ALTER TRIGGER dbo.trg_c_phieu_muon_iu
ON PHIEU_MUON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    -- nhân viên lập phiếu không được là chính độc giả
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE ma_nv_xu_ly = ma_doc_gia
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50034, 'BR34: Nhan vien khong duoc lap phieu muon cho chinh minh.', 1;
    END;

    -- ngay_muon <= han_tra và ngay_muon <= ngay_tra_thuc_te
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
-- Trigger 2 (trên CHI_TIET_PHIEU_MUON, ảnh hưởng BAN_SAO và DAT_TRUOC)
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
GO

-- ######################################################################
-- ##### NGUỒN: triggers/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO
-- 2.2.a BR17/19/35: xét toàn bộ tập deleted và inserted.
CREATE OR ALTER TRIGGER dbo.trg_d_phieu_phat ON dbo.PHIEU_PHAT AFTER INSERT,UPDATE,DELETE AS
  BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted WHERE trang_thai='đã thu')
    BEGIN
      IF NOT EXISTS(SELECT 1 FROM inserted) THROW 50019,N'BR19: Không xóa phiếu đã thu.',1;
      THROW 50017,N'BR17: Không sửa phiếu đã thu.',1;
    END;
    IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.ma_phieu_phat=i.ma_phieu_phat
      WHERE d.ma_phieu_phat IS NULL AND i.trang_thai<>'chưa thu') THROW 50035,N'BR35: Phiếu mới phải chưa thu.',1;
    IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phieu_phat=i.ma_phieu_phat
      WHERE d.trang_thai='đã hủy' AND i.trang_thai<>'đã hủy') THROW 50035,N'BR35: Không mở lại phiếu đã hủy.',1;
    IF UPDATE(ma_phieu_phat) AND EXISTS(SELECT 1 FROM deleted) AND EXISTS(SELECT 1 FROM inserted)
      THROW 50001,N'BR01: Không đổi mã phiếu.',1;
  END
GO

CREATE OR ALTER TRIGGER dbo.trg_d_danh_gia ON dbo.DANH_GIA AFTER INSERT,UPDATE AS
  BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM inserted i WHERE NOT EXISTS(
      SELECT 1 FROM PHIEU_MUON m JOIN CHI_TIET_PHIEU_MUON c ON c.ma_phieu_muon=m.ma_phieu_muon
        JOIN TAI_LIEU tl ON tl.ma_tai_lieu=c.ma_tai_lieu
        WHERE m.ma_doc_gia=i.ma_doc_gia AND c.ma_tai_lieu=i.ma_tai_lieu AND tl.loai_tai_lieu<>'e-book'))
      THROW 50018,N'BR18: Chỉ được đánh giá tài liệu đã mượn.',1;
  END
GO
GO

-- ######################################################################
-- ##### NGUỒN: triggers/E_ca_truc_thong_ke.sql
-- ######################################################################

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
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
