-- =====================================================================
-- LibMS | procedures/B_tai_lieu.sql
-- Mảng B: Tài liệu, bản sao, nhập kho
-- Người phụ trách: Châu Mạnh Phát
-- Nội dung: Thủ tục: logic nghiệp vụ nhiều bước, chạy trong transaction.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [x] sp_lap_phieu_nhap   -- FR28: lập phiếu + sinh bản sao, nhận khu vực và kệ làm tham số (BR23, BR24, BR26, BR31)
--   [x] sp_them_ban_sao     -- FR24: thêm tay, gọi sp_phan_bo_ban_sao của D (BR12)


USE libms;
GO







-- -- =====================================================================
-- -- Thủ tục 2.1.b (Hàng 2.1.b - FR37 / Màn hình M11):
-- --   - Chức năng: Cập nhật giá trị tham số quy định trong THAM_SO_HE_THONG
-- --                (kiểm tra quyền BR21, định dạng giá trị và tỷ lệ phạt mất BR28).
-- --   - Đầu vào  : @ma_nguoi_thuc_hien VARCHAR(20) - mã người dùng đang thao tác
-- --                @ma_tham_so        VARCHAR(50) - mã tham số cần sửa
-- --                @pham_vi_ap_dung   NVARCHAR(30) - phạm vi áp dụng
-- --                @gia_tri_moi       NVARCHAR(50) - giá trị mới
-- --                @mo_ta_moi         NVARCHAR(255) = NULL - mô tả mới (tùy chọn)
-- --   - Đầu ra   : Cập nhật bản ghi tương ứng hoặc ném lỗi THROW kèm mã BR.
-- -- =====================================================================
-- CREATE OR ALTER PROCEDURE dbo.sp_cap_nhat_tham_so
--     @ma_nguoi_thuc_hien VARCHAR(20),
--     @ma_tham_so        VARCHAR(50),
--     @pham_vi_ap_dung   NVARCHAR(30),
--     @gia_tri_moi       NVARCHAR(50),
--     @mo_ta_moi         NVARCHAR(255) = NULL
-- AS
-- BEGIN
--     SET NOCOUNT ON;

--     -- (BR21): Kiểm tra @ma_nguoi_thuc_hien có phải Quản trị viên đang làm việc không
--     IF NOT EXISTS (
--         SELECT 1
--         FROM NHAN_VIEN nv
--         JOIN NGUOI_DUNG nd ON nv.ma_nguoi_dung = nd.ma_nguoi_dung
--         WHERE nv.ma_nguoi_dung = @ma_nguoi_thuc_hien
--           AND nv.chuc_vu = N'quản trị viên'
--           AND nv.trang_thai_lam_viec = N'đang làm'
--           AND nd.trang_thai_tai_khoan = N'hoạt động'
--     )
--     BEGIN
--         THROW 50021, N'BR21: Chỉ quản trị viên đang hoạt động mới được cập nhật tham số hệ thống.', 1;
--     END

--     -- Kiểm tra tham số (ma_tham_so, pham_vi_ap_dung) có tồn tại và @gia_tri_moi khác rỗng không
--     IF @gia_tri_moi IS NULL OR LTRIM(RTRIM(@gia_tri_moi)) = N''
--     BEGIN
--         THROW 50001, N'Giá trị tham số mới không được để trống.', 1;
--     END
    
--     IF NOT EXISTS (
--         SELECT 1
--         FROM THAM_SO_HE_THONG
--         WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung
--     )
--     BEGIN
--         THROW 50002, N'Tham số hệ thống không tồn tại.', 1;
--     END

--     -- Kiểm tra định dạng và miền giá trị của @gia_tri_moi
--     IF @pham_vi_ap_dung IN (N'ca sáng', N'ca chiều', N'ca tối')
--     BEGIN
--         IF TRY_CAST(@gia_tri_moi AS TIME) IS NULL
--         BEGIN
--             THROW 50003, N'Giá trị tham số phải là định dạng giờ hợp lệ (HH:MM:SS).', 1;
--         END
--     END
--     ELSE
--     BEGIN
--         DECLARE @gia_tri_so DECIMAL(18, 2) = TRY_CAST(@gia_tri_moi AS DECIMAL(18, 2));

--         IF @gia_tri_so IS NULL OR @gia_tri_so <= 0
--         BEGIN
--             THROW 50003, N'Giá trị tham số phải là số lớn hơn 0.', 1;
--         END

--         -- (BR28): Tỷ lệ phạt mất sách phải >= 100 (%)
--         IF (@ma_tham_so LIKE '%phat_mat%' OR @ma_tham_so LIKE '%ty_le_phat_mat%')
--            AND @gia_tri_so < 100
--         BEGIN
--             THROW 50028, N'BR28: Tỷ lệ phạt mất sách không được nhỏ hơn 100% giá bìa.', 1;
--         END
--     END

--     -- (BR29): Thực hiện cập nhật vào THAM_SO_HE_THONG
--     UPDATE THAM_SO_HE_THONG
--     SET gia_tri = LTRIM(RTRIM(@gia_tri_moi)),
--         mo_ta = ISNULL(@mo_ta_moi, mo_ta)
--     WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung;
-- END;
-- GO









-- =====================================================================
-- Thủ tục 3 (Phần thêm / App - FR28 / Màn hình M07):
--   - Chức năng: Lập phiếu nhập tài liệu vật lý (hỗ trợ nhập nhiều dòng
--                đầu sách trên cùng một phiếu từ một nhà cung cấp) và
--                dùng vòng lặp WHILE tự động sinh đủ bản sao (BR23, BR26).
--   - Đầu vào  : @ma_phieu_nhap   VARCHAR(20)   - mã phiếu nhập
--                @ngay_nhap       DATE          - ngày nhập kho
--                @hinh_thuc_nhap  NVARCHAR(20)  - 'mua' hoặc 'biếu tặng'
--                @ma_ncc          VARCHAR(20)   - mã NCC (NULL nếu biếu tặng)
--                @ma_nv_lap       VARCHAR(20)   - mã cán bộ thư viện lập phiếu
--                @ghi_chu         NVARCHAR(255) = NULL
--                @ma_tai_lieu     VARCHAR(20)   - mã tài liệu nhập
--                @so_luong        INT           - số lượng bản sao nhập (> 0)
--                @don_gia         DECIMAL(12,0) - đơn giá nhập (>= 0)
--                @ma_khu_vuc      VARCHAR(20)   - khu vực lưu trữ bản sao
--                @vi_tri_ke       NVARCHAR(50)  - vị trí kệ
--   - Đầu ra   : Tạo mới hoặc thêm dòng vào PHIEU_NHAP, CHI_TIET_PHIEU_NHAP
--                và sinh đủ @so_luong dòng trong BAN_SAO (ROLLBACK nếu lỗi).
-- =====================================================================
CREATE OR ALTER PROCEDURE dbo.sp_lap_phieu_nhap
    @ma_phieu_nhap   VARCHAR(20),
    @ngay_nhap       DATE,
    @hinh_thuc_nhap  NVARCHAR(20),
    @ma_ncc          VARCHAR(20),
    @ma_nv_lap       VARCHAR(20),
    @ghi_chu         NVARCHAR(255) = NULL,
    @ma_tai_lieu     VARCHAR(20),
    @so_luong        INT,
    @don_gia         DECIMAL(12, 0),
    @ma_khu_vuc      VARCHAR(20),
    @vi_tri_ke       NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    -- (BR21): Chỉ cán bộ thư viện đang làm việc mới được lập phiếu nhập
    IF NOT EXISTS (
        SELECT 1
        FROM NHAN_VIEN nv
        JOIN NGUOI_DUNG nd ON nv.ma_nguoi_dung = nd.ma_nguoi_dung
        WHERE nv.ma_nguoi_dung = @ma_nv_lap
          AND nv.chuc_vu = N'cán bộ thư viện'
          AND nv.trang_thai_lam_viec = N'đang làm'
          AND nd.trang_thai_tai_khoan = N'hoạt động'
    )
    BEGIN
        THROW 50021, N'BR21: Chỉ cán bộ thư viện đang hoạt động mới được lập phiếu nhập.', 1;
    END

    -- (BR02, BR26): Kiểm tra đầy đủ NULL và miền giá trị đầu vào
    IF @ma_phieu_nhap IS NULL OR LTRIM(RTRIM(@ma_phieu_nhap)) = '' OR @ngay_nhap IS NULL
        THROW 50001, N'Mã phiếu nhập và ngày nhập không được để trống.', 1;

    IF @hinh_thuc_nhap IS NULL OR @hinh_thuc_nhap NOT IN ('mua', 'biếu tặng')
        THROW 50003, N'Hình thức nhập chỉ được phép là mua hoặc biếu tặng.', 1;

    IF @hinh_thuc_nhap = 'mua' AND @ma_ncc IS NULL
        THROW 50003, N'Phiếu nhập hình thức mua bắt buộc phải chọn nhà cung cấp.', 1;

    IF @hinh_thuc_nhap = 'biếu tặng' AND @ma_ncc IS NOT NULL
        THROW 50003, N'Phiếu nhập biếu tặng không được gắn mã nhà cung cấp.', 1;

    IF @so_luong IS NULL OR @so_luong <= 0 OR @don_gia IS NULL OR @don_gia < 0
        THROW 50002, N'BR02: Số lượng nhập phải > 0 và đơn giá phải >= 0.', 1;

    IF @ma_ncc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM NHA_CUNG_CAP WHERE ma_ncc = @ma_ncc)
        THROW 50004, N'Mã nhà cung cấp không tồn tại trong hệ thống.', 1;

    IF NOT EXISTS (SELECT 1 FROM KHU_VUC WHERE ma_khu_vuc = @ma_khu_vuc)
        THROW 50004, N'Mã khu vực lưu trữ không tồn tại trong hệ thống.', 1;

    DECLARE @loai_tai_lieu NVARCHAR(20);
    SELECT @loai_tai_lieu = loai_tai_lieu
    FROM TAI_LIEU
    WHERE ma_tai_lieu = @ma_tai_lieu;

    IF @loai_tai_lieu IS NULL
        THROW 50004, N'Mã tài liệu không tồn tại trong hệ thống.', 1;

    IF @loai_tai_lieu = 'e-book'
        THROW 50026, N'BR26: Tài liệu điện tử (e-book) không được nhập qua phiếu nhập.', 1;

    -- (BR23): Sinh đủ số lượng bản sao theo số lượng nhập
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra vỏ phiếu nhập: nếu đã có thì phải khớp NCC, ngày nhập và hình thức
        IF EXISTS (SELECT 1 FROM PHIEU_NHAP WITH (UPDLOCK, HOLDLOCK) WHERE ma_phieu_nhap = @ma_phieu_nhap)
        BEGIN
            IF EXISTS (
                SELECT 1
                FROM PHIEU_NHAP
                WHERE ma_phieu_nhap = @ma_phieu_nhap
                    AND (ngay_nhap <> @ngay_nhap
                        OR hinh_thuc_nhap <> @hinh_thuc_nhap
                        OR ISNULL(ma_ncc, '') <> ISNULL(@ma_ncc, ''))
            )
            BEGIN
                THROW 50005, N'Mã phiếu nhập đã tồn tại với nhà cung cấp, ngày nhập hoặc hình thức khác. Vui lòng tạo mã phiếu mới.', 1;
            END
        END
        ELSE
        BEGIN
            INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ghi_chu, ma_ncc, ma_nv_lap)
            VALUES (@ma_phieu_nhap, @ngay_nhap, @hinh_thuc_nhap, @ghi_chu, @ma_ncc, @ma_nv_lap);
        END

        -- Tự tăng STT chi tiết theo từng phiếu (khóa đọc chống trùng khi nhập đồng thời)
        DECLARE @stt_moi INT;
        SELECT @stt_moi = ISNULL(MAX(stt), 0) + 1
        FROM CHI_TIET_PHIEU_NHAP WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_phieu_nhap = @ma_phieu_nhap;

        INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu)
        VALUES (@ma_phieu_nhap, @stt_moi, @so_luong, @don_gia, @ma_tai_lieu);

        -- Lấy STT bản sao lớn nhất hiện có và dùng WHILE sinh đủ @so_luong bản sao (BR23)
        DECLARE @stt_max INT;
        SELECT @stt_max = ISNULL(MAX(so_thu_tu_ban_sao), 0)
        FROM BAN_SAO WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_tai_lieu = @ma_tai_lieu;

        DECLARE @dem INT = 1;
        WHILE @dem <= @so_luong
        BEGIN
            INSERT INTO BAN_SAO (
                ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap,
                gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon
            )
            VALUES (
                @ma_tai_lieu, @stt_max + @dem, 'sẵn sàng', @ngay_nhap,
                @don_gia, @vi_tri_ke, @ma_khu_vuc, @ma_phieu_nhap, @stt_moi
            );

            SET @dem = @dem + 1;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO



-- =====================================================================
-- Thủ tục 4 (App - FR23 / Màn hình M06):
--   - Chức năng: Thêm đầu tài liệu mới kèm danh sách tác giả (VIET - đủ
--                vai_tro, thu_tu_tac_gia), thể loại (THUOC) và từ khóa.
--   - Đầu vào  : @ma_nv_thuc_hien    VARCHAR(20)   - mã cán bộ thư viện
--                @ma_tai_lieu       VARCHAR(20)   - mã tài liệu mới
--                @isbn              VARCHAR(20)   - mã ISBN (NULL được nếu luận văn)
--                @tieu_de           NVARCHAR(255) - tiêu đề tài liệu
--                @nam_xuat_ban      SMALLINT      - năm xuất bản (<= năm hiện tại)
--                @lan_tai_ban       TINYINT       - lần tái bản (>= 1)
--                @so_trang          INT           - số trang (> 0, có thể NULL)
--                @ngon_ngu          NVARCHAR(30)  - ngôn ngữ
--                @loai_tai_lieu     NVARCHAR(20)  - 'sách in', 'giáo trình', 'luận văn', 'e-book'
--                @gia_bia           DECIMAL(12,0) - giá bìa (>= 0; NULL nếu luận văn)
--                @tom_tat           NVARCHAR(MAX) - tóm tắt (có thể NULL)
--                @duong_dan_dien_tu NVARCHAR(500) - URL file (bắt buộc nếu e-book)
--                @ma_nxb            VARCHAR(20)   - mã NXB (NULL được nếu luận văn)
--                @ds_tac_gia        NVARCHAR(MAX) - chuỗi JSON mảng tác giả:
--                                   [{"ma_tac_gia":"TG001","vai_tro":"tác giả chính","thu_tu_tac_gia":1}]
--                @ds_ma_the_loai    NVARCHAR(500) - các mã thể loại, cách nhau dấu ','
--                @ds_tu_khoa        NVARCHAR(500) = NULL - các từ khóa, cách nhau dấu ','
--   - Đầu ra   : Chèn bản ghi vào TAI_LIEU, VIET, THUOC, TAI_LIEU_TU_KHOA
--                hoặc ROLLBACK và ném lỗi THROW nếu vi phạm quy tắc.
-- =====================================================================
CREATE OR ALTER PROCEDURE dbo.sp_them_tai_lieu
    @ma_nv_thuc_hien    VARCHAR(20),
    @ma_tai_lieu       VARCHAR(20),
    @isbn              VARCHAR(20)    = NULL,
    @tieu_de           NVARCHAR(255),
    @nam_xuat_ban      SMALLINT,
    @lan_tai_ban       TINYINT        = 1,
    @so_trang          INT            = NULL,
    @ngon_ngu          NVARCHAR(30),
    @loai_tai_lieu     NVARCHAR(20),
    @gia_bia           DECIMAL(12, 0) = NULL,
    @tom_tat           NVARCHAR(MAX)  = NULL,
    @duong_dan_dien_tu NVARCHAR(500)  = NULL,
    @ma_nxb            VARCHAR(20)    = NULL,
    @ds_tac_gia        NVARCHAR(MAX),
    @ds_ma_the_loai    NVARCHAR(500),
    @ds_tu_khoa        NVARCHAR(500)  = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- 1: (BR21): Kiểm tra quyền Cán bộ thư viện đang làm việc
    IF NOT EXISTS (
        SELECT 1
        FROM NHAN_VIEN nv
        JOIN NGUOI_DUNG nd ON nv.ma_nguoi_dung = nd.ma_nguoi_dung
        WHERE nv.ma_nguoi_dung = @ma_nv_thuc_hien
          AND nv.chuc_vu = N'cán bộ thư viện'
          AND nv.trang_thai_lam_viec = N'đang làm'
          AND nd.trang_thai_tai_khoan = N'hoạt động'
    )
    BEGIN
        THROW 50021, N'BR21: Chỉ cán bộ thư viện đang hoạt động mới được biên mục tài liệu.', 1;
    END

    -- 2: Kiểm tra thông tin cơ bản, loại tài liệu, miền giá trị (BR02), ISBN (BR01), NXB và e-book (BR26)
    IF @ma_tai_lieu IS NULL OR LTRIM(RTRIM(@ma_tai_lieu)) = ''
       OR @tieu_de IS NULL OR LTRIM(RTRIM(@tieu_de)) = N''
        THROW 50001, N'Mã tài liệu và tiêu đề không được để trống.', 1;

    IF @loai_tai_lieu IS NULL
       OR @loai_tai_lieu NOT IN ('sách in', 'giáo trình', 'luận văn', 'e-book')
        THROW 50001, N'Loại tài liệu không hợp lệ (chỉ nhận: sách in, giáo trình, luận văn, e-book).', 1;

    IF @nam_xuat_ban IS NULL OR @nam_xuat_ban > YEAR(GETDATE())
        THROW 50002, N'BR02: Năm xuất bản không được để trống và không lớn hơn năm hiện tại.', 1;

    -- Kiểm tra giá bìa (BR02)
    IF @gia_bia < 0
        THROW 50002, N'BR02: Giá bìa không được nhỏ hơn 0.', 1;

    IF @loai_tai_lieu <> 'luận văn' AND @gia_bia IS NULL
        THROW 50002, N'BR02: Tài liệu không phải luận văn bắt buộc phải có giá bìa.', 1;

    -- Luận văn không áp dụng giá bìa
    IF @loai_tai_lieu = 'luận văn'
        SET @gia_bia = NULL;

    IF ISNULL(@lan_tai_ban, 1) < 1
        THROW 50002, N'BR02: Lần tái bản phải lớn hơn hoặc bằng 1.', 1;

    IF @so_trang IS NOT NULL AND @so_trang <= 0
        THROW 50002, N'BR02: Số trang phải lớn hơn 0.', 1;

    IF EXISTS (SELECT 1 FROM TAI_LIEU WHERE ma_tai_lieu = @ma_tai_lieu)
        THROW 50002, N'Mã tài liệu đã tồn tại trong hệ thống.', 1;

    -- Kiểm tra ISBN (BR01): Chỉ luận văn được phép NULL; có ISBN thì không được trùng
    DECLARE @isbn_clean VARCHAR(20) = NULLIF(LTRIM(RTRIM(@isbn)), '');

    IF @loai_tai_lieu <> 'luận văn' AND @isbn_clean IS NULL
        THROW 50001, N'Tài liệu không phải luận văn bắt buộc phải có mã ISBN.', 1;

    IF @isbn_clean IS NOT NULL
       AND EXISTS (SELECT 1 FROM TAI_LIEU WHERE isbn = @isbn_clean)
        THROW 50002, N'BR01: Mã ISBN đã tồn tại ở một tài liệu khác.', 1;

    -- Kiểm tra NXB (BR02): Chỉ luận văn được phép NULL ma_nxb; các loại khác bắt buộc có NXB hợp lệ
    DECLARE @ma_nxb_clean VARCHAR(20) = NULLIF(LTRIM(RTRIM(@ma_nxb)), '');

    IF @loai_tai_lieu <> 'luận văn' AND @ma_nxb_clean IS NULL
        THROW 50004, N'Tài liệu không phải luận văn phải có nhà xuất bản.', 1;

    IF @ma_nxb_clean IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM NHA_XUAT_BAN WHERE ma_nxb = @ma_nxb_clean)
        THROW 50004, N'Mã nhà xuất bản không tồn tại trong hệ thống.', 1;

    -- Kiểm tra quy tắc e-book (BR26)
    IF @loai_tai_lieu = 'e-book' AND (@duong_dan_dien_tu IS NULL OR LTRIM(RTRIM(@duong_dan_dien_tu)) = N'')
        THROW 50026, N'BR26: Tài liệu điện tử (e-book) bắt buộc phải có đường dẫn điện tử.', 1;

    IF @loai_tai_lieu <> 'e-book' AND @duong_dan_dien_tu IS NOT NULL AND LTRIM(RTRIM(@duong_dan_dien_tu)) <> N''
        THROW 50026, N'BR26: Tài liệu không phải e-book không được có đường dẫn điện tử.', 1;

    -- 3: Bóc tách và kiểm tra danh sách tác giả JSON (vai_tro, thu_tu_tac_gia)
    IF @ds_tac_gia IS NULL OR ISJSON(@ds_tac_gia) <> 1
        THROW 50005, N'Danh sách tác giả phải đúng định dạng JSON hợp lệ.', 1;

    DECLARE @tac_gia_temp TABLE (
        ma_tac_gia     VARCHAR(20),
        vai_tro        NVARCHAR(30),
        thu_tu_tac_gia TINYINT
    );

    INSERT INTO @tac_gia_temp (ma_tac_gia, vai_tro, thu_tu_tac_gia)
    SELECT
        LTRIM(RTRIM(ma_tac_gia)),
        LTRIM(RTRIM(vai_tro)),
        thu_tu_tac_gia
    FROM OPENJSON(@ds_tac_gia)
    WITH (
        ma_tac_gia     VARCHAR(20)  '$.ma_tac_gia',
        vai_tro        NVARCHAR(30) '$.vai_tro',
        thu_tu_tac_gia TINYINT      '$.thu_tu_tac_gia'
    );

    IF NOT EXISTS (SELECT 1 FROM @tac_gia_temp)
        THROW 50005, N'Mỗi tài liệu bắt buộc phải có ít nhất một tác giả.', 1;

    IF EXISTS (
        SELECT 1
        FROM @tac_gia_temp
        WHERE ma_tac_gia IS NULL OR ma_tac_gia = ''
           OR vai_tro IS NULL OR vai_tro NOT IN ('tác giả chính', 'đồng tác giả', 'chủ biên', 'dịch giả')
           OR thu_tu_tac_gia IS NULL OR thu_tu_tac_gia < 1
    )
    BEGIN
        THROW 50005, N'Thông tin mã tác giả, vai trò hoặc thứ tự tác giả không hợp lệ.', 1;
    END

    IF @ds_ma_the_loai IS NULL OR LTRIM(RTRIM(@ds_ma_the_loai)) = N''
        THROW 50005, N'Mỗi tài liệu bắt buộc phải thuộc ít nhất một thể loại.', 1;

    -- 4: Chèn vào 4 bảng trong TRANSACTION
    BEGIN TRY
        BEGIN TRANSACTION;

        -- 4a. Chèn thông tin chính vào TAI_LIEU
        INSERT INTO TAI_LIEU (
            ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, lan_tai_ban, so_trang,
            ngon_ngu, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, tom_tat,
            duong_dan_dien_tu, ma_nxb
        )
        VALUES (
            @ma_tai_lieu, @isbn_clean, @tieu_de, @nam_xuat_ban,
            ISNULL(@lan_tai_ban, 1), @so_trang, @ngon_ngu, @loai_tai_lieu,
            'đang phục vụ', @gia_bia, @tom_tat,
            NULLIF(LTRIM(RTRIM(@duong_dan_dien_tu)), N''), @ma_nxb_clean
        );

        -- 4b. Chèn danh sách tác giả đầy đủ 4 cột vào VIET
        INSERT INTO VIET (ma_tai_lieu, ma_tac_gia, vai_tro, thu_tu_tac_gia)
        SELECT @ma_tai_lieu, ma_tac_gia, vai_tro, thu_tu_tac_gia
        FROM @tac_gia_temp;

        -- 4c. Chèn danh sách thể loại vào THUOC
        INSERT INTO THUOC (ma_tai_lieu, ma_the_loai)
        SELECT DISTINCT @ma_tai_lieu, LTRIM(RTRIM(value))
        FROM STRING_SPLIT(@ds_ma_the_loai, N',')
        WHERE LTRIM(RTRIM(value)) <> N'';

        IF @@ROWCOUNT = 0
            THROW 50005, N'Danh sách thể loại không hợp lệ.', 1;

        -- 4d. Chèn danh sách từ khóa vào TAI_LIEU_TU_KHOA (nếu @ds_tu_khoa có dữ liệu)
        IF @ds_tu_khoa IS NOT NULL AND LTRIM(RTRIM(@ds_tu_khoa)) <> N''
        BEGIN
            INSERT INTO TAI_LIEU_TU_KHOA (ma_tai_lieu, tu_khoa)
            SELECT DISTINCT @ma_tai_lieu, LTRIM(RTRIM(value))
            FROM STRING_SPLIT(@ds_tu_khoa, N',')
            WHERE LTRIM(RTRIM(value)) <> N'';

            IF @@ROWCOUNT = 0
                THROW 50005, N'Danh sách từ khóa không hợp lệ.', 1;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- =====================================================================
-- Thủ tục 5 (App - FR24 / Màn hình M06):
--   - Chức năng: Cập nhật tình trạng, khu vực hoặc vị trí kệ của bản sao
--                (kích hoạt kiểm tra BR32, BR36 và gọi phân bổ đặt trước BR12).
--   - Đầu vào  : @ma_nv_thuc_hien   VARCHAR(20)  - mã cán bộ thư viện
--                @ma_tai_lieu       VARCHAR(20)  - mã tài liệu
--                @so_thu_tu_ban_sao SMALLINT     - số thứ tự bản sao
--                @tinh_trang_moi    NVARCHAR(20) = NULL - tình trạng mới (NULL = giữ nguyên)
--                @ma_khu_vuc_moi    VARCHAR(20)  = NULL - khu vực mới (NULL = giữ nguyên)
--                @vi_tri_ke_moi     NVARCHAR(50) = NULL - vị trí kệ mới (NULL = giữ nguyên)
--   - Đầu ra   : Cập nhật BAN_SAO; nếu bản sao chuyển sang sẵn sàng ở khu
--                mượn về và có đặt trước đang chờ thì gọi sp_phan_bo_ban_sao.
-- =====================================================================
CREATE OR ALTER PROCEDURE dbo.sp_cap_nhat_ban_sao
    @ma_nv_thuc_hien   VARCHAR(20),
    @ma_tai_lieu       VARCHAR(20),
    @so_thu_tu_ban_sao SMALLINT,
    @tinh_trang_moi    NVARCHAR(20) = NULL,
    @ma_khu_vuc_moi    VARCHAR(20)  = NULL,
    @vi_tri_ke_moi     NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Bước 1 (BR21): Kiểm tra quyền Cán bộ thư viện đang làm việc
    IF NOT EXISTS (
        SELECT 1
        FROM NHAN_VIEN nv
        JOIN NGUOI_DUNG nd ON nv.ma_nguoi_dung = nd.ma_nguoi_dung
        WHERE nv.ma_nguoi_dung = @ma_nv_thuc_hien
          AND nv.chuc_vu = N'cán bộ thư viện'
          AND nv.trang_thai_lam_viec = N'đang làm'
          AND nd.trang_thai_tai_khoan = N'hoạt động'
    )
    BEGIN
        THROW 50021, N'BR21: Chỉ cán bộ thư viện đang hoạt động mới được cập nhật bản sao.', 1;
    END

    -- Bước 2: Kiểm tra bản sao và khu vực mới (nếu có) có tồn tại không
    IF NOT EXISTS (
        SELECT 1
        FROM BAN_SAO
        WHERE ma_tai_lieu = @ma_tai_lieu AND so_thu_tu_ban_sao = @so_thu_tu_ban_sao
    )
    BEGIN
        THROW 50004, N'Bản sao tài liệu không tồn tại trong hệ thống.', 1;
    END

    IF @ma_khu_vuc_moi IS NOT NULL AND NOT EXISTS (SELECT 1 FROM KHU_VUC WHERE ma_khu_vuc = @ma_khu_vuc_moi)
    BEGIN
        THROW 50004, N'Mã khu vực mới không tồn tại trong hệ thống.', 1;
    END

    -- Bước 3: Cập nhật bản sao (Trigger trg_ban_sao_br26_br32_br36 sẽ tự kiểm tra BR32, BR36)
    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE BAN_SAO
        SET tinh_trang = ISNULL(@tinh_trang_moi, tinh_trang),
            ma_khu_vuc = ISNULL(@ma_khu_vuc_moi, ma_khu_vuc),
            vi_tri_ke  = ISNULL(@vi_tri_ke_moi, vi_tri_ke)
        WHERE ma_tai_lieu = @ma_tai_lieu AND so_thu_tu_ban_sao = @so_thu_tu_ban_sao;

        -- Bước 4 (BR12): Nếu bản sao đang ở trạng thái sẵn sàng tại khu mượn về
        --                và có độc giả đang đặt trước, gọi thủ tục phân bổ của Mảng D
        IF EXISTS (
            SELECT 1
            FROM BAN_SAO bs
            JOIN KHU_VUC kv ON bs.ma_khu_vuc = kv.ma_khu_vuc
            WHERE bs.ma_tai_lieu = @ma_tai_lieu
              AND bs.so_thu_tu_ban_sao = @so_thu_tu_ban_sao
              AND bs.tinh_trang = 'sẵn sàng'
              AND kv.loai_khu_vuc = 'mượn về'
        )
        AND EXISTS (
            SELECT 1
            FROM DAT_TRUOC
            WHERE ma_tai_lieu = @ma_tai_lieu
              AND trang_thai = 'đang chờ'
        )
        BEGIN
            IF OBJECT_ID('dbo.sp_phan_bo_ban_sao', 'P') IS NOT NULL
            EXEC dbo.sp_phan_bo_ban_sao
                @tl = @ma_tai_lieu,
                @stt = @so_thu_tu_ban_sao;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO