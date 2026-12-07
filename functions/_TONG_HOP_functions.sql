SET NOEXEC ON;
GO


-- ######################################################################
-- ##### NGUỒN: functions/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO

-- ---------------------------------------------------------------------
-- fn_lay_tham_so: đọc một tham số hệ thống dưới dạng chuỗi.
--   Đầu vào : @ma_tham_so (ví dụ 'SO_NGAY_MUON'),
--             @pham_vi ('sinh viên','giảng viên','nhân viên khác',
--                       'ca sáng','ca chiều','ca tối','tất cả')
--   Đầu ra  : gia_tri (VARCHAR); ('SO_NGAY_MUON','sinh viên') -> '14'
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
    WHERE ma_tham_so = @ma_tham_so AND pham_vi_ap_dung = 'tất cả'

  RETURN @gia_tri
END
GO

-- ---------------------------------------------------------------------
-- fn_lay_tham_so_so: bản trả số của fn_lay_tham_so.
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
-- fn_tuoi: tuổi của người dùng tính từ ngay_sinh đến hôm nay 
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
    ('sinh viên','giảng viên','nhân viên khác','ca sáng','ca chiều','ca tối','tất cả')
    RETURN N'FR37: Phạm vi áp dụng không hợp lệ (sinh viên, giảng viên, nhân viên khác, ca sáng, ca chiều, ca tối, tất cả).';
  IF @gia_tri IS NULL OR LEN(@gia_tri) = 0
    RETURN N'FR37: Giá trị không được trống.';

  IF @ma_tham_so IN ('GIO_BAT_DAU', 'GIO_KET_THUC')
  BEGIN
    IF @pham_vi NOT IN ('ca sáng', 'ca chiều', 'ca tối')
      RETURN N'FR37: GIO_BAT_DAU và GIO_KET_THUC chỉ áp dụng cho phạm vi ca sáng, ca chiều, ca tối.';

    DECLARE @gio_moi TIME;
    DECLARE @gio_bat_dau TIME;
    DECLARE @gio_ket_thuc TIME;

    SET @gio_moi = TRY_CAST(@gia_tri AS TIME);

    IF @gia_tri NOT LIKE '[0-2][0-9]:[0-5][0-9]' OR @gio_moi IS NULL
      RETURN N'FR37: Giờ phải có dạng HH:MM hợp lệ (ví dụ 07:00).';

    -- giờ bắt đầu hiện tại của ca
    SELECT @gio_bat_dau = TRY_CAST(gia_tri AS TIME)
    FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = 'GIO_BAT_DAU' AND pham_vi_ap_dung = @pham_vi;

    -- giờ kết thúc hiện tại của ca
    SELECT @gio_ket_thuc = TRY_CAST(gia_tri AS TIME)
    FROM dbo.THAM_SO_HE_THONG
    WHERE ma_tham_so = 'GIO_KET_THUC' AND pham_vi_ap_dung = @pham_vi;

    IF @ma_tham_so = 'GIO_BAT_DAU' AND @gio_moi >= @gio_ket_thuc
      RETURN N'FR37: Giờ bắt đầu phải trước giờ kết thúc của cùng ca.';

    IF @ma_tham_so = 'GIO_KET_THUC' AND @gio_moi <= @gio_bat_dau
      RETURN N'FR37: Giờ kết thúc phải sau giờ bắt đầu của cùng ca.';
  END
  ELSE
  BEGIN
    IF @pham_vi IN ('ca sáng', 'ca chiều', 'ca tối')
      RETURN N'FR37: Phạm vi ca sáng/chiều/tối chỉ dành cho GIO_BAT_DAU và GIO_KET_THUC.';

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
    WHEN EXISTS (SELECT 1 FROM dbo.SINH_VIEN      WHERE ma_nguoi_dung = @ma_doc_gia) THEN 'sinh viên'
    WHEN EXISTS (SELECT 1 FROM dbo.GIANG_VIEN     WHERE ma_nguoi_dung = @ma_doc_gia) THEN 'giảng viên'
    WHEN EXISTS (SELECT 1 FROM dbo.NHAN_VIEN_KHAC WHERE ma_nguoi_dung = @ma_doc_gia) THEN 'nhân viên khác'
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
      AND t.trang_thai = 'hoạt động'
      AND n.trang_thai_tai_khoan = 'hoạt động'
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
  DECLARE @so_thang DECIMAL(12,2) = dbo.fn_lay_tham_so_so('THOI_HAN_THE', 'tất cả');
  IF @so_thang IS NULL OR @ngay_ap_dung IS NULL
    RETURN NULL;

  DECLARE @moc DATE =
    CASE WHEN @ngay_het_han_cu IS NULL OR @ngay_het_han_cu < @ngay_ap_dung
      THEN @ngay_ap_dung ELSE @ngay_het_han_cu END;

  RETURN DATEADD(MONTH, CAST(@so_thang AS INT), @moc);
END
GO

CREATE OR ALTER FUNCTION dbo.fn_kiem_tra_quan_tri (@ma_nv VARCHAR(10))
RETURNS NVARCHAR(200)
AS
BEGIN
  DECLARE @chuc_vu    NVARCHAR(30);
  DECLARE @trang_thai NVARCHAR(30);
  DECLARE @tai_khoan  NVARCHAR(30);

  SET @ma_nv = TRIM(@ma_nv);

  IF @ma_nv IS NULL OR LEN(@ma_nv) = 0
    RETURN N'Phải cho biết nhân viên thực hiện cấu hình.';

  SELECT @chuc_vu = nv.chuc_vu, @trang_thai = nv.trang_thai_lam_viec, @tai_khoan = nd.trang_thai_tai_khoan
  FROM dbo.NHAN_VIEN nv
  JOIN dbo.NGUOI_DUNG nd ON nd.ma_nguoi_dung = nv.ma_nguoi_dung
  WHERE nv.ma_nguoi_dung = @ma_nv;

  IF @chuc_vu IS NULL
    RETURN N'Không tìm thấy nhân viên thực hiện.';

  IF @trang_thai <> N'đang làm'
    RETURN N'Nhân viên đã nghỉ việc, không được cấu hình hệ thống.';

  IF @tai_khoan <> N'hoạt động'
    RETURN N'Tài khoản của nhân viên đã bị khóa, không được cấu hình hệ thống.';

  IF @chuc_vu <> N'quản trị viên'
    RETURN N'Chỉ quản trị viên mới được cấu hình tham số hệ thống (FR37).';

  RETURN NULL;
END
GO
GO

-- ######################################################################
-- ##### NGUỒN: functions/B_tai_lieu.sql
-- ######################################################################

-- =====================================================================
-- LibMS | functions/B_tai_lieu.sql
-- Mảng B: Tài liệu, bản sao, nhập kho
-- Người phụ trách: Châu Mạnh Phát
-- Nội dung: Hàm: tính thuộc tính dẫn xuất và giá trị dùng lại.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] fn_ma_vach(ma_tai_lieu, so_thu_tu_ban_sao)   -- /ma_vach, BR25
--   [ ] fn_so_ban_sao_con_lai(ma_tai_lieu)           -- /so_ban_sao_con_lai, không áp dụng e-book
--   [ ] fn_tong_tien_phieu_nhap(ma_phieu_nhap)       -- /tong_tien
GO

-- ######################################################################
-- ##### NGUỒN: functions/C_muon_tra.sql
-- ######################################################################

USE libms;
GO

-- ---------------------------------------------------------------------
-- 1. fn_so_ngay_qua_han(@ma_phieu_muon, @stt)
--    Thuộc tính dẫn xuất /so_ngay_qua_han (BR25, BR27).
--    Nếu đã trả: tính DATEDIFF(DAY, han_tra, ngay_tra_thuc_te).
--    Nếu chưa trả: tính DATEDIFF(DAY, han_tra, CAST(GETDATE() AS DATE)).
--    Trả 0 nếu chưa quá hạn; trả NULL nếu không tìm thấy dòng mượn.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_so_ngay_qua_han (
    @ma_phieu_muon  VARCHAR(10),
    @stt            SMALLINT
)
RETURNS INT
AS
BEGIN
    DECLARE @han_tra DATE;
    DECLARE @ngay_moc DATE;
    DECLARE @so_ngay INT;

    SELECT
        @han_tra  = han_tra,
        @ngay_moc = ISNULL(ngay_tra_thuc_te, CAST(GETDATE() AS DATE))
    FROM CHI_TIET_PHIEU_MUON
    WHERE ma_phieu_muon = @ma_phieu_muon
      AND stt = @stt;

    IF @han_tra IS NULL
        RETURN NULL;

    SET @so_ngay = DATEDIFF(DAY, @han_tra, @ngay_moc);
    RETURN CASE WHEN @so_ngay > 0 THEN @so_ngay ELSE 0 END;
END;
GO

-- ---------------------------------------------------------------------
-- 2. fn_so_sach_dang_muon(@ma_doc_gia)
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_so_sach_dang_muon (
    @ma_doc_gia VARCHAR(10)
)
RETURNS INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM DOC_GIA WHERE ma_nguoi_dung = @ma_doc_gia)
        RETURN NULL;

    RETURN (
        SELECT COUNT(*)
        FROM CHI_TIET_PHIEU_MUON ct
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        WHERE pm.ma_doc_gia = @ma_doc_gia
          AND ct.ngay_tra_thuc_te IS NULL
    );
END;
GO

-- ---------------------------------------------------------------------
-- 3. fn_c_loai_doc_gia(@ma_doc_gia) để xác định loại độc giả và kiểm tra mỗi độc giả phải thuộc đúng một lớp con
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_c_loai_doc_gia (
    @ma_doc_gia VARCHAR(10)
)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @dem INT = 0;
    DECLARE @loai VARCHAR(20) = NULL;

    IF NOT EXISTS (SELECT 1 FROM DOC_GIA WHERE ma_nguoi_dung = @ma_doc_gia)
        RETURN NULL;

    IF EXISTS (SELECT 1 FROM SINH_VIEN WHERE ma_nguoi_dung = @ma_doc_gia)
    BEGIN
        SET @dem += 1;
        SET @loai = 'sinh viên';
    END;

    IF EXISTS (SELECT 1 FROM GIANG_VIEN WHERE ma_nguoi_dung = @ma_doc_gia)
    BEGIN
        SET @dem += 1;
        SET @loai = 'giảng viên';
    END;

    IF EXISTS (SELECT 1 FROM NHAN_VIEN_KHAC WHERE ma_nguoi_dung = @ma_doc_gia)
    BEGIN
        SET @dem += 1;
        SET @loai = 'nhân viên khác';
    END;

    IF @dem <> 1
        RETURN NULL;

    RETURN @loai;
END;
GO

-- ---------------------------------------------------------------------
-- 4. fn_c_tham_so_so(@ma_tham_so, @pham_vi)
--    đọc tham số dạng số từ THAM_SO_HE_THONG (BR33),
--    ưu tiên @pham_vi rồi lùi về 'tất cả'. Trả NULL nếu thiếu hoặc không hợp lệ.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_c_tham_so_so (
    @ma_tham_so VARCHAR(30),
    @pham_vi    VARCHAR(20)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @gia_tri_str VARCHAR(20) = NULL;

    SELECT TOP 1 @gia_tri_str = gia_tri
    FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = @ma_tham_so
      AND pham_vi_ap_dung = @pham_vi;

    IF @gia_tri_str IS NULL
    BEGIN
        SELECT TOP 1 @gia_tri_str = gia_tri
        FROM THAM_SO_HE_THONG
        WHERE ma_tham_so = @ma_tham_so
          AND pham_vi_ap_dung = 'tất cả';
    END;

    IF @gia_tri_str IS NULL
        RETURN NULL;

    RETURN TRY_CAST(@gia_tri_str AS DECIMAL(12,2));
END;
GO

-- ---------------------------------------------------------------------
-- 5. fn_dem_ban_sao_kha_dung_the_loai(@ma_the_loai)
--    Đếm tổng số bản sao khả dụng (sẵn sàng, khu vực mượn về, tài liệu
--    đang phục vụ, không phải e-book) thuộc thể loại gốc và toàn bộ cây
--    thể loại con (FR07).
--    Có kiểm tra đầu vào (trả -1 nếu NULL/rỗng/không tồn tại trong THE_LOAI),
--    sử dụng IF và vòng lặp WHILE duyệt từng tầng cây thể loại.
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_dem_ban_sao_kha_dung_the_loai (
    @ma_the_loai VARCHAR(10)
)
RETURNS INT
AS
BEGIN
    IF @ma_the_loai IS NULL
       OR LTRIM(RTRIM(@ma_the_loai)) = ''
       OR NOT EXISTS (SELECT 1 FROM THE_LOAI WHERE ma_the_loai = @ma_the_loai)
        RETURN -1;

    DECLARE @cay TABLE (
        ma_the_loai VARCHAR(10) PRIMARY KEY
    );
    DECLARE @so_them INT = 1;
    DECLARE @ket_qua INT = 0;

    INSERT INTO @cay (ma_the_loai) VALUES (@ma_the_loai);

    WHILE @so_them > 0
    BEGIN
        INSERT INTO @cay (ma_the_loai)
        SELECT tl.ma_the_loai
        FROM THE_LOAI tl
        WHERE tl.ma_the_loai_cha IN (SELECT ma_the_loai FROM @cay)
          AND tl.ma_the_loai NOT IN (SELECT ma_the_loai FROM @cay);

        SET @so_them = @@ROWCOUNT;
    END;

    SELECT @ket_qua = COUNT(*)
    FROM BAN_SAO bs
    JOIN TAI_LIEU doc ON doc.ma_tai_lieu = bs.ma_tai_lieu
    JOIN KHU_VUC  kv  ON kv.ma_khu_vuc   = bs.ma_khu_vuc
    WHERE bs.tinh_trang = N'sẵn sàng'
      AND kv.loai_khu_vuc = N'mượn về'
      AND doc.trang_thai_phuc_vu = N'đang phục vụ'
      AND doc.loai_tai_lieu <> N'e-book'
      AND EXISTS (
          SELECT 1
          FROM THUOC th
          JOIN @cay c ON c.ma_the_loai = th.ma_the_loai
          WHERE th.ma_tai_lieu = bs.ma_tai_lieu
      );

    RETURN ISNULL(@ket_qua, 0);
END;
GO
GO

-- ######################################################################
-- ##### NGUỒN: functions/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO
CREATE OR ALTER FUNCTION dbo.fn_tong_no_phat(@dg varchar(10)) RETURNS decimal(18,0) AS
BEGIN
 RETURN (SELECT COALESCE(SUM(p.so_tien),0) FROM PHIEU_PHAT p JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon
 WHERE m.ma_doc_gia=@dg AND p.trang_thai='chưa thu');
END
GO
CREATE OR ALTER FUNCTION dbo.fn_thu_tu_hang_doi(@dt varchar(10)) RETURNS int AS
BEGIN
 RETURN (SELECT NULLIF(COUNT(*),0) FROM DAT_TRUOC d JOIN DAT_TRUOC x ON x.ma_dat_truoc=@dt AND d.ma_tai_lieu=x.ma_tai_lieu
 WHERE d.trang_thai='đang chờ' AND x.trang_thai='đang chờ' AND (d.ngay_dat<x.ngay_dat OR (d.ngay_dat=x.ngay_dat AND d.ma_dat_truoc<=x.ma_dat_truoc)));
END
GO
CREATE OR ALTER FUNCTION dbo.fn_diem_danh_gia_tb(@tl varchar(10)) RETURNS decimal(3,2) AS
BEGIN
 RETURN (SELECT AVG(CAST(so_sao AS decimal(3,2))) FROM DANH_GIA WHERE ma_tai_lieu=@tl AND trang_thai_hien_thi='hiện');
END
GO

-- ---------------------------------------------------------------------
-- fn_phat_tam_tinh(@ma_doc_gia)
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_phat_tam_tinh (
    @ma_doc_gia VARCHAR(10)
)
RETURNS DECIMAL(18, 0)
AS
BEGIN
    IF @ma_doc_gia IS NULL
       OR LTRIM(RTRIM(@ma_doc_gia)) = ''
       OR NOT EXISTS (SELECT 1 FROM DOC_GIA WHERE ma_nguoi_dung = @ma_doc_gia)
        RETURN -1;

    DECLARE @hom_nay   DATE           = CAST(GETDATE() AS DATE);
    DECLARE @muc_phat  DECIMAL(18, 0);
    DECLARE @tong_phat DECIMAL(18, 0) = 0;
    DECLARE @han_tra   DATE;
    DECLARE @gia_bia   DECIMAL(18, 0);
    DECLARE @so_ngay   INT;
    DECLARE @phat_cuon DECIMAL(18, 0);

    SELECT TOP 1 @muc_phat = TRY_CAST(gia_tri AS DECIMAL(18, 0))
    FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN'
      AND pham_vi_ap_dung = N'tất cả';

    IF @muc_phat IS NULL OR @muc_phat < 0
        SET @muc_phat = 2000;

    DECLARE cur_qua_han CURSOR LOCAL FAST_FORWARD FOR
        SELECT ct.han_tra, tl.gia_bia
        FROM CHI_TIET_PHIEU_MUON ct
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
        JOIN TAI_LIEU   tl ON tl.ma_tai_lieu   = ct.ma_tai_lieu
        WHERE pm.ma_doc_gia = @ma_doc_gia
          AND ct.ngay_tra_thuc_te IS NULL;

    OPEN cur_qua_han;
    FETCH NEXT FROM cur_qua_han INTO @han_tra, @gia_bia;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @so_ngay = DATEDIFF(DAY, @han_tra, @hom_nay);
        IF @so_ngay > 0
        BEGIN
            SET @phat_cuon = @so_ngay * @muc_phat;
            IF @gia_bia IS NOT NULL AND @phat_cuon > @gia_bia
                SET @phat_cuon = @gia_bia;
            SET @tong_phat = @tong_phat + @phat_cuon;
        END;

        FETCH NEXT FROM cur_qua_han INTO @han_tra, @gia_bia;
    END;

    CLOSE cur_qua_han;
    DEALLOCATE cur_qua_han;

    RETURN @tong_phat;
END;
GO
GO

-- ######################################################################
-- ##### NGUỒN: functions/E_ca_truc_thong_ke.sql
-- ######################################################################

-- =====================================================================
-- LibMS | functions/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Hàm: tính thuộc tính dẫn xuất và giá trị dùng lại.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] (Mảng này chưa có hàm riêng; thêm nếu cần)
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
