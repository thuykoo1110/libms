-- =====================================================================
-- LibMS | procedures/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Thủ tục: logic nghiệp vụ nhiều bước, chạy trong transaction.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [x] sp_het_han_giu_cho  -- Thủ tục 2, hàng 2.3.b (FR17 / M05, BR14, BR12)
--   [x] sp_phan_cong        -- FR29 / M09 (BR20, BR21)

USE libms;
GO

-- ---------------------------------------------------------------------
-- sp_phan_cong: phân công 1 nhân viên trực 1 khu vực trong 1 ca (FR29, M09)
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_phan_cong
    @nguoi_thuc_hien varchar(10),
    @ma_nv      varchar(10),
    @ma_ca      varchar(10),
    @ma_khu_vuc varchar(10),
    @ghi_chu    varchar(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @own bit = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END;
    BEGIN TRY
        IF @own = 1 BEGIN TRAN;

        -- BR21: chỉ quản trị viên đang làm mới được quản lý ca trực
        IF NOT EXISTS (SELECT 1 FROM NHAN_VIEN
                       WHERE ma_nguoi_dung = @nguoi_thuc_hien
                         AND chuc_vu = 'quản trị viên'
                         AND trang_thai_lam_viec = 'đang làm')
            THROW 50021, N'BR21: Chỉ quản trị viên đang làm mới được phân công ca trực.', 1;

        IF NOT EXISTS (SELECT 1 FROM NHAN_VIEN WHERE ma_nguoi_dung = @ma_nv)
            THROW 50020, N'BR20: Không tìm thấy nhân viên.', 1;
        IF NOT EXISTS (SELECT 1 FROM CA_TRUC WHERE ma_ca = @ma_ca)
            THROW 50020, N'BR20: Không tìm thấy ca trực.', 1;
        IF NOT EXISTS (SELECT 1 FROM KHU_VUC WHERE ma_khu_vuc = @ma_khu_vuc)
            THROW 50020, N'BR20: Không tìm thấy khu vực.', 1;
        IF EXISTS (SELECT 1 FROM PHAN_CONG
                   WHERE ma_nv = @ma_nv AND ma_ca = @ma_ca AND ma_khu_vuc = @ma_khu_vuc)
            THROW 50020, N'BR20: Nhân viên đã được phân công khu vực này trong ca này.', 1;

        -- Trigger trg_phan_cong_br20 tự kiểm tra tiếp: nghỉ việc, vượt số khu vực tối đa
        INSERT INTO PHAN_CONG (ma_nv, ma_ca, ma_khu_vuc, ghi_chu)
        VALUES (@ma_nv, @ma_ca, @ma_khu_vuc, @ghi_chu);

        IF @own = 1 COMMIT;

        SELECT pc.ma_nv, ct.ten_ca, ct.ngay_truc, pc.ma_khu_vuc, kv.ten_khu_vuc, pc.ghi_chu
        FROM PHAN_CONG pc
        JOIN CA_TRUC ct ON ct.ma_ca = pc.ma_ca
        JOIN KHU_VUC kv ON kv.ma_khu_vuc = pc.ma_khu_vuc
        WHERE pc.ma_nv = @ma_nv AND pc.ma_ca = @ma_ca
        ORDER BY pc.ma_khu_vuc;
    END TRY
    BEGIN CATCH
        IF @own = 1 AND XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END
GO

-- ---------------------------------------------------------------------
-- sp_het_han_giu_cho: xét các yêu cầu đặt trước quá hạn nhận (FR17, M05)
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_het_han_giu_cho
    @ngay_xet datetime
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @own bit = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END;
    BEGIN TRY
        IF @ngay_xet IS NULL
            THROW 50014, N'BR14: Ngày xét hết hạn giữ chỗ không được để trống.', 1;

        IF @own = 1 BEGIN TRAN;

        -- Danh sách yêu cầu quá hạn nhận tại thời điểm xét
        DECLARE @ds TABLE (ma_dat_truoc varchar(10) PRIMARY KEY, ma_tai_lieu varchar(10), so_thu_tu smallint);
        INSERT INTO @ds (ma_dat_truoc, ma_tai_lieu, so_thu_tu)
        SELECT ma_dat_truoc, ma_tai_lieu, so_thu_tu_giu_cho
        FROM DAT_TRUOC
        WHERE trang_thai = 'sẵn sàng nhận' AND han_nhan < @ngay_xet;

        -- Kết quả trả về
        DECLARE @ket_qua TABLE (ma_dat_truoc varchar(10), ma_tai_lieu varchar(10), so_thu_tu smallint,
                                nguoi_nhan_moi varchar(10), tinh_trang_ban_sao varchar(20));

        DECLARE @dt varchar(10), @tl varchar(10), @stt smallint;

        -- Vòng lặp: xử lý lần lượt từng yêu cầu (theo tài liệu, rồi mã đặt trước)
        WHILE EXISTS (SELECT 1 FROM @ds)
        BEGIN
            SELECT TOP (1) @dt = ma_dat_truoc, @tl = ma_tai_lieu, @stt = so_thu_tu
            FROM @ds
            ORDER BY ma_tai_lieu, ma_dat_truoc;

            -- Đọc lại có khóa: chỉ xử lý nếu yêu cầu vẫn 'sẵn sàng nhận' và vẫn quá hạn
            IF EXISTS (SELECT 1 FROM DAT_TRUOC WITH (UPDLOCK, HOLDLOCK)
                       WHERE ma_dat_truoc = @dt AND trang_thai = 'sẵn sàng nhận' AND han_nhan < @ngay_xet)
            BEGIN
                UPDATE DAT_TRUOC SET trang_thai = 'hết hạn' WHERE ma_dat_truoc = @dt;

                -- BR12: phân bổ lại bản sao vừa được nhả
                EXEC dbo.sp_phan_bo_ban_sao @tl, @stt, @ngay_xet;

                INSERT INTO @ket_qua (ma_dat_truoc, ma_tai_lieu, so_thu_tu, nguoi_nhan_moi, tinh_trang_ban_sao)
                VALUES (@dt, @tl, @stt,
                        (SELECT ma_doc_gia FROM DAT_TRUOC
                         WHERE ma_tai_lieu_giu_cho = @tl AND so_thu_tu_giu_cho = @stt
                           AND trang_thai = 'sẵn sàng nhận'),
                        (SELECT tinh_trang FROM BAN_SAO
                         WHERE ma_tai_lieu = @tl AND so_thu_tu_ban_sao = @stt));
            END;

            DELETE FROM @ds WHERE ma_dat_truoc = @dt;
        END;

        IF @own = 1 COMMIT;

        SELECT ma_dat_truoc AS yeu_cau_het_han, ma_tai_lieu, so_thu_tu AS so_thu_tu_ban_sao,
               nguoi_nhan_moi, tinh_trang_ban_sao
        FROM @ket_qua
        ORDER BY ma_tai_lieu, ma_dat_truoc;
    END TRY
    BEGIN CATCH
        IF @own = 1 AND XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END
GO
