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
--   [x] sp_phan_cong        -- FR29 / M09 (BR20, BR21), phần thêm
--   [x] sp_tao_ca_truc      -- FR29 / M09 (BR01, BR21, BR33), phần thêm: giờ ca tự nạp từ tham số
--   [-] sp_tao_thong_bao    -- không làm: THONG_BAO đã chốt không có (S4)
--
-- Mẫu chung của nhóm (giống procedures/D): SET XACT_ABORT ON, chỉ tự mở transaction
-- khi chưa có transaction bên ngoài (@own), lỗi THROW có mã BR ở đầu thông báo.
-- Mã lỗi: 500xx với xx là số BR (BR14 -> 50014, BR20 -> 50020, BR28 -> 50028).
--
--   sp_phan_cong        FR29 / M09  (BR20, BR21) -- phần thêm
--   sp_tao_ca_truc      FR29 / M09  (BR01, BR21) -- phần thêm
--   sp_het_han_giu_cho  FR17 / M05  (BR14, BR12) -- Thủ tục 2, hàng 2.3.b
-- Phụ thuộc: dbo.sp_phan_bo_ban_sao (Kỳ, procedures/D).

USE libms;
GO

-- ---------------------------------------------------------------------
-- sp_phan_cong: phân công 1 nhân viên trực 1 khu vực trong 1 ca (FR29, M09)
-- Input : @nguoi_thuc_hien  mã người đang thao tác, phải là quản trị viên đang làm (BR21)
--         @ma_nv, @ma_ca, @ma_khu_vuc, @ghi_chu (có thể NULL)
-- Output: các khu vực nhân viên đó đang trực trong ca vừa phân công
-- Kiểm tra trong thủ tục: quyền BR21 (chỉ quản trị viên xếp ca trực); nhân viên, ca,
-- khu vực phải tồn tại; không trùng bộ ba.
-- Nghỉ việc và vượt số khu vực tối đa do trigger trg_phan_cong_br20 chặn (BR20).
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
-- sp_tao_ca_truc: tạo một ca trực mới, giờ bắt đầu và kết thúc tự nạp từ
--                 THAM_SO_HE_THONG (FR29, M09: "khung giờ lấy từ bảng tham số")
-- Input : @nguoi_thuc_hien  quản trị viên đang làm (BR21)
--         @ten_ca           sáng, chiều hoặc tối
--         @ngay_truc        ngày của ca
-- Output: dòng CA_TRUC vừa tạo (mã ca CAxxxx do hệ thống cấp, số tiếp theo lớn nhất hiện có)
-- Việc làm: kiểm tra quyền BR21; tên ca hợp lệ; ngày đó chưa có ca cùng tên (BR01);
--   giờ mặc định = tham số GIO_BAT_DAU, GIO_KET_THUC với phạm vi 'ca ' + ten_ca (ca sáng, ca chiều, ca tối).
--   Giờ được LƯU vào dòng ca, nên đổi tham số sau này không làm đổi ca cũ (BR33).
-- Phụ thuộc: dbo.fn_lay_tham_so (mảng A).
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_tao_ca_truc
    @nguoi_thuc_hien varchar(10),
    @ten_ca          varchar(20),
    @ngay_truc       date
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
            THROW 50021, N'BR21: Chỉ quản trị viên đang làm mới được tạo ca trực.', 1;

        IF @ten_ca IS NULL OR @ten_ca NOT IN ('sáng', 'chiều', 'tối')
            THROW 50001, N'Tên ca không hợp lệ (chỉ nhận sáng, chiều, tối).', 1;
        IF @ngay_truc IS NULL
            THROW 50001, N'Ngày trực không được để trống.', 1;

        -- BR01: mỗi ngày chỉ có một ca sáng, một ca chiều, một ca tối
        IF EXISTS (SELECT 1 FROM CA_TRUC WITH (UPDLOCK, HOLDLOCK)
                   WHERE ten_ca = @ten_ca AND ngay_truc = @ngay_truc)
            THROW 50001, N'BR01: Ngày này đã có ca trực cùng tên.', 1;

        -- Giờ mặc định lấy từ tham số hệ thống (hàm trả NULL nếu thiếu tham số)
        DECLARE @pham_vi varchar(20) = 'ca ' + @ten_ca;
        DECLARE @bat_dau time = TRY_CONVERT(time, dbo.fn_lay_tham_so('GIO_BAT_DAU',  @pham_vi));
        DECLARE @ket_thuc time = TRY_CONVERT(time, dbo.fn_lay_tham_so('GIO_KET_THUC', @pham_vi));
        IF @bat_dau IS NULL OR @ket_thuc IS NULL OR @ket_thuc <= @bat_dau
            THROW 50028, N'BR28: Thiếu hoặc sai tham số giờ bắt đầu, giờ kết thúc của ca.', 1;

        -- Mã ca tiếp theo: CA + 4 chữ số (CA0001 ...)
        DECLARE @so int = ISNULL((SELECT MAX(TRY_CAST(SUBSTRING(ma_ca, 3, 4) AS int))
                                  FROM CA_TRUC WITH (UPDLOCK, HOLDLOCK)
                                  WHERE ma_ca LIKE 'CA[0-9][0-9][0-9][0-9]'), 0) + 1;
        IF @so > 9999
            THROW 50001, N'Đã hết mã ca (CA0001 đến CA9999).', 1;
        DECLARE @ma_ca varchar(10) = 'CA' + RIGHT('0000' + CAST(@so AS varchar(4)), 4);

        INSERT INTO CA_TRUC (ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc)
        VALUES (@ma_ca, @ten_ca, @ngay_truc, @bat_dau, @ket_thuc);

        IF @own = 1 COMMIT;

        SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc
        FROM CA_TRUC WHERE ma_ca = @ma_ca;
    END TRY
    BEGIN CATCH
        IF @own = 1 AND XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH;
END
GO

-- ---------------------------------------------------------------------
-- sp_het_han_giu_cho: xét các yêu cầu đặt trước quá hạn nhận (FR17, M05)
-- Input : @ngay_xet  thời điểm xét. Ứng dụng gọi bằng GETDATE(), khi demo có thể
--         truyền ngày giả định (ví dụ 3 ngày sau) để thấy yêu cầu hết hạn.
-- Việc làm: với mỗi yêu cầu 'sẵn sàng nhận' có han_nhan < @ngay_xet:
--   1. chuyển yêu cầu sang 'hết hạn'                          (BR14)
--   2. phân bổ lại bản sao đang giữ chỗ: gọi sp_phan_bo_ban_sao, thủ tục đó chọn
--      người đứng đầu hàng đợi 'đang chờ' hoặc trả bản sao về 'sẵn sàng'  (BR12)
-- Output: mỗi yêu cầu vừa hết hạn một dòng, kèm người nhận bản sao mới (nếu có).
-- SQL Server Express không có Agent nên thủ tục này do ứng dụng gọi theo lịch
-- hoặc gọi tay khi demo.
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
                                nguoi_nhan_moi varchar(10), tinh_trang_ban_sao varchar(30));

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
