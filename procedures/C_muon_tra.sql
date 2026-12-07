
USE libms;
GO

-- ---------------------------------------------------------------------
-- 1. Thủ tục hỗ trợ: kiểm tra nhân viên đang làm việc (BR21)
--    Không bắt buộc chức vụ can_bo_thu_vien vì quan_tri_vien cũng được đứng quầy.
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_c_kiem_tra_nhan_vien
    @ma_nv VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    IF @ma_nv IS NULL OR LTRIM(RTRIM(@ma_nv)) = ''
        THROW 50021, 'BR21: Ma nhan vien khong duoc rong.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM NHAN_VIEN nv
        JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = nv.ma_nguoi_dung
        WHERE nv.ma_nguoi_dung = @ma_nv
          AND nv.trang_thai_lam_viec = 'đang làm'
          AND nd.trang_thai_tai_khoan = 'hoạt động'
    )
        THROW 50021, 'BR21: Nhan vien khong ton tai, da nghi viec hoac tai khoan bi khoa.', 1;
END;
GO

-- ---------------------------------------------------------------------
-- 2. Thủ tục hỗ trợ: kiểm tra độc giả đủ điều kiện lưu thông 
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_c_kiem_tra_doc_gia
    @ma_doc_gia     VARCHAR(10),
    @ngay_xet       DATE,
    @loai_doc_gia   VARCHAR(20) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @ma_doc_gia IS NULL OR LTRIM(RTRIM(@ma_doc_gia)) = ''
        THROW 50005, 'BR05: Ma doc gia khong duoc rong.', 1;

    -- tài khoản hoạt động, thẻ hoạt động và còn hạn tại @ngay_xet
    IF NOT EXISTS (
        SELECT 1
        FROM DOC_GIA dg
        JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = dg.ma_nguoi_dung
        JOIN THE_THU_VIEN th ON th.ma_doc_gia = dg.ma_nguoi_dung
        WHERE dg.ma_nguoi_dung = @ma_doc_gia
          AND nd.trang_thai_tai_khoan = 'hoạt động'
          AND th.trang_thai = 'hoạt động'
          AND th.ngay_cap <= @ngay_xet
          AND th.ngay_het_han >= @ngay_xet
    )
        THROW 50005, 'BR05: Tai khoan hoac the thu vien cua doc gia khong hoat dong/da het han.', 1;

    -- thuộc đúng 1 lớp con độc giả
    SET @loai_doc_gia = dbo.fn_c_loai_doc_gia(@ma_doc_gia);
    IF @loai_doc_gia IS NULL
        THROW 50004, 'BR04: Doc gia khong thuoc dung mot nhom doi tuong hop le.', 1;

    -- không có sách mượn quá hạn chưa trả
    IF EXISTS (
        SELECT 1
        FROM PHIEU_MUON pm
        JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon = pm.ma_phieu_muon
        WHERE pm.ma_doc_gia = @ma_doc_gia
          AND ct.ngay_tra_thuc_te IS NULL
          AND ct.han_tra < @ngay_xet
    )
        THROW 50010, 'BR10: Doc gia dang co tai lieu qua han chua tra.', 1;

    -- tổng nợ phạt chưa thu không vượt ngưỡng NGUONG_NO_PHAT
    DECLARE @nguong_no DECIMAL(12,2) = dbo.fn_c_tham_so_so('NGUONG_NO_PHAT', 'tất cả');
    IF @nguong_no IS NULL OR @nguong_no < 0
        THROW 50028, 'BR28: Tham so NGUONG_NO_PHAT chua duoc cau hinh hop le.', 1;

    DECLARE @tong_no DECIMAL(18,0) = (
        SELECT ISNULL(SUM(pp.so_tien), 0)
        FROM PHIEU_PHAT pp
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = pp.ma_phieu_muon
        WHERE pm.ma_doc_gia = @ma_doc_gia
          AND pp.trang_thai = 'chưa thu'
    );

    IF @tong_no > @nguong_no
        THROW 50010, 'BR10: Tong no phat chua thu vuot qua nguong cho phep.', 1;
END;
GO

-- ---------------------------------------------------------------------
-- 3. sp_lap_phieu_muon (Thủ tục 1 chấm điểm — FR10, M05)
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_lap_phieu_muon
    @ma_phieu_muon      VARCHAR(10),
    @ma_doc_gia         VARCHAR(10),
    @ma_nv_xu_ly        VARCHAR(10),
    @danh_sach_ban_sao  VARCHAR(MAX),
    @ngay_muon          DATE = NULL,
    @ghi_chu           VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own_tran BIT = 0;
    DECLARE @hom_nay DATE = ISNULL(@ngay_muon, GETDATE());
    DECLARE @loai_doc_gia VARCHAR(20);
    DECLARE @han_tra DATE;

    -- Kiểm tra dữ liệu đầu vào
    IF NULLIF(LTRIM(RTRIM(@ma_phieu_muon)), '') IS NULL
        THROW 50001, N'BR01: Mã phiếu mượn không được rỗng.', 1;

    IF NULLIF(LTRIM(RTRIM(@danh_sach_ban_sao)), '') IS NULL
        THROW 50001, N'BR01: Phải chọn ít nhất một bản sao.', 1;

    -- Nhân viên không lập phiếu cho chính mình
    IF @ma_nv_xu_ly = @ma_doc_gia
        THROW 50034, N'BR34: Nhân viên không được lập phiếu cho chính mình.', 1;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @own_tran = 1;
        END;

        -- Kiểm tra nhân viên
        EXEC dbo.sp_c_kiem_tra_nhan_vien @ma_nv_xu_ly;

        -- Kiểm tra độc giả
        EXEC dbo.sp_c_kiem_tra_doc_gia
            @ma_doc_gia, @hom_nay, @loai_doc_gia OUTPUT;

        IF EXISTS (
            SELECT 1 FROM PHIEU_MUON
            WHERE ma_phieu_muon = @ma_phieu_muon
        )
            THROW 50001, N'BR01: Mã phiếu mượn đã tồn tại.', 1;

        -- Lấy tham số mượn sách
        DECLARE @so_cuon DECIMAL(12,2) =
            dbo.fn_c_tham_so_so('SO_CUON_TOI_DA', @loai_doc_gia);

        DECLARE @so_ngay DECIMAL(12,2) =
            dbo.fn_c_tham_so_so('SO_NGAY_MUON', @loai_doc_gia);

        IF @so_cuon IS NULL OR @so_cuon <= 0
           OR @so_cuon <> FLOOR(@so_cuon)
           OR @so_ngay IS NULL OR @so_ngay <= 0
           OR @so_ngay <> FLOOR(@so_ngay)
            THROW 50028, N'BR28: Tham số mượn sách không hợp lệ.', 1;

        SET @han_tra = DATEADD(DAY, CAST(@so_ngay AS INT), @hom_nay);

        -- Tạo phiếu mượn
        INSERT INTO PHIEU_MUON (
            ma_phieu_muon, ngay_muon, ghi_chu,
            ma_doc_gia, ma_nv_xu_ly
        )
        VALUES (
            @ma_phieu_muon, @hom_nay, @ghi_chu,
            @ma_doc_gia, @ma_nv_xu_ly
        );

        -- Khai báo biến xử lý danh sách bản sao
        DECLARE @chuoi VARCHAR(MAX) = @danh_sach_ban_sao + ',';
        DECLARE @item VARCHAR(MAX);
        DECLARE @pos INT, @colon INT;
        DECLARE @ma_tl VARCHAR(10);
        DECLARE @stt_bs SMALLINT;
        DECLARE @stt SMALLINT = 0;

        DECLARE @loai_tl VARCHAR(20);
        DECLARE @tt_phuc_vu VARCHAR(20);
        DECLARE @tinh_trang VARCHAR(20);
        DECLARE @loai_kv VARCHAR(20);

        WHILE LEN(@chuoi) > 0
        BEGIN
            -- Tách từng bản sao
            SET @pos = CHARINDEX(',', @chuoi);
            SET @item = LTRIM(RTRIM(LEFT(@chuoi, @pos - 1)));
            SET @chuoi = SUBSTRING(@chuoi, @pos + 1, LEN(@chuoi));

            IF @item = '' CONTINUE;

            -- Tách mã tài liệu và số thứ tự bản sao
            SET @colon = CHARINDEX(':', @item);

            IF @colon <= 1 OR @colon >= LEN(@item) -- thiếu số thứ tự bản sao 
               OR LEN(@item) > 50
                THROW 50001, N'BR01: Định dạng bản sao không hợp lệ.', 1;

            IF LEN(LTRIM(RTRIM(LEFT(@item, @colon - 1)))) > 10
                THROW 50001, N'BR01: Mã tài liệu không hợp lệ.', 1;

            SET @ma_tl = LTRIM(RTRIM(LEFT(@item, @colon - 1)));
            SET @stt_bs = TRY_CAST(
                LTRIM(RTRIM(SUBSTRING(@item, @colon + 1, LEN(@item))))
                AS SMALLINT
            );

            IF @ma_tl = '' OR @stt_bs IS NULL OR @stt_bs < 1
                THROW 50001, N'BR01: Mã tài liệu hoặc STT không hợp lệ.', 1;

            -- Kiểm tra hạn mức mượn
            IF dbo.fn_so_sach_dang_muon(@ma_doc_gia) + 1 > @so_cuon
                THROW 50006, N'BR06: Độc giả vượt quá số cuốn được mượn.', 1;

            -- Lấy thông tin bản sao
            SET @tinh_trang = NULL;

            SELECT
                @loai_tl = tl.loai_tai_lieu,
                @tt_phuc_vu = tl.trang_thai_phuc_vu,
                @tinh_trang = bs.tinh_trang,
                @loai_kv = kv.loai_khu_vuc
            FROM BAN_SAO bs WITH (UPDLOCK, ROWLOCK)
            JOIN TAI_LIEU tl ON tl.ma_tai_lieu = bs.ma_tai_lieu
            JOIN KHU_VUC kv ON kv.ma_khu_vuc = bs.ma_khu_vuc
            WHERE bs.ma_tai_lieu = @ma_tl
              AND bs.so_thu_tu_ban_sao = @stt_bs;

            IF @tinh_trang IS NULL
                THROW 50001, N'BR01: Bản sao không tồn tại.', 1;

            -- Kiểm tra điều kiện cho mượn về
            IF @loai_tl = 'e-book'
               OR @tt_phuc_vu <> 'đang phục vụ'
               OR @loai_kv <> 'mượn về'
                THROW 50008, N'BR08: Bản sao không được phép mượn về.', 1;

            -- Kiểm tra tình trạng và quyền giữ chỗ
            IF @tinh_trang <> 'sẵn sàng'
               AND NOT (
                   @tinh_trang = 'đang giữ chỗ'
                   AND EXISTS (
                       SELECT 1 FROM DAT_TRUOC
                       WHERE ma_doc_gia = @ma_doc_gia
                         AND ma_tai_lieu_giu_cho = @ma_tl
                         AND so_thu_tu_giu_cho = @stt_bs
                         AND trang_thai = 'sẵn sàng nhận'
                   )
               )
                THROW 50009, N'BR09: Bản sao không khả dụng cho độc giả.', 1;

            -- Không mượn đồng thời hai bản sao cùng tài liệu
            IF EXISTS (
                SELECT 1
                FROM CHI_TIET_PHIEU_MUON ct
                JOIN PHIEU_MUON pm
                    ON pm.ma_phieu_muon = ct.ma_phieu_muon
                WHERE pm.ma_doc_gia = @ma_doc_gia
                  AND ct.ma_tai_lieu = @ma_tl
                  AND ct.ngay_tra_thuc_te IS NULL
            )
                THROW 50009, N'BR09: Độc giả đang mượn tài liệu này.', 1;

            SET @stt = @stt + 1;

            -- Thêm chi tiết phiếu mượn
            INSERT INTO CHI_TIET_PHIEU_MUON (
                ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
                so_lan_gia_han, tinh_trang_khi_tra,
                ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
            )
            VALUES (
                @ma_phieu_muon, @stt, @han_tra, NULL,
                0, NULL, @ma_tl, @stt_bs, NULL
            );
        END;

        IF @stt = 0
            THROW 50001, N'BR01: Không có bản sao hợp lệ.', 1;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- ---------------------------------------------------------------------
-- 4. sp_ghi_nhan_tra (FR11, M05)
--    Cập nhật ngày trả -> trigger đưa BAN_SAO về 'sẵn sàng' -> nếu trễ hạn
--    gọi sp_lap_phieu_phat ('quá hạn') -> gọi sp_phan_bo_ban_sao của D.
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_ghi_nhan_tra
    @ma_phieu_muon  VARCHAR(10),
    @stt            SMALLINT,
    @ma_nv_nhan_tra VARCHAR(10),
    @ngay_tra       DATE = NULL,
    @ma_phieu_phat  VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own_tran BIT = 0;
    DECLARE @ngay_thuc_te DATE = ISNULL(@ngay_tra, CAST(GETDATE() AS DATE));
    DECLARE @ma_doc_gia VARCHAR(10);
    DECLARE @ngay_muon DATE;
    DECLARE @han_tra DATE;
    DECLARE @da_tra DATE;
    DECLARE @ma_tl VARCHAR(10);
    DECLARE @stt_bs SMALLINT;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @own_tran = 1;
        END
        ELSE
            SAVE TRANSACTION sp_tra_save;

        -- BR21: nhân viên đang làm việc
        EXEC dbo.sp_c_kiem_tra_nhan_vien @ma_nv_nhan_tra;

        SELECT
            @ma_doc_gia = pm.ma_doc_gia,
            @ngay_muon  = pm.ngay_muon,
            @han_tra    = ct.han_tra,
            @da_tra     = ct.ngay_tra_thuc_te,
            @ma_tl      = ct.ma_tai_lieu,
            @stt_bs     = ct.so_thu_tu_ban_sao
        FROM CHI_TIET_PHIEU_MUON ct WITH (UPDLOCK, ROWLOCK)
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE ct.ma_phieu_muon = @ma_phieu_muon
          AND ct.stt = @stt;

        IF @ma_doc_gia IS NULL
            THROW 50001, 'BR01: Khong tim thay chi tiet phieu muon.', 1;

        IF @da_tra IS NOT NULL
            THROW 50011, 'BR11: Dong muon nay da duoc ghi nhan tra truoc do.', 1;

        -- BR34: nhân viên không tự ghi nhận trả cho chính mình
        IF @ma_nv_nhan_tra = @ma_doc_gia
            THROW 50034, 'BR34: Nhan vien khong duoc ghi nhan tra cho chinh minh.', 1;

        -- BR30: ngày trả không nhỏ hơn ngày mượn
        IF @ngay_thuc_te < @ngay_muon
            THROW 50030, 'BR30: Ngay tra thuc te khong duoc nho hon ngay muon.', 1;

        -- Cập nhật chi tiết phiếu mượn -> trigger đưa bản sao về 'sẵn sàng'
        UPDATE CHI_TIET_PHIEU_MUON
        SET ngay_tra_thuc_te   = @ngay_thuc_te,
            tinh_trang_khi_tra = 'bình thường',
            ma_nv_nhan_tra     = @ma_nv_nhan_tra
        WHERE ma_phieu_muon = @ma_phieu_muon
          AND stt = @stt;

        -- BR15: nếu trả trễ thì lập phiếu phạt quá hạn bằng thủ tục của mảng D
        IF @ngay_thuc_te > @han_tra
        BEGIN
            IF @ma_phieu_phat IS NULL OR LTRIM(RTRIM(@ma_phieu_phat)) = ''
                THROW 50015, 'BR15: Tra qua han bat buoc phai cung cap ma phieu phat.', 1;

            EXEC dbo.sp_lap_phieu_phat
                @ma_phieu_phat,
                @ma_phieu_muon,
                @stt,
                'quá hạn',
                NULL,
                @ma_nv_nhan_tra;
        END;

        -- BR12: phân bổ bản sao cho hàng đợi đặt trước (gọi thủ tục dùng chung của D)
        DECLARE @thoi_diem DATETIME = CAST(@ngay_thuc_te AS DATETIME);
        EXEC dbo.sp_phan_bo_ban_sao @ma_tl, @stt_bs, @thoi_diem;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        ELSE IF @own_tran = 0 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION sp_tra_save;
        THROW;
    END CATCH;
END;
GO

-- ---------------------------------------------------------------------
-- 5. sp_gia_han (FR12, M04/M05)
--    - Chỉ chặn đặt trước khi tài liệu còn yêu cầu đặt trước 'đang chờ'.
--    - Nếu có nhân viên thao tác: kiểm tra nhân viên không gia hạn dòng mượn của chính mình.
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_gia_han
    @ma_phieu_muon  VARCHAR(10),
    @stt            SMALLINT,
    @ma_nv_xu_ly    VARCHAR(10) = NULL,
    @ngay_xet       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own_tran BIT = 0;
    DECLARE @hom_nay DATE = ISNULL(@ngay_xet, CAST(GETDATE() AS DATE));
    DECLARE @ma_doc_gia VARCHAR(10);
    DECLARE @han_tra DATE;
    DECLARE @da_tra DATE;
    DECLARE @so_lan SMALLINT;
    DECLARE @ma_tl VARCHAR(10);
    DECLARE @loai_doc_gia VARCHAR(20);

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @own_tran = 1;
        END
        ELSE
            SAVE TRANSACTION sp_gia_han_save;

        SELECT
            @ma_doc_gia = pm.ma_doc_gia,
            @han_tra    = ct.han_tra,
            @da_tra     = ct.ngay_tra_thuc_te,
            @so_lan     = ct.so_lan_gia_han,
            @ma_tl      = ct.ma_tai_lieu
        FROM CHI_TIET_PHIEU_MUON ct WITH (UPDLOCK, ROWLOCK)
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE ct.ma_phieu_muon = @ma_phieu_muon
          AND ct.stt = @stt;

        IF @ma_doc_gia IS NULL
            THROW 50001, 'BR01: Khong tim thay chi tiet phieu muon.', 1;

        IF @da_tra IS NOT NULL
            THROW 50011, 'BR11: Tai lieu da duoc tra, khong the gia han.', 1;

        IF @ma_nv_xu_ly IS NOT NULL
        BEGIN
            -- BR21: nhân viên đang làm việc
            EXEC dbo.sp_c_kiem_tra_nhan_vien @ma_nv_xu_ly;

            -- BR34: nhân viên không gia hạn dòng mượn của chính mình
            IF @ma_nv_xu_ly = @ma_doc_gia
                THROW 50034, 'BR34: Nhan vien khong duoc gia han dong muon cua chinh minh.', 1;
        END;

        -- BR11: chỉ được gia hạn khi chưa quá hạn tại thời điểm xét
        IF @hom_nay > @han_tra
            THROW 50011, 'BR11: Dong muon da qua han, khong duoc gia han.', 1;

        -- BR05, BR10: độc giả hoạt động, thẻ còn hạn, không có sách quá hạn hay nợ vượt ngưỡng
        EXEC dbo.sp_c_kiem_tra_doc_gia @ma_doc_gia, @hom_nay, @loai_doc_gia OUTPUT;

        -- BR11, BR33: kiểm tra số lần gia hạn tối đa & số ngày gia hạn thêm
        DECLARE @ts_gia_han DECIMAL(12,2) = dbo.fn_c_tham_so_so('SO_LAN_GIA_HAN_TOI_DA', @loai_doc_gia);
        DECLARE @ts_ngay    DECIMAL(12,2) = dbo.fn_c_tham_so_so('SO_NGAY_MUON', @loai_doc_gia);

        IF @ts_gia_han IS NULL OR @ts_gia_han < 0 OR @ts_gia_han <> FLOOR(@ts_gia_han)
            THROW 50028, 'BR28: Tham so SO_LAN_GIA_HAN_TOI_DA khong hop le.', 1;
        IF @ts_ngay IS NULL OR @ts_ngay <= 0 OR @ts_ngay <> FLOOR(@ts_ngay)
            THROW 50028, 'BR28: Tham so SO_NGAY_MUON khong hop le.', 1;

        IF @so_lan >= CAST(@ts_gia_han AS SMALLINT)
            THROW 50011, 'BR11: Da dat so lan gia han toi da.', 1;

        -- BR11 (bản main 12): chỉ chặn khi tài liệu còn yêu cầu đặt trước 'đang chờ'
        IF EXISTS (
            SELECT 1
            FROM DAT_TRUOC
            WHERE ma_tai_lieu = @ma_tl
              AND trang_thai = 'đang chờ'
        )
            THROW 50011, 'BR11: Tai lieu dang co nguoi dat truoc dang cho, khong the gia han.', 1;

        UPDATE CHI_TIET_PHIEU_MUON
        SET han_tra        = DATEADD(DAY, CAST(@ts_ngay AS INT), han_tra),
            so_lan_gia_han = so_lan_gia_han + 1
        WHERE ma_phieu_muon = @ma_phieu_muon
          AND stt = @stt;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        ELSE IF @own_tran = 0 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION sp_gia_han_save;
        THROW;
    END CATCH;
END;
GO

-- ---------------------------------------------------------------------
-- 6. sp_bao_mat_hu_hong (FR13, M05)
--    - Ghi nhận 'hư hỏng' hoặc 'mất', cập nhật trạng thái bản sao qua trigger.
--    - Nếu 'mất': lập phiếu phạt loại 'mất' (không kèm phạt quá hạn).
--    - Nếu 'hư hỏng': nếu trả trễ thì lập phiếu phạt 'quá hạn' trước rồi lập 'hư hỏng'.
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_bao_mat_hu_hong
    @ma_phieu_muon          VARCHAR(10),
    @stt                    SMALLINT,
    @tinh_trang_khi_tra     VARCHAR(20),    -- 'hư hỏng' hoặc 'mất'
    @ma_nv_nhan_tra         VARCHAR(10),
    @ma_phieu_phat_hu_mat   VARCHAR(10),
    @muc_hu_hong            DECIMAL(12,0) = NULL,
    @ma_phieu_phat_qua_han  VARCHAR(10) = NULL,
    @ngay_ghi_nhan          DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own_tran BIT = 0;
    DECLARE @ngay_thuc_te DATE = ISNULL(@ngay_ghi_nhan, CAST(GETDATE() AS DATE));
    DECLARE @ma_doc_gia VARCHAR(10);
    DECLARE @ngay_muon DATE;
    DECLARE @han_tra DATE;
    DECLARE @da_tra DATE;

    IF @tinh_trang_khi_tra NOT IN ('hư hỏng', 'mất')
        THROW 50001, N'BR01: Tình trạng ghi nhận chỉ nhận "hư hỏng" hoặc "mất".', 1;

    IF @ma_phieu_phat_hu_mat IS NULL OR LTRIM(RTRIM(@ma_phieu_phat_hu_mat)) = ''
        THROW 50001, 'BR01: Ma phieu phat hu hong/mat khong duoc rong.', 1;

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @own_tran = 1;
        END
        ELSE
            SAVE TRANSACTION sp_bao_mat_save;

        -- BR21: nhân viên đang làm việc
        EXEC dbo.sp_c_kiem_tra_nhan_vien @ma_nv_nhan_tra;

        SELECT
            @ma_doc_gia = pm.ma_doc_gia,
            @ngay_muon  = pm.ngay_muon,
            @han_tra    = ct.han_tra,
            @da_tra     = ct.ngay_tra_thuc_te
        FROM CHI_TIET_PHIEU_MUON ct WITH (UPDLOCK, ROWLOCK)
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE ct.ma_phieu_muon = @ma_phieu_muon
          AND ct.stt = @stt;

        IF @ma_doc_gia IS NULL
            THROW 50001, 'BR01: Khong tim thay chi tiet phieu muon.', 1;

        IF @da_tra IS NOT NULL
            THROW 50013, 'BR13: Dong muon nay da ket thuc truoc do.', 1;

        -- BR34: nhân viên ghi nhận phải khác độc giả của phiếu
        IF @ma_nv_nhan_tra = @ma_doc_gia
            THROW 50034, 'BR34: Nhan vien khong duoc ghi nhan mat/hu hong cho chinh minh.', 1;

        -- BR30: ngày ghi nhận không nhỏ hơn ngày mượn
        IF @ngay_thuc_te < @ngay_muon
            THROW 50030, 'BR30: Ngay ghi nhan khong duoc nho hon ngay muon.', 1;

        IF @tinh_trang_khi_tra = 'hư hỏng' AND (@muc_hu_hong IS NULL OR @muc_hu_hong < 0)
            THROW 50016, 'BR16: Muc phat hu hong phai lon hon hoac bang 0.', 1;

        -- Cập nhật chi tiết phiếu mượn -> trigger tự cập nhật BAN_SAO thành 'hư hỏng'/'mất'
        UPDATE CHI_TIET_PHIEU_MUON
        SET ngay_tra_thuc_te   = @ngay_thuc_te,
            tinh_trang_khi_tra = @tinh_trang_khi_tra,
            ma_nv_nhan_tra     = @ma_nv_nhan_tra
        WHERE ma_phieu_muon = @ma_phieu_muon
          AND stt = @stt;

        IF @tinh_trang_khi_tra = 'mất'
        BEGIN
            -- BR27: báo mất chỉ lập phiếu phạt 'mất', không kèm phạt quá hạn
            EXEC dbo.sp_lap_phieu_phat
                @ma_phieu_phat_hu_mat,
                @ma_phieu_muon,
                @stt,
                'mất',
                NULL,
                @ma_nv_nhan_tra;
        END
        ELSE
        BEGIN
            -- BR16, BR33: nếu vừa trễ hạn vừa hư hỏng, lập phạt 'quá hạn' trước
            IF @ngay_thuc_te > @han_tra
            BEGIN
                IF @ma_phieu_phat_qua_han IS NULL OR LTRIM(RTRIM(@ma_phieu_phat_qua_han)) = ''
                    THROW 50016, 'BR16: Tra tre kem hu hong can cung cap ma phieu phat qua han.', 1;

                EXEC dbo.sp_lap_phieu_phat
                    @ma_phieu_phat_qua_han,
                    @ma_phieu_muon,
                    @stt,
                    'quá hạn',
                    NULL,
                    @ma_nv_nhan_tra;
            END;

            EXEC dbo.sp_lap_phieu_phat
                @ma_phieu_phat_hu_mat,
                @ma_phieu_muon,
                @stt,
                'hư hỏng',
                @muc_hu_hong,
                @ma_nv_nhan_tra;
        END;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        ELSE IF @own_tran = 0 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION sp_bao_mat_save;
        THROW;
    END CATCH;
END;
GO

-- ---------------------------------------------------------------------
-- 7. sp_tim_lai_ban_sao 
--    Khi sách đã báo mất được mang trả lại:
--      1) Hủy phiếu phạt 'mất' nếu đang 'chưa thu' qua sp_huy_phieu_phat.
--      2) Cập nhật chi tiết phiếu mượn sang ngay_mang_tra, 'bình thường'
--         (trigger đưa bản sao từ 'mất' -> 'sẵn sàng').
--      3) Nếu trả trễ so với han_tra -> lập phiếu phạt 'quá hạn' qua sp_lap_phieu_phat.
--      4) Phân bổ bản sao cho hàng đợi đặt trước qua sp_phan_bo_ban_sao.
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_tim_lai_ban_sao
    @ma_phieu_muon          VARCHAR(10),
    @stt                    SMALLINT,
    @ma_nv_xu_ly            VARCHAR(10),
    @ngay_mang_tra          DATE = NULL,
    @ma_phieu_phat_qua_han  VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @own_tran BIT = 0;
    DECLARE @ngay_thuc_te DATE = ISNULL(@ngay_mang_tra, CAST(GETDATE() AS DATE));
    DECLARE @ma_doc_gia VARCHAR(10);
    DECLARE @ngay_muon DATE;
    DECLARE @han_tra DATE;
    DECLARE @tinh_trang_tra VARCHAR(20);
    DECLARE @ma_tl VARCHAR(10);
    DECLARE @stt_bs SMALLINT;
    DECLARE @ma_pp_mat VARCHAR(10);
    DECLARE @tt_pp_mat VARCHAR(20);

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @own_tran = 1;
        END
        ELSE
            SAVE TRANSACTION sp_tim_lai_save;

        -- BR21: nhân viên đang làm việc
        EXEC dbo.sp_c_kiem_tra_nhan_vien @ma_nv_xu_ly;

        SELECT
            @ma_doc_gia     = pm.ma_doc_gia,
            @ngay_muon      = pm.ngay_muon,
            @han_tra        = ct.han_tra,
            @tinh_trang_tra = ct.tinh_trang_khi_tra,
            @ma_tl          = ct.ma_tai_lieu,
            @stt_bs         = ct.so_thu_tu_ban_sao
        FROM CHI_TIET_PHIEU_MUON ct WITH (UPDLOCK, ROWLOCK)
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE ct.ma_phieu_muon = @ma_phieu_muon
          AND ct.stt = @stt;

        IF @ma_doc_gia IS NULL
            THROW 50001, 'BR01: Khong tim thay chi tiet phieu muon.', 1;

        IF @tinh_trang_tra <> 'mất'
            THROW 50035, 'BR35: Chi duoc tim lai ban sao doi voi dong muon dang bao mat.', 1;

        -- BR34: nhân viên xử lý phải khác độc giả của phiếu
        IF @ma_nv_xu_ly = @ma_doc_gia
            THROW 50034, 'BR34: Nhan vien khong duoc xu ly tim lai sach cho chinh minh.', 1;

        -- BR30: ngày mang trả không nhỏ hơn ngày mượn
        IF @ngay_thuc_te < @ngay_muon
            THROW 50030, 'BR30: Ngay mang tra khong duoc nho hon ngay muon.', 1;

        -- Tìm phiếu phạt 'mất' liên quan (nếu có)
        SELECT TOP 1
            @ma_pp_mat = ma_phieu_phat,
            @tt_pp_mat = trang_thai
        FROM PHIEU_PHAT
        WHERE ma_phieu_muon = @ma_phieu_muon
          AND stt_chi_tiet = @stt
          AND loai_phat = 'mất';

        -- BR35: nếu phiếu phạt mất chưa thu thì hủy; nếu đã thu thì giữ nguyên phiếu đã thu (không hủy)
        IF @ma_pp_mat IS NOT NULL AND @tt_pp_mat = 'chưa thu'
        BEGIN
            EXEC dbo.sp_huy_phieu_phat
                @ma_pp_mat,
                @ma_nv_xu_ly,
                'Tim lai ban sao da bao mat (BR35)';
        END;

        -- Cập nhật chi tiết phiếu mượn -> trigger đưa BAN_SAO từ 'mất' về 'sẵn sàng'
        UPDATE CHI_TIET_PHIEU_MUON
        SET ngay_tra_thuc_te   = @ngay_thuc_te,
            tinh_trang_khi_tra = 'bình thường',
            ma_nv_nhan_tra     = @ma_nv_xu_ly
        WHERE ma_phieu_muon = @ma_phieu_muon
          AND stt = @stt;

        -- BR15 & BR27: nếu trả trễ hạn và không còn phiếu phạt 'mất' chưa hủy chặn lại
        -- (lưu ý: nếu phiếu phạt 'mất' đã thu trước đó thì theo BR27 vẫn tồn tại phiếu mất chưa hủy)
        IF @ngay_thuc_te > @han_tra AND (@tt_pp_mat IS NULL OR @tt_pp_mat <> 'đã thu')
        BEGIN
            IF @ma_phieu_phat_qua_han IS NULL OR LTRIM(RTRIM(@ma_phieu_phat_qua_han)) = ''
                THROW 50015, 'BR15: Mang tra qua han can cung cap ma phieu phat qua han.', 1;

            EXEC dbo.sp_lap_phieu_phat
                @ma_phieu_phat_qua_han,
                @ma_phieu_muon,
                @stt,
                'quá hạn',
                NULL,
                @ma_nv_xu_ly;
        END;

        -- BR12: phân bổ bản sao vừa tìm lại cho hàng đợi đặt trước
        DECLARE @thoi_diem DATETIME = CAST(@ngay_thuc_te AS DATETIME);
        EXEC dbo.sp_phan_bo_ban_sao @ma_tl, @stt_bs, @thoi_diem;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        ELSE IF @own_tran = 0 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION sp_tim_lai_save;
        THROW;
    END CATCH;
END;
GO
