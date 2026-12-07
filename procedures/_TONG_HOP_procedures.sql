-- ======================================================================
-- FILE TỔNG HỢP thư mục procedures/  (CHỈ ĐỂ TRA CỨU: Ctrl+F)
-- Bản chép lại từ các file gốc. Sửa code thì sửa ở file gốc.
-- F5 cả file sẽ KHÔNG chạy gì (SET NOEXEC ON). Muốn chạy một đoạn:
-- bôi đen đúng đoạn đó (gồm cả khối từ CREATE đến trước GO) rồi F5.
-- ======================================================================
SET NOEXEC ON;
GO

/* MỤC LỤC (số dòng trong file này, bấm Ctrl+G để nhảy tới)
  [A_nguoi_dung.sql]  dòng 49
      dòng 57     sp_them_tham_so
      dòng 135    sp_cap_nhat_tham_so
      dòng 199    sp_xoa_tham_so
      dòng 256    sp_dang_ky_doc_gia
  [B_tai_lieu.sql]  dòng 484
      dòng 619    sp_lap_phieu_nhap
      dòng 773    sp_them_tai_lieu
      dòng 972    sp_cap_nhat_ban_sao
  [C_muon_tra.sql]  dòng 1061
      dòng 1069   sp_c_kiem_tra_nhan_vien
      dòng 1093   sp_c_kiem_tra_doc_gia
      dòng 1155   sp_lap_phieu_muon
      dòng 1356   sp_ghi_nhan_tra
      dòng 1459   sp_gia_han
      dòng 1567   sp_bao_mat_hu_hong
      dòng 1700   sp_tim_lai_ban_sao
  [D_dat_truoc_phat.sql]  dòng 1824
      dòng 1826   sp_d_kiem_tra_nhan_vien
      dòng 1845   sp_dat_truoc
      dòng 1880   sp_phan_bo_ban_sao
      dòng 1923   sp_huy_dat_truoc
      dòng 1948   sp_lap_phieu_phat
      dòng 2004   sp_thu_phat
      dòng 2028   sp_huy_phieu_phat
      dòng 2051   sp_danh_gia
      dòng 2073   sp_d_huy_dat_truoc_he_thong
  [E_ca_truc_thong_ke.sql]  dòng 2112
      dòng 2150   sp_phan_cong
      dòng 2213   sp_tao_ca_truc
      dòng 2284   sp_het_han_giu_cho
*/


-- ######################################################################
-- ##### NGUỒN: procedures/A_nguoi_dung.sql
-- ######################################################################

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
      THROW 50021, @loi, 1;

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
GO

-- ######################################################################
-- ##### NGUỒN: procedures/B_tai_lieu.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: procedures/C_muon_tra.sql
-- ######################################################################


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
GO

-- ######################################################################
-- ##### NGUỒN: procedures/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO
CREATE OR ALTER PROCEDURE dbo.sp_d_kiem_tra_nhan_vien
@nv varchar(10)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
IF NOT EXISTS(SELECT 1 FROM NHAN_VIEN WHERE ma_nguoi_dung=@nv AND trang_thai_lam_viec='đang làm')
  THROW 50021,N'BR21: Nhân viên phải đang làm việc.',1;
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_dat_truoc
@dt varchar(10), @dg varchar(10), @tl varchar(10)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR05/10/13. Không xét hạn mức mượn BR06 khi đặt trước.
  IF NULLIF(TRIM(@dt),'') IS NULL THROW 50001,N'BR01: Thiếu mã đặt trước.',1;
  IF NOT EXISTS(SELECT 1 FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl AND loai_tai_lieu<>'e-book' AND trang_thai_phuc_vu='đang phục vụ')
  THROW 50013,N'BR13: Tài liệu không nhận đặt trước.',1;
  IF NOT EXISTS(SELECT 1 FROM NGUOI_DUNG n JOIN THE_THU_VIEN t ON t.ma_doc_gia=n.ma_nguoi_dung WHERE n.ma_nguoi_dung=@dg AND n.trang_thai_tai_khoan='hoạt động'
  AND t.trang_thai='hoạt động' AND CAST(GETDATE() AS date) BETWEEN t.ngay_cap AND t.ngay_het_han) THROW 50005,N'BR05: Kiểm tra thẻ và tài khoản.',1;
  DECLARE @nguong decimal(18,4)=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('NGUONG_NO_PHAT','tất cả'));
  IF @nguong IS NULL OR @nguong<0 THROW 50028,N'BR28: Kiểm tra ngưỡng nợ.',1;
  IF dbo.fn_tong_no_phat(@dg)>@nguong OR EXISTS(SELECT 1 FROM PHIEU_MUON m JOIN CHI_TIET_PHIEU_MUON c ON c.ma_phieu_muon=m.ma_phieu_muon
  WHERE m.ma_doc_gia=@dg AND c.ngay_tra_thuc_te IS NULL AND c.han_tra<CAST(GETDATE() AS date)) THROW 50010,N'BR10: Có sách quá hạn hoặc nợ vượt ngưỡng.',1;
  IF EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_doc_gia=@dg AND ma_tai_lieu=@tl AND trang_thai IN ('đang chờ','sẵn sàng nhận'))
  OR EXISTS(SELECT 1 FROM PHIEU_MUON m JOIN CHI_TIET_PHIEU_MUON c ON c.ma_phieu_muon=m.ma_phieu_muon WHERE m.ma_doc_gia=@dg AND c.ma_tai_lieu=@tl AND c.ngay_tra_thuc_te IS NULL)
  THROW 50013,N'BR13: Đang mượn hoặc đã đặt tài liệu.',1;
  IF EXISTS(SELECT 1 FROM BAN_SAO b JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND k.loai_khu_vuc='mượn về' AND b.tinh_trang='sẵn sàng')
  OR NOT EXISTS(SELECT 1 FROM BAN_SAO b JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND k.loai_khu_vuc='mượn về' AND b.tinh_trang IN ('đang mượn','đang giữ chỗ'))
  THROW 50013,N'BR13: Còn bản sẵn sàng hoặc không có bản lưu thông.',1;
  INSERT DAT_TRUOC(ma_dat_truoc,ma_doc_gia,ma_tai_lieu,ngay_dat) VALUES(@dt,@dg,@tl,GETDATE());
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_phan_bo_ban_sao
@tl varchar(10), @stt smallint, @luc datetime=NULL
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR12/14/30. Khóa từng tài liệu để hai quầy không cấp cùng một vị trí.
  DECLARE @pv varchar(20),@tt varchar(20),@khu varchar(20),@dt varchar(10),@dat datetime;
  SELECT @pv=trang_thai_phuc_vu FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl;
  SELECT @tt=b.tinh_trang,@khu=k.loai_khu_vuc FROM BAN_SAO b WITH(UPDLOCK,HOLDLOCK) JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND b.so_thu_tu_ban_sao=@stt;
  IF @tt IS NULL OR @tt NOT IN ('sẵn sàng','đang giữ chỗ') THROW 50012,N'BR12: Bản sao chưa sẵn sàng phân bổ.',1;
  IF EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_tai_lieu_giu_cho=@tl AND so_thu_tu_giu_cho=@stt AND trang_thai='sẵn sàng nhận')
  BEGIN
  IF @tt<>'đang giữ chỗ' THROW 50030,N'BR30: Trạng thái bản sao và giữ chỗ không khớp.',1;
  END
  ELSE
  BEGIN
  IF @tt='đang giữ chỗ' UPDATE BAN_SAO SET tinh_trang='sẵn sàng' WHERE ma_tai_lieu=@tl AND so_thu_tu_ban_sao=@stt;
  IF @khu='mượn về' AND @pv='đang phục vụ'
    SELECT TOP(1) @dt=ma_dat_truoc,@dat=ngay_dat FROM DAT_TRUOC WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl AND trang_thai='đang chờ' ORDER BY ngay_dat,ma_dat_truoc;
  IF @dt IS NOT NULL
  BEGIN
    DECLARE @ngay int=TRY_CONVERT(int,dbo.fn_lay_tham_so('SO_NGAY_GIU_CHO','tất cả'));
    IF @ngay IS NULL OR @ngay<=0 THROW 50028,N'BR28: Kiểm tra số ngày giữ chỗ.',1;
    SET @luc=COALESCE(@luc,GETDATE());
    IF @luc<@dat THROW 50030,N'BR30: Phân bổ trước ngày đặt.',1;
    UPDATE DAT_TRUOC SET trang_thai='sẵn sàng nhận',han_nhan=DATEADD(day,@ngay,@luc),ma_tai_lieu_giu_cho=@tl,so_thu_tu_giu_cho=@stt WHERE ma_dat_truoc=@dt;
    UPDATE BAN_SAO SET tinh_trang='đang giữ chỗ' WHERE ma_tai_lieu=@tl AND so_thu_tu_ban_sao=@stt;
  END;
  END;
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO


CREATE OR ALTER PROCEDURE dbo.sp_huy_dat_truoc
@dt varchar(10), @dg varchar(10)
AS
BEGINs
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR14: chủ yêu cầu hủy; nếu đã giữ bản, chuyển cho người kế tiếp.
  DECLARE @tl varchar(10),@lock varchar(10),@tt varchar(20),@stt smallint;
  SELECT @tl=ma_tai_lieu FROM DAT_TRUOC WHERE ma_dat_truoc=@dt;
  SELECT @lock=ma_tai_lieu FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl;
  SELECT @tt=trang_thai,@stt=so_thu_tu_giu_cho FROM DAT_TRUOC WITH(UPDLOCK,HOLDLOCK) WHERE ma_dat_truoc=@dt AND ma_doc_gia=@dg;
  IF @tt IS NULL OR @tt NOT IN ('đang chờ','sẵn sàng nhận') THROW 50014,N'BR14: Sai chủ yêu cầu hoặc yêu cầu đã kết thúc.',1;
  UPDATE DAT_TRUOC SET trang_thai='đã hủy' WHERE ma_dat_truoc=@dt;
  IF @tt='sẵn sàng nhận' EXEC dbo.sp_phan_bo_ban_sao @tl,@stt;
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_lap_phieu_phat
@pp varchar(10), @pm varchar(10), @stt smallint, @loai varchar(20), @muc_hu_hong decimal(12,0), @nv varchar(10)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- FR18. BR15/16/27/29/33/34. Bên gọi ghi nhận trả trước, trong cùng giao dịch.
  EXEC dbo.sp_d_kiem_tra_nhan_vien @nv;
  DECLARE @dg varchar(10),@gia decimal(12,0),@han date,@tra date,@tt varchar(20);
  SELECT @dg=m.ma_doc_gia,@gia=t.gia_bia,@han=c.han_tra,@tra=c.ngay_tra_thuc_te,@tt=c.tinh_trang_khi_tra
  FROM CHI_TIET_PHIEU_MUON c WITH(UPDLOCK,HOLDLOCK) JOIN PHIEU_MUON m ON m.ma_phieu_muon=c.ma_phieu_muon
  JOIN TAI_LIEU t ON t.ma_tai_lieu=c.ma_tai_lieu WHERE c.ma_phieu_muon=@pm AND c.stt=@stt;
  IF @dg IS NULL OR NULLIF(TRIM(@pp),'') IS NULL THROW 50001,N'BR01: Kiểm tra mã phiếu và dòng mượn.',1;
  IF @dg=@nv THROW 50034,N'BR34: Không tự xử lý phạt của mình.',1;
  IF @tra IS NULL THROW 50029,N'BR29: Chưa trả hoặc báo mất, chỉ tính phạt tạm.',1;
  IF @gia IS NULL THROW 50030,N'BR30: Thiếu giá bìa.',1;
  IF @loai IS NULL OR @loai NOT IN ('quá hạn','hư hỏng','mất') THROW 50001,N'BR01: Loại phạt không hợp lệ.',1;
  IF EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND loai_phat=@loai)
  THROW 50027,N'BR27: Dòng mượn đã có phiếu cùng loại.',1;
  DECLARE @ngay decimal(18,4)=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('MUC_PHAT_QUA_HAN','tất cả')),
          @ty_le decimal(18,4)=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('TY_LE_PHAT_MAT','tất cả'));
  IF @ngay IS NULL OR @ngay<=0 OR @ty_le IS NULL OR @ty_le<100 THROW 50028,N'BR28: Kiểm tra tham số phạt.',1;
  DECLARE @tran decimal(18,0)=ROUND(@gia*@ty_le/100,0), @tre decimal(18,0), @tien decimal(18,0);
  SET @tre=CASE WHEN @tra<=@han THEN 0 WHEN DATEDIFF(day,@han,@tra)*@ngay>@gia THEN @gia ELSE DATEDIFF(day,@han,@tra)*@ngay END;
  IF (@loai='mất' AND @tt<>'mất') OR (@loai<>'mất' AND @tt='mất') OR EXISTS(SELECT 1 FROM PHIEU_PHAT
  WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND trang_thai<>'đã hủy'
  AND ((@loai='mất' AND loai_phat<>'mất') OR (@loai<>'mất' AND loai_phat='mất')))
  THROW 50027,N'BR27: Phạt mất không đi kèm phạt khác.',1;
  IF @loai='mất' SET @tien=@tran;
  ELSE IF @loai='quá hạn'
  BEGIN
  IF @tre<=0 THROW 50015,N'BR15: Không phát sinh quá hạn.',1;
  IF EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND loai_phat='hư hỏng' AND trang_thai<>'đã hủy' AND so_tien+@tre>@tran)
    THROW 50016,N'BR16: Tổng phạt vượt trần.',1;
  SET @tien=@tre;
  END
  ELSE
  BEGIN
  IF @tt<>'hư hỏng' OR @muc_hu_hong IS NULL OR @muc_hu_hong<0 THROW 50016,N'BR16: Kiểm tra mức và tình trạng hư hỏng.',1;
  DECLARE @da_lap decimal(18,0)=(SELECT SUM(so_tien) FROM PHIEU_PHAT WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND loai_phat='quá hạn' AND trang_thai<>'đã hủy');
  IF @tre>0 AND @da_lap IS NULL THROW 50016,N'BR16: Lập phiếu quá hạn trước phiếu hư hỏng.',1;
  SELECT @tien=MIN(v) FROM (VALUES (@muc_hu_hong),(@gia),(@tran-COALESCE(@da_lap,0))) x(v);
  IF @tien<0 THROW 50016,N'BR16: Tổng phạt vượt trần.',1;
  END;
  INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet) VALUES(@pp,@loai,@tien,GETDATE(),@pm,@stt);
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_thu_phat
@pp varchar(10), @nv varchar(10), @pt varchar(20)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
EXEC dbo.sp_d_kiem_tra_nhan_vien @nv;
  DECLARE @tt varchar(20),@dg varchar(10);
  SELECT @tt=p.trang_thai,@dg=m.ma_doc_gia FROM PHIEU_PHAT p WITH(UPDLOCK,HOLDLOCK) JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon WHERE p.ma_phieu_phat=@pp;
  IF @dg=@nv THROW 50034,N'BR34: Không tự xử lý phiếu của mình.',1;
  IF @tt IS NULL OR @tt<>'chưa thu' THROW 50017,N'BR17: Chỉ thu phiếu chưa thu.',1;
  IF @pt IS NULL OR @pt NOT IN ('tiền mặt','chuyển khoản') THROW 50030,N'BR30: Kiểm tra phương thức thu.',1;
  UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=GETDATE(),phuong_thuc_thu=@pt,ma_nv_thu=@nv WHERE ma_phieu_phat=@pp;
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_huy_phieu_phat
@pp varchar(10), @nv varchar(10), @ly_do varchar(255)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
EXEC dbo.sp_d_kiem_tra_nhan_vien @nv;
  DECLARE @tt varchar(20),@dg varchar(10);
  SELECT @tt=p.trang_thai,@dg=m.ma_doc_gia FROM PHIEU_PHAT p WITH(UPDLOCK,HOLDLOCK) JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon WHERE p.ma_phieu_phat=@pp;
  IF @dg=@nv THROW 50034,N'BR34: Không tự xử lý phiếu của mình.',1;
  IF @tt IS NULL OR @tt<>'chưa thu' OR NULLIF(TRIM(@ly_do),'') IS NULL THROW 50035,N'BR35: Chỉ hủy phiếu chưa thu, cần lý do.',1;
  UPDATE PHIEU_PHAT SET trang_thai='đã hủy',ly_do_huy=TRIM(@ly_do) WHERE ma_phieu_phat=@pp;
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_danh_gia
@dg varchar(10), @tl varchar(10), @sao tinyint, @binh_luan varchar(max)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR18/26. Trigger kiểm tra lịch sử cả khi INSERT trực tiếp.
  IF @sao IS NULL OR @sao NOT BETWEEN 1 AND 5 THROW 50002,N'BR02: Chọn từ 1 đến 5 sao.',1;
  IF NOT EXISTS(SELECT 1 FROM TAI_LIEU WHERE ma_tai_lieu=@tl AND loai_tai_lieu<>'e-book') THROW 50026,N'BR26: Tài liệu không phù hợp.',1;
  UPDATE DANH_GIA WITH(UPDLOCK,HOLDLOCK) SET so_sao=@sao,binh_luan=@binh_luan,ngay_danh_gia=GETDATE() WHERE ma_doc_gia=@dg AND ma_tai_lieu=@tl;
  IF @@ROWCOUNT=0 INSERT DANH_GIA(ma_doc_gia,ma_tai_lieu,so_sao,binh_luan,ngay_danh_gia) VALUES(@dg,@tl,@sao,@binh_luan,GETDATE());
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_d_huy_dat_truoc_he_thong
@dg varchar(10)=NULL, @tl varchar(10)=NULL
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR14. Hook A/B gọi sau khi khóa tài khoản hoặc ngừng lưu thông.
  IF (@dg IS NULL AND @tl IS NULL) OR (@dg IS NOT NULL AND @tl IS NOT NULL) THROW 50014,N'BR14: Chọn đúng một bộ lọc.',1;
  IF @dg IS NOT NULL AND NOT EXISTS(SELECT 1 FROM NGUOI_DUNG WITH(UPDLOCK,HOLDLOCK) WHERE ma_nguoi_dung=@dg AND trang_thai_tai_khoan='khóa') THROW 50014,N'BR14: Tài khoản còn hoạt động.',1;
  IF @tl IS NOT NULL AND EXISTS(SELECT 1 FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl AND trang_thai_phuc_vu='đang phục vụ')
  AND EXISTS(SELECT 1 FROM BAN_SAO b JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND k.loai_khu_vuc='mượn về' AND b.tinh_trang IN ('sẵn sàng','đang mượn','đang giữ chỗ'))
  THROW 50014,N'BR14: Tài liệu còn lưu thông.',1;
  DECLARE @copies table(tl varchar(10),stt smallint);
  UPDATE DAT_TRUOC SET trang_thai='đã hủy' OUTPUT deleted.ma_tai_lieu,deleted.so_thu_tu_giu_cho INTO @copies
  WHERE trang_thai IN ('đang chờ','sẵn sàng nhận') AND (@dg IS NULL OR ma_doc_gia=@dg) AND (@tl IS NULL OR ma_tai_lieu=@tl);
  DECLARE @title varchar(10),@stt smallint;
  WHILE EXISTS(SELECT 1 FROM @copies WHERE stt IS NOT NULL)
  BEGIN
  SELECT TOP(1) @title=tl,@stt=stt FROM @copies WHERE stt IS NOT NULL ORDER BY tl,stt;
  IF EXISTS(SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu=@title AND so_thu_tu_ban_sao=@stt AND tinh_trang IN ('sẵn sàng','đang giữ chỗ')) EXEC dbo.sp_phan_bo_ban_sao @title,@stt;
  DELETE FROM @copies WHERE tl=@title AND stt=@stt;
  END;
  IF @own=1 COMMIT;
END TRY
BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
END CATCH;
END
GO
GO

-- ######################################################################
-- ##### NGUỒN: procedures/E_ca_truc_thong_ke.sql
-- ######################################################################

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
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
