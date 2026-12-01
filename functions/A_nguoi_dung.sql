USE libms;
GO

-- ---------------------------------------------------------------------
-- fn_lay_tham_so: đọc một tham số hệ thống dưới dạng chuỗi.
--   Đầu vào : @ma_tham_so (ví dụ 'SO_NGAY_MUON'),
--             @pham_vi ('sinh_vien','giang_vien','nhan_vien_khac',
--                       'ca_sang','ca_chieu','ca_toi','tat_ca')
--   Đầu ra  : gia_tri (VARCHAR); ('SO_NGAY_MUON','sinh_vien') -> '14'
--   Quy tắc : tìm đúng phạm vi trước; không có thì dùng phạm vi 'tat_ca'.
--             Không có cả hai thì trả NULL (thủ tục gọi hàm phải kiểm tra
--             NULL rồi THROW BR33, không tính tiếp với giá trị rỗng).
--   BR liên quan: BR33 (áp dụng cấu hình hiện hành tại thời điểm giao dịch;
--             nơi gọi hàm phải LƯU kết quả vào han_tra, so_tien...),
--             BR06, BR07, BR10, BR11, BR14, BR15, BR16, BR20, BR28.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_lay_tham_so
(
  @ma_tham_so VARCHAR(30),
  @pham_vi VARCHAR(20)
)
RETURNS VARCHAR(20)
AS 
BEGIN
  DECLARE @gia_tri VARCHAR(20)

  SELECT @gia_tri = gia_tri
  FROM dbo.THAM_SO_HE_THONG
  WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = @pham_vi

  IF @gia_tri IS NULL
    SELECT @gia_tri = gia_tri
    FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = 'tat_ca'

  RETURN @gia_tri
END
GO

-- ---------------------------------------------------------------------
-- fn_lay_tham_so_so: bản trả số của fn_lay_tham_so.
--   Dùng cho tham số kiểu số (hạn mức, số ngày, mức phạt, ngưỡng nợ...).
--   Trả NULL nếu không có tham số HOẶC giá trị không phải số
--   (ví dụ GIO_BAT_DAU = '07:00' không đổi được sang số).
--   BR liên quan: như fn_lay_tham_so.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_lay_tham_so_so
(
    @ma_tham_so VARCHAR(30),
    @pham_vi    VARCHAR(20)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    RETURN TRY_CAST(dbo.fn_lay_tham_so(@ma_tham_so, @pham_vi) AS DECIMAL(12,2));
END
GO

-- ---------------------------------------------------------------------
-- fn_tuoi: tuổi của người dùng tính từ ngay_sinh đến hôm nay (BR25).
--   Thuộc tính dẫn xuất /tuoi, không lưu cột.
--   DATEDIFF(YEAR) trong SQL Server chỉ đếm số lần qua mốc 1/1, KHÔNG xét
--   sinh nhật, nên phải trừ 1 nếu năm nay chưa tới sinh nhật.
--   Trả NULL nếu không có ngay_sinh hoặc người dùng không tồn tại.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_tuoi (@ma_nguoi_dung VARCHAR(10))
RETURNS INT
AS
BEGIN
  DECLARE @ngay_sinh DATE;
  DECLARE @tuoi INT;

  SELECT @ngay_sinh = ngay_sinh
  FROM dbo.NGUOI_DUNG
  WHERE ma_nguoi_dung = @ma_nguoi_dung;

  SET @tuoi = YEAR(GETDATE()) - YEAR(@ngay_sinh);

  IF DATEADD(YEAR, @tuoi, @ngay_sinh) > CAST(GETDATE() as DATE)
    SET @tuoi = @tuoi - 1;

  RETURN @tuoi
END
GO

-- ---------------------------------------------------------------------
-- fn_tham_nien: số năm làm việc của nhân viên, tính từ ngay_vao_lam (BR25).
--   Cách trừ sinh nhật giống fn_tuoi (tính theo ngày kỷ niệm vào làm).
--   Lược đồ không có ngày nghỉ việc nên vẫn tính đến hôm nay; nơi hiển thị
--   nên kèm trang_thai_lam_viec. Trả NULL nếu mã không phải nhân viên.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_tham_nien (@ma_nguoi_dung VARCHAR(10))
RETURNS INT
AS
BEGIN
  DECLARE @ngay_vao_lam DATE;
  DECLARE @tham_nien INT;

  SELECT @ngay_vao_lam = ngay_vao_lam
  FROM dbo.NHAN_VIEN
  WHERE ma_nguoi_dung = @ma_nguoi_dung;

  SET @tham_nien = YEAR(GETDATE()) - YEAR(@ngay_vao_lam)

  IF DATEADD(YEAR, @tham_nien, @ngay_vao_lam) > CAST(GETDATE() AS DATE)
    SET @tham_nien = @tham_nien - 1;

  RETURN @tham_nien;
END
GO

-- ---------------------------------------------------------------------
-- fn_kiem_tra_tham_so: kiểm tra một cặp (mã, phạm vi, giá trị) có hợp lệ
--   để thêm/sửa vào THAM_SO_HE_THONG không (FR37, M11).
--   Đầu ra : NULL nếu hợp lệ; ngược lại là câu báo lỗi để thủ tục THROW.
--   Vì sao viết thành hàm: sp_them_tham_so và sp_cap_nhat_tham_so dùng
--   chung một bộ luật, sửa một chỗ; hàm không THROW được nên trả chuỗi lỗi.
--   Các luật (đối chiếu với CHECK trong schema/A_nguoi_dung.sql):
--     1. Mã, phạm vi, giá trị không rỗng; phạm vi thuộc 7 giá trị cho phép.
--     2. GIO_BAT_DAU / GIO_KET_THUC: chỉ dùng phạm vi ca_*, giá trị dạng
--        HH:MM hợp lệ, giờ kết thúc phải sau giờ bắt đầu của cùng ca.
--     3. Tham số khác: không dùng phạm vi ca_*; giá trị là số không âm.
--     4. Mã bắt đầu bằng SO_ và THOI_HAN_THE phải là số nguyên.
--     5. TY_LE_PHAT_MAT >= 100 (phạt mất tối thiểu bằng giá bìa; BR16, BR28).
--   Luật 2 và 3 (chia phạm vi ca_* cho giờ trực) suy ra từ dữ liệu mẫu,
--   nhóm cần xác nhận lại với đặc tả.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_kiem_tra_tham_so
(
  @ma_tham_so VARCHAR(30),
  @pham_vi    VARCHAR(20),
  @gia_tri    VARCHAR(20)
)
RETURNS NVARCHAR(200)
AS
BEGIN
  IF @ma_tham_so IS NULL OR LEN(@ma_tham_so) = 0
    RETURN N'FR37: Mã tham số không được trống.';
  IF @pham_vi IS NULL OR @pham_vi NOT IN
    ('sinh_vien','giang_vien','nhan_vien_khac','ca_sang','ca_chieu','ca_toi','tat_ca')
    RETURN N'FR37: Phạm vi áp dụng không hợp lệ (sinh_vien, giang_vien, nhan_vien_khac, ca_sang, ca_chieu, ca_toi, tat_ca).';
  IF @gia_tri IS NULL OR LEN(@gia_tri) = 0
    RETURN N'FR37: Giá trị không được trống.';

  IF @ma_tham_so IN ('GIO_BAT_DAU', 'GIO_KET_THUC')
  BEGIN
    IF @pham_vi NOT LIKE 'ca[_]%'
      RETURN N'FR37: GIO_BAT_DAU và GIO_KET_THUC chỉ áp dụng cho phạm vi ca_sang, ca_chieu, ca_toi.';
    
    DECLARE @gio_moi TIME;
    DECLARE @gio_bat_dau TIME;
    DECLARE @gio_ket_thuc TIME;

    SET @gio_moi = TRY_CAST(@gia_tri as TIME);

    IF @gia_tri NOT LIKE '[0-2][0-9]:[0-5][0-9]' OR @gio_moi IS NULL
      RETURN N'FR37: Giờ phải có dạng HH:MM hợp lệ (ví dụ 07:00).';

    -- gio bat dau hien tai
    SELECT  @gio_bat_dau = TRY_CAST(gia_tri as TIME)
    FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = 'GIO_BAT_DAU' AND pham_vi_ap_dung = @pham_vi;

    -- gio ket thuc hien tai
    SELECT @gio_ket_thuc = TRY_CAST(gia_tri as TIME)
    FROM DBO.THAM_SO_HE_THONG
    WHERE ma_tham_so = 'GIO_KET_THUC' AND pham_vi_ap_dung = @pham_vi;

    IF @ma_tham_so = 'GIO_BAT_DAU' AND @gio_moi >= @gio_ket_thuc
      RETURN N'FR37: Giờ bắt đầu phải trước giờ kết thúc của cùng ca.';

    IF @ma_tham_so = 'GIO_KET_THUC' AND @gio_moi <= @gio_bat_dau
      RETURN N'FR37: Giờ kết thúc phải sau giờ bắt đầu của cùng ca.';
  END
  ELSE
  BEGIN
    IF @pham_vi LIKE 'ca[_]%'
      RETURN N'FR37: Phạm vi ca_* chỉ dành cho GIO_BAT_DAU và GIO_KET_THUC.';

    IF @gia_tri LIKE '%[^0-9.]%' OR @gia_tri LIKE '%.%.%' OR LEFT(@gia_tri, 1) = '.' OR RIGHT(@gia_tri, 1) = '.'
      RETURN N'FR37: Giá trị phải là số không âm (chỉ gồm chữ số và tối đa một dấu chấm).';

    IF (@ma_tham_so LIKE 'SO[_]%' OR @ma_tham_so = 'THOI_HAN_THE')
      AND @gia_tri LIKE '%.%'
      RETURN N'FR37: Tham số đếm phải là số nguyên.';

    IF @ma_tham_so = 'TY_LE_PHAT_MAT' AND TRY_CAST(@gia_tri AS DECIMAL(12,2)) < 100
      RETURN N'BR16/BR28: TY_LE_PHAT_MAT tối thiểu 100%.';
  END

  RETURN NULL;   
END
GO

-- ---------------------------------------------------------------------
-- fn_loai_doc_gia: cho biết độc giả thuộc lớp con nào
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_loai_doc_gia (@ma_doc_gia VARCHAR(10))
RETURNS VARCHAR(20)
AS
BEGIN
  RETURN CASE
    WHEN EXISTS (SELECT 1 FROM dbo.SINH_VIEN      WHERE ma_nguoi_dung = @ma_doc_gia) THEN 'sinh_vien'
    WHEN EXISTS (SELECT 1 FROM dbo.GIANG_VIEN     WHERE ma_nguoi_dung = @ma_doc_gia) THEN 'giang_vien'
    WHEN EXISTS (SELECT 1 FROM dbo.NHAN_VIEN_KHAC WHERE ma_nguoi_dung = @ma_doc_gia) THEN 'nhan_vien_khac'
    ELSE NULL
  END;
END
GO


-- ---------------------------------------------------------------------
-- fn_the_hop_le: check dieu kien hop le cua the doc gia. Trả 1 nếu ĐỦ cả ba điều kiện (BR05):
--     - thẻ ở trạng thái hoạt động (không khóa, không báo mất)
--     - hôm nay nằm trong [ngay_cap, ngay_het_han]
--     - tài khoản không bị khóa
--   Trả 0 nếu thiếu một điều kiện hoặc không có thẻ.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_the_hop_le (@ma_doc_gia VARCHAR(10))
RETURNS BIT
AS
BEGIN
  RETURN CASE WHEN EXISTS (
    SELECT 1
    FROM dbo.THE_THU_VIEN t
    JOIN dbo.NGUOI_DUNG n ON n.ma_nguoi_dung = t.ma_doc_gia
    WHERE t.ma_doc_gia = @ma_doc_gia
      AND t.trang_thai = 'hoat_dong'
      AND n.trang_thai_tai_khoan = 'hoat_dong'
      AND CAST(GETDATE() AS DATE) BETWEEN t.ngay_cap AND t.ngay_het_han
  ) THEN 1 ELSE 0 END;
END
GO

-- ---------------------------------------------------------------------
-- fn_ngay_het_han_the: tính ngày hết hạn thẻ 
--   @ngay_het_han_cu : NULL khi cấp thẻ mới; ngày hết hạn hiện tại khi gia hạn.
--   @ngay_ap_dung    : ngày cấp hoặc ngày gia hạn.
--     - thẻ còn hạn: cộng nối tiếp từ ngày hết hạn cũ
--     - thẻ đã hết hạn: tính từ ngày gia hạn, không cộng lùi về quá khứ
--   Kết quả = mốc + THOI_HAN_THE tháng.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_ngay_het_han_the
(
  @ngay_het_han_cu DATE,
  @ngay_ap_dung    DATE
)
RETURNS DATE
AS
BEGIN
  DECLARE @so_thang DECIMAL(12,2) = dbo.fn_lay_tham_so_so('THOI_HAN_THE', 'tat_ca');
  IF @so_thang IS NULL OR @ngay_ap_dung IS NULL
    RETURN NULL;

  DECLARE @moc DATE =
    CASE WHEN @ngay_het_han_cu IS NULL OR @ngay_het_han_cu < @ngay_ap_dung
      THEN @ngay_ap_dung ELSE @ngay_het_han_cu END;

  RETURN DATEADD(MONTH, CAST(@so_thang AS INT), @moc);
END
GO
-- ---------------------------------------------------------------------
-- Chạy thử (kết quả mong đợi với seed/A_nguoi_dung.sql)
-- ---------------------------------------------------------------------
-- SELECT dbo.fn_lay_tham_so('SO_NGAY_MUON', 'sinh_vien');      -- '14'
-- SELECT dbo.fn_lay_tham_so('SO_NGAY_MUON', 'giang_vien');     -- '30'
-- SELECT dbo.fn_lay_tham_so('MUC_PHAT_QUA_HAN', 'sinh_vien');  -- '2000' (lùi về 'tat_ca')
-- SELECT dbo.fn_lay_tham_so_so('NGUONG_NO_PHAT', 'tat_ca') + 1;-- 50001.00
-- SELECT dbo.fn_lay_tham_so('GIO_BAT_DAU', 'ca_chieu');        -- '12:30'
-- SELECT dbo.fn_lay_tham_so('KHONG_CO', 'tat_ca');             -- NULL
-- SELECT dbo.fn_tuoi('ND011');                                 -- 22 (sinh 2004-08-09)
-- SELECT dbo.fn_tham_nien('ND001');                            -- 8 (vào làm 2018-08-15)
-- SELECT dbo.fn_tham_nien('ND011');                            -- NULL (không phải nhân viên)
-- SELECT dbo.fn_kiem_tra_tham_so('TY_LE_PHAT_MAT','tat_ca','90'); -- câu lỗi BR16/BR28
-- SELECT dbo.fn_kiem_tra_tham_so('SO_NGAY_MUON','sinh_vien','14');-- NULL (hợp lệ)
