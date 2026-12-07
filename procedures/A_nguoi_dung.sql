USE libms;
GO

-- ---------------------------------------------------------------------
-- sp_them_tham_so  (INSERT)
--   Đầu vào : @ma_tham_so, @pham_vi_ap_dung, @gia_tri; tùy chọn @don_vi, @mo_ta
--   Đầu ra  : 1 dòng THAM_SO_HE_THONG vừa thêm
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_them_tham_so
  @ma_tham_so      VARCHAR(30),
  @pham_vi_ap_dung VARCHAR(20),
  @gia_tri         VARCHAR(20),
  @ma_nv_thuc_hien VARCHAR(10),
  @don_vi          VARCHAR(30)  = NULL,
  @mo_ta           VARCHAR(255) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;
  DECLARE @loi NVARCHAR(200);

  BEGIN TRY
    -- BR21: kiểm tra quyền quản trị viên trước mọi bước khác
    SET @loi = dbo.fn_kiem_tra_quan_tri(@ma_nv_thuc_hien);
    IF @loi IS NOT NULL
      THROW 50033, @loi, 1;

    SET @ma_tham_so = UPPER(TRIM(@ma_tham_so));
    SET @pham_vi_ap_dung = LOWER(TRIM(@pham_vi_ap_dung));
    SET @gia_tri = TRIM(@gia_tri);

    BEGIN TRANSACTION;
    IF @ma_tham_so IN ('GIO_BAT_DAU', 'GIO_KET_THUC')
    BEGIN
      DECLARE @gio_doi_ung VARCHAR(20);
      SELECT @gio_doi_ung = gia_tri
      FROM dbo.THAM_SO_HE_THONG WITH (UPDLOCK, HOLDLOCK)
      WHERE pham_vi_ap_dung = @pham_vi_ap_dung
        AND ma_tham_so = CASE @ma_tham_so WHEN 'GIO_BAT_DAU'
                            THEN 'GIO_KET_THUC' ELSE 'GIO_BAT_DAU' END;
    END;
    -- Hàm kiểm tra so sánh hai mốc trong khi khóa còn hiệu lực. 
    SET @loi = dbo.fn_kiem_tra_tham_so(@ma_tham_so, @pham_vi_ap_dung, @gia_tri);
    IF @loi IS NOT NULL
      THROW 50033, @loi, 1;

    IF @ma_tham_so IN ('SO_CUON_TOI_DA','SO_NGAY_MUON','SO_LAN_GIA_HAN_TOI_DA')
       AND @pham_vi_ap_dung NOT IN ('sinh viên','giảng viên','nhân viên khác')
      THROW 50033, N'BR28: Quy định mượn áp dụng theo nhóm độc giả.', 1;

    IF @ma_tham_so IN ('MUC_PHAT_QUA_HAN','TY_LE_PHAT_MAT','NGUONG_NO_PHAT',
                        'SO_NGAY_GIU_CHO','SO_KHU_VUC_TOI_DA_MOI_CA','THOI_HAN_THE')
       AND @pham_vi_ap_dung <> 'tất cả'
      THROW 50033, N'BR28: Tham số dùng chung cần phạm vi tất cả.', 1;

    IF @ma_tham_so IN ('SO_CUON_TOI_DA','SO_NGAY_MUON','SO_NGAY_GIU_CHO',
                        'THOI_HAN_THE','SO_KHU_VUC_TOI_DA_MOI_CA','MUC_PHAT_QUA_HAN')
       AND @gia_tri NOT LIKE '%[1-9]%'
      THROW 50033, N'BR28: Giá trị phải lớn hơn 0.', 1;

    -- kiểm tra tham số đã tồn tại chưa
    IF EXISTS (SELECT 1 FROM dbo.THAM_SO_HE_THONG WITH (UPDLOCK, HOLDLOCK)
                WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung)
      THROW 50033, N'Tham số đã tồn tại.', 1;

    -- thêm tham số
    INSERT INTO dbo.THAM_SO_HE_THONG (ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta)
    VALUES (@ma_tham_so, @pham_vi_ap_dung, @gia_tri, @don_vi, @mo_ta);

    COMMIT TRANSACTION;

    SELECT ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta
    FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END
GO


-- ---------------------------------------------------------------------
-- sp_cap_nhat_tham_so  (UPDATE)
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_cap_nhat_tham_so
  @ma_tham_so      VARCHAR(30),
  @pham_vi_ap_dung VARCHAR(20),
  @gia_tri         VARCHAR(20),
  @ma_nv_thuc_hien VARCHAR(10),
  @don_vi          VARCHAR(30)  = NULL,
  @mo_ta           VARCHAR(255) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;

  DECLARE @loi NVARCHAR(200);
  DECLARE @gia_tri_cu VARCHAR(20);

  BEGIN TRY
  -- BR21: kiểm tra quyền quản trị viên trước mọi bước khác
    SET @loi = dbo.fn_kiem_tra_quan_tri(@ma_nv_thuc_hien);
    IF @loi IS NOT NULL
      THROW 50021, @loi, 1;

    SET @ma_tham_so      = UPPER(TRIM(@ma_tham_so));
    SET @pham_vi_ap_dung = LOWER(TRIM(@pham_vi_ap_dung));
    SET @gia_tri         = TRIM(@gia_tri);

    SET @loi = dbo.fn_kiem_tra_tham_so(@ma_tham_so, @pham_vi_ap_dung, @gia_tri);
    IF @loi IS NOT NULL
      THROW 50033, @loi, 1;

    BEGIN TRANSACTION;

    -- dòng phải tồn tại
    SELECT @gia_tri_cu = gia_tri
    FROM dbo.THAM_SO_HE_THONG WITH (UPDLOCK, HOLDLOCK)
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung;

    IF @gia_tri_cu IS NULL
      THROW 50033, N'FR37: Không tìm thấy tham số cần sửa', 1;

    UPDATE dbo.THAM_SO_HE_THONG
    SET gia_tri = @gia_tri,
      don_vi  = ISNULL(@don_vi, don_vi),
      mo_ta   = ISNULL(@mo_ta, mo_ta)
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung;

    COMMIT TRANSACTION;

    SELECT ma_tham_so, pham_vi_ap_dung, @gia_tri_cu AS gia_tri_cu, gia_tri AS gia_tri_moi, don_vi, mo_ta
    FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END
GO

-- ---------------------------------------------------------------------
-- sp_xoa_tham_so  (DELETE)
--   Đầu vào : @ma_tham_so, @pham_vi_ap_dung
--   Đầu ra  : 1 dòng thông báo kèm dòng đã xóa
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_xoa_tham_so
  @ma_tham_so      VARCHAR(30),
  @pham_vi_ap_dung VARCHAR(20),
  @ma_nv_thuc_hien VARCHAR(10)                -- nhan vien dang thao tac (BR21)
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;

  DECLARE @loi NVARCHAR(200);                

  BEGIN TRY
    -- BR21: kiem tra quyen truoc moi buoc khac
    SET @loi = dbo.fn_kiem_tra_quan_tri(@ma_nv_thuc_hien);
    IF @loi IS NOT NULL
      THROW 50021, @loi, 1;

    SET @ma_tham_so      = UPPER(TRIM(@ma_tham_so));
    SET @pham_vi_ap_dung = LOWER(TRIM(@pham_vi_ap_dung));

    IF @ma_tham_so IS NULL OR LEN(@ma_tham_so) = 0 OR @pham_vi_ap_dung IS NULL OR LEN(@pham_vi_ap_dung) = 0
      THROW 50033, N'FR37: Phải cho biết mã tham số và phạm vi áp dụng cần xóa.', 1;

    BEGIN TRANSACTION;

    IF NOT EXISTS (SELECT 1 FROM dbo.THAM_SO_HE_THONG WITH (UPDLOCK, HOLDLOCK)
                    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung)
      THROW 50033, N'FR37: Không tìm thấy tham số cần xóa (mã tham số + phạm vi áp dụng).', 1;

    IF @ma_tham_so IN ('SO_CUON_TOI_DA', 'SO_NGAY_MUON', 'SO_LAN_GIA_HAN_TOI_DA',
                        'MUC_PHAT_QUA_HAN', 'TY_LE_PHAT_MAT', 'NGUONG_NO_PHAT',
                        'SO_NGAY_GIU_CHO', 'SO_KHU_VUC_TOI_DA_MOI_CA', 'THOI_HAN_THE',
                        'GIO_BAT_DAU', 'GIO_KET_THUC')
      THROW 50033, N'BR33: Đây là tham số bắt buộc của nghiệp vụ lưu thông, chỉ được sửa giá trị, không được xóa.', 1;

    DELETE FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi_ap_dung;

    COMMIT TRANSACTION;

    SELECT N'Đã xóa tham số' AS ket_qua, @ma_tham_so AS ma_tham_so, @pham_vi_ap_dung AS pham_vi_ap_dung;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRANSACTION;
    THROW;
  END CATCH;
END
GO


-- ---------------------------------------------------------------------
-- sp_dang_ky_doc_gia: đăng ký độc giả mới + cấp thẻ đầu tiên
--   Đầu vào : thông tin cá nhân, đối tượng (@loai_doc_gia), mã định danh
--             (mssv / ma_giang_vien / ma_nhan_vien_khac), SĐT và địa chỉ (tùy chọn)
--   Đầu ra  : ma_nguoi_dung, so_the, ngay_cap, ngay_het_han, loai, the_hop_le
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_dang_ky_doc_gia
  @ma_nguoi_thuc_hien VARCHAR(10),
  @ho                 VARCHAR(50),
  @ten                VARCHAR(50),
  @email              VARCHAR(100),
  @ten_dang_nhap      VARCHAR(50),
  @mat_khau           VARCHAR(100),
  @loai_doc_gia       VARCHAR(20),     -- sinh viên | giảng viên | nhân viên khác
  @ma_dinh_danh       VARCHAR(20),     -- mssv | ma_giang_vien | ma_nhan_vien_khac
  @ten_dem            VARCHAR(50)  = NULL,
  @gioi_tinh          VARCHAR(20)  = NULL,
  @ngay_sinh          DATE         = NULL,
  @don_vi             VARCHAR(150) = NULL,  -- khoa | bo_mon | don_vi_cong_tac
  @lop                VARCHAR(30)  = NULL,  -- chỉ sinh viên
  @nien_khoa          VARCHAR(30)  = NULL,  -- chỉ sinh viên
  @hoc_vi             VARCHAR(20)  = NULL,  -- chỉ giảng viên
  @so_dien_thoai      VARCHAR(16) = NULL,
  @loai_dia_chi       VARCHAR(20) = 'thường trú',
  @so_nha             VARCHAR(20) = NULL,
  @duong              VARCHAR(100) = NULL,
  @phuong_xa          VARCHAR(100) = NULL,
  @tinh_thanh         VARCHAR(50) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;

  DECLARE @hom_nay DATE = CAST(GETDATE() AS DATE);
  DECLARE @ngay_het_han DATE;
  DECLARE @ma_nguoi_dung VARCHAR(10);
  DECLARE @so_the VARCHAR(20);
  DECLARE @so INT;

  BEGIN TRY
    SET @ho = TRIM(@ho);
    SET @ten = TRIM(@ten);
    SET @email = LOWER(TRIM(@email));
    SET @ten_dang_nhap = TRIM(@ten_dang_nhap);
    SET @loai_doc_gia = LOWER(TRIM(@loai_doc_gia));
    SET @ma_dinh_danh = TRIM(@ma_dinh_danh);

    SET @ten_dem = NULLIF(TRIM(@ten_dem), '');
    SET @gioi_tinh = NULLIF(LOWER(TRIM(@gioi_tinh)), '');
    SET @hoc_vi = NULLIF(LOWER(TRIM(@hoc_vi)), '');
    SET @so_dien_thoai = NULLIF(TRIM(@so_dien_thoai), '');

    SET @so_nha = NULLIF(TRIM(@so_nha), '');
    SET @duong = NULLIF(TRIM(@duong), '');
    SET @phuong_xa = NULLIF(TRIM(@phuong_xa), '');
    SET @tinh_thanh = NULLIF(TRIM(@tinh_thanh), '');

    -- Kiểm tra thông tin bat buoc
    IF ISNULL(@ho, '') = ''
      OR ISNULL(@ten, '') = ''
      OR ISNULL(@email, '') = ''
      OR ISNULL(@ten_dang_nhap, '') = ''
      OR ISNULL(@mat_khau, '') = ''
      OR ISNULL(@ma_dinh_danh, '') = ''
      THROW 50002, N'Thông tin bắt buộc không được trống', 1;

    IF @email NOT LIKE '_%@_%._%' OR @email LIKE '% %'
      THROW 50002, N'Email không hợp lệ', 1;

    IF @loai_doc_gia IS NULL OR @loai_doc_gia NOT IN ('sinh viên', 'giảng viên', 'nhân viên khác')
      THROW 50002, N'Loại độc giả không hợp lệ.', 1;

    IF @gioi_tinh NOT IN ('nam', 'nữ')
      THROW 50002, N'Giới tính không hợp lệ.', 1;

    IF @hoc_vi NOT IN ('cử nhân', 'kỹ sư', 'thạc sĩ', 'tiến sĩ')
      THROW 50002, N'Học vị không hợp lệ.', 1;

    IF @loai_dia_chi IS NULL OR @loai_dia_chi NOT IN ('thường trú', 'tạm trú')
      THROW 50002, N'Loại địa chỉ không hợp lệ.', 1;

    IF (@so_nha IS NOT NULL OR @duong IS NOT NULL OR @phuong_xa IS NOT NULL OR @tinh_thanh IS NOT NULL) AND (@so_nha IS NULL OR @duong IS NULL OR @phuong_xa IS NULL OR @tinh_thanh IS NULL)
      THROW 50002, N'Địa chỉ phải được nhập đầy đủ.', 1;

    IF @ngay_sinh >= @hom_nay
      THROW 50002, N'BR02: Ngày sinh phải trước ngày hiện tại', 1;

    -- Kiểm tra nhân viên thực hiện
    IF NOT EXISTS (
      SELECT 1
      FROM dbo.NHAN_VIEN nv
      JOIN dbo.NGUOI_DUNG nd ON nv.ma_nguoi_dung = nd.ma_nguoi_dung
      WHERE nv.ma_nguoi_dung = @ma_nguoi_thuc_hien AND nv.trang_thai_lam_viec = 'đang làm' AND nd.trang_thai_tai_khoan = 'hoạt động'
    )
      THROW 50021, N'BR21: Nhân viên không có quyền đăng ký độc giả.', 1;

    -- Tính ngày hết hạn thẻ
    SET @ngay_het_han = dbo.fn_ngay_het_han_the(NULL, @hom_nay);

    IF @ngay_het_han IS NULL
      THROW 50033, N'BR33: Chưa cấu hình thời hạn the', 1;

    BEGIN TRANSACTION;
    -- Kiểm tra trùng thông tin 
    IF EXISTS (
      SELECT 1 FROM dbo.NGUOI_DUNG WITH (UPDLOCK, HOLDLOCK)
      WHERE email = @email
    )
      THROW 50001, N'BR01: Email đã tồn tại', 1;

    IF EXISTS (
      SELECT 1 FROM dbo.NGUOI_DUNG WITH (UPDLOCK, HOLDLOCK)
      WHERE ten_dang_nhap = @ten_dang_nhap
    )
      THROW 50001, N'BR01: Tên đăng nhập đã tồn tại', 1;

    IF @loai_doc_gia = 'sinh viên' AND EXISTS (
      SELECT 1 FROM dbo.SINH_VIEN WITH (UPDLOCK, HOLDLOCK)
      WHERE mssv = @ma_dinh_danh
    )
      THROW 50001, N'BR01: MSSV đã tồn tại', 1;

    IF @loai_doc_gia = 'giảng viên' AND EXISTS (
      SELECT 1 FROM dbo.GIANG_VIEN WITH (UPDLOCK, HOLDLOCK)
      WHERE ma_giang_vien = @ma_dinh_danh
    )
      THROW 50001, N'BR01: Mã giảng viên đã tồn tại.', 1;

    IF @loai_doc_gia = 'nhân viên khác' AND EXISTS (
      SELECT 1 FROM dbo.NHAN_VIEN_KHAC WITH (UPDLOCK, HOLDLOCK)
      WHERE ma_nhan_vien_khac = @ma_dinh_danh
    )
      THROW 50001, N'BR01: Mã nhân viên khác đã tồn tại', 1;

    -- Sinh mã người dùng VD: ma_nguoi_dung: ND001
    SELECT @so = ISNULL(MAX(TRY_CAST(SUBSTRING(ma_nguoi_dung, 3, 8) AS INT)), 0) + 1
    FROM dbo.NGUOI_DUNG WITH (UPDLOCK, HOLDLOCK);

    SET @ma_nguoi_dung = 'ND' + FORMAT(@so, '000');

    -- Sinh số thẻ
    SELECT @so = ISNULL(MAX(TRY_CAST(SUBSTRING(so_the, 3, 8) AS INT)), 0) + 1
    FROM dbo.THE_THU_VIEN WITH (UPDLOCK, HOLDLOCK);

    SET @so_the = 'TH' + FORMAT(@so, '000');

    -- Thêm người dùng
    INSERT INTO dbo.NGUOI_DUNG (
      ma_nguoi_dung, ho, ten_dem, ten,
      gioi_tinh, ngay_sinh, email,
      ten_dang_nhap, mat_khau_ma_hoa,
      trang_thai_tai_khoan)
    VALUES (
      @ma_nguoi_dung, @ho, @ten_dem, @ten,
      @gioi_tinh, @ngay_sinh, @email,
      @ten_dang_nhap,
      LOWER(CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', @mat_khau), 2)),
      'hoạt động'
    );

    -- Thêm số điện thoại nếu có
    IF @so_dien_thoai IS NOT NULL
      INSERT INTO dbo.NGUOI_DUNG_SDT
        (ma_nguoi_dung, so_dien_thoai)
      VALUES
        (@ma_nguoi_dung, @so_dien_thoai);

    -- Thêm địa chỉ nếu có
    IF @so_nha IS NOT NULL
      INSERT INTO dbo.DIA_CHI_LIEN_HE (
        ma_nguoi_dung, loai_dia_chi,
        so_nha, duong, phuong_xa, tinh_thanh)
      VALUES (
        @ma_nguoi_dung, @loai_dia_chi,
        @so_nha, @duong, @phuong_xa, @tinh_thanh
      );

    -- thêm độc giả
    INSERT INTO dbo.DOC_GIA
      (ma_nguoi_dung, ngay_dang_ky)
    VALUES
      (@ma_nguoi_dung, @hom_nay);

    -- thêm đúng một lớp con 
    IF @loai_doc_gia = 'sinh viên'
      INSERT INTO dbo.SINH_VIEN
        (ma_nguoi_dung, mssv, khoa, lop, nien_khoa)
      VALUES
        (@ma_nguoi_dung, @ma_dinh_danh, @don_vi, @lop, @nien_khoa);

    ELSE IF @loai_doc_gia = 'giảng viên'
      INSERT INTO dbo.GIANG_VIEN
        (ma_nguoi_dung, ma_giang_vien, bo_mon, hoc_vi)
      VALUES
        (@ma_nguoi_dung, @ma_dinh_danh, @don_vi, @hoc_vi);

    ELSE
      INSERT INTO dbo.NHAN_VIEN_KHAC
        (ma_nguoi_dung, ma_nhan_vien_khac, don_vi_cong_tac)
      VALUES
        (@ma_nguoi_dung, @ma_dinh_danh, @don_vi);

    -- Cấp thẻ thư viện
    INSERT INTO dbo.THE_THU_VIEN
      (so_the, ngay_cap, ngay_het_han, trang_thai, ma_doc_gia)
    VALUES
      (@so_the, @hom_nay, @ngay_het_han, 'hoạt động', @ma_nguoi_dung);

    COMMIT TRANSACTION;

    -- Trả về kết quả
    SELECT
      @ma_nguoi_dung AS ma_nguoi_dung,
      @so_the AS so_the,
      @hom_nay AS ngay_cap,
      @ngay_het_han AS ngay_het_han,
      @loai_doc_gia AS loai,
      dbo.fn_the_hop_le(@ma_nguoi_dung) AS the_hop_le;

  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRANSACTION;

    THROW;
  END CATCH;
END
GO