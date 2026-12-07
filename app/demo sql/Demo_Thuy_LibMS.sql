USE libms;
GO

/* KIỂM TRA CSDL VÀ CÁC ĐỐI TƯỢNG CẦN DEMO */
SELECT DB_NAME() AS csdl, CAST(GETDATE() AS DATE) AS ngay_may_chu;
SELECT x.ten, o.type_desc,
       CASE WHEN o.object_id IS NULL THEN N'THIẾU' ELSE N'ĐÃ CÓ' END AS tinh_trang
FROM (VALUES ('sp_xoa_tham_so'), ('sp_lap_phieu_muon'),
             ('fn_phat_tam_tinh'), ('sp_dang_ky_doc_gia')) x(ten)
LEFT JOIN sys.objects o ON o.object_id = OBJECT_ID('dbo.' + x.ten);
SELECT COUNT(*) AS so_nguoi_dung FROM NGUOI_DUNG;
SELECT COUNT(*) AS so_ban_sao FROM BAN_SAO;
SELECT COUNT(*) AS so_chi_tiet_muon FROM CHI_TIET_PHIEU_MUON;
SELECT COUNT(*) AS so_dat_truoc FROM DAT_TRUOC;
SELECT COUNT(*) AS so_ca_truc FROM CA_TRUC;
GO

/* 1A. 15 BẢNG THUỘC MẢNG A, C, D */
SELECT name AS ten_bang FROM sys.tables
WHERE name IN ('NGUOI_DUNG', 'NGUOI_DUNG_SDT', 'DIA_CHI_LIEN_HE', 'DOC_GIA', 'SINH_VIEN', 'GIANG_VIEN', 'NHAN_VIEN_KHAC', 'NHAN_VIEN', 'THE_THU_VIEN', 'THAM_SO_HE_THONG', 'PHIEU_MUON', 'CHI_TIET_PHIEU_MUON', 'DAT_TRUOC', 'PHIEU_PHAT', 'DANH_GIA') ORDER BY name;
GO

/* 1B. XEM CHECK, FK, PK VÀ UNIQUE CỦA 15 BẢNG */
SELECT OBJECT_NAME(parent_object_id) AS ten_bang, name AS ten_check, definition,
       is_disabled, is_not_trusted
FROM sys.check_constraints
WHERE OBJECT_NAME(parent_object_id) IN ('NGUOI_DUNG', 'NGUOI_DUNG_SDT', 'DIA_CHI_LIEN_HE', 'DOC_GIA', 'SINH_VIEN', 'GIANG_VIEN', 'NHAN_VIEN_KHAC', 'NHAN_VIEN', 'THE_THU_VIEN', 'THAM_SO_HE_THONG', 'PHIEU_MUON', 'CHI_TIET_PHIEU_MUON', 'DAT_TRUOC', 'PHIEU_PHAT', 'DANH_GIA')
ORDER BY ten_bang, ten_check;

SELECT OBJECT_NAME(fk.parent_object_id) AS bang_con,
       fk.name AS ten_fk, OBJECT_NAME(fk.referenced_object_id) AS bang_cha,
       fk.delete_referential_action_desc AS khi_xoa, fk.is_disabled
FROM sys.foreign_keys fk
WHERE OBJECT_NAME(fk.parent_object_id) IN ('NGUOI_DUNG', 'NGUOI_DUNG_SDT', 'DIA_CHI_LIEN_HE', 'DOC_GIA', 'SINH_VIEN', 'GIANG_VIEN', 'NHAN_VIEN_KHAC', 'NHAN_VIEN', 'THE_THU_VIEN', 'THAM_SO_HE_THONG', 'PHIEU_MUON', 'CHI_TIET_PHIEU_MUON', 'DAT_TRUOC', 'PHIEU_PHAT', 'DANH_GIA')
ORDER BY bang_con, ten_fk;

SELECT OBJECT_NAME(parent_object_id) AS ten_bang, name, type_desc
FROM sys.key_constraints
WHERE OBJECT_NAME(parent_object_id) IN ('NGUOI_DUNG', 'NGUOI_DUNG_SDT', 'DIA_CHI_LIEN_HE', 'DOC_GIA', 'SINH_VIEN', 'GIANG_VIEN', 'NHAN_VIEN_KHAC', 'NHAN_VIEN', 'THE_THU_VIEN', 'THAM_SO_HE_THONG', 'PHIEU_MUON', 'CHI_TIET_PHIEU_MUON', 'DAT_TRUOC', 'PHIEU_PHAT', 'DANH_GIA')
ORDER BY ten_bang, type_desc;
GO

/* 01C. CHECK A: NGÀY SINH TƯƠNG LAI - MONG ĐỢI LỖI 547 */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
UPDATE NGUOI_DUNG SET ngay_sinh = '2099-01-01' WHERE ma_nguoi_dung = 'ND011';
PRINT N'Không bị chặn: kiểm tra dòng mẫu và định nghĩa CHECK.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 01D. CHECK C: BỘ BA TRẢ SÁCH - MONG ĐỢI LỖI 547 */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te = '2026-12-01'
WHERE ma_phieu_muon = 'PM002' AND stt = 1;
PRINT N'Không bị chặn: kiểm tra dòng mẫu và định nghĩa CHECK.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 01E. CHECK D: ĐANG CHỜ THÌ CHƯA CÓ HẠN NHẬN - MONG ĐỢI LỖI 547 */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
UPDATE DAT_TRUOC SET han_nhan = DATEADD(DAY,1,GETDATE())
WHERE ma_dat_truoc = 'DT002';
PRINT N'Không bị chặn: kiểm tra dòng mẫu và định nghĩa CHECK.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 01F. KHÓA NGOẠI: ND002 CÓ THỂ LÀ NGƯỜI DÙNG NHƯNG PHẢI CÓ TRONG DOC_GIA */
SELECT ma_nguoi_dung FROM NGUOI_DUNG WHERE ma_nguoi_dung = 'ND002';
SELECT ma_nguoi_dung FROM DOC_GIA WHERE ma_nguoi_dung = 'ND002';
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
VALUES ('PMT_FK', '2026-12-05', 'Demo FK', 'ND002', 'ND003');
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 01G. TRIGGER MẢNG A: NHÂN VIÊN NGHỈ VIỆC THÌ KHÓA TÀI KHOẢN */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
SELECT nv.ma_nguoi_dung, nv.trang_thai_lam_viec, nd.trang_thai_tai_khoan
FROM NHAN_VIEN nv JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = nv.ma_nguoi_dung
WHERE nv.ma_nguoi_dung = 'ND003';
UPDATE NHAN_VIEN SET trang_thai_lam_viec = 'nghỉ việc' WHERE ma_nguoi_dung = 'ND003';
SELECT nv.ma_nguoi_dung, nv.trang_thai_lam_viec, nd.trang_thai_tai_khoan
FROM NHAN_VIEN nv JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = nv.ma_nguoi_dung
WHERE nv.ma_nguoi_dung = 'ND003';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 02.1. DEMO CHỈ MỤC 1: NGUOI_DUNG */
-- Bật Include Actual Execution Plan bằng Ctrl+M trước khi chạy khối.
-- Dùng dữ liệu hiện có; bảng nhỏ có thể vẫn Scan. Không ép INDEX.
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IF EXISTS idx_nguoi_dung_ten_ho ON dbo.NGUOI_DUNG;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'TRƯỚC KHI TẠO idx_nguoi_dung_ten_ho';
    SELECT ma_nguoi_dung, ho, ten_dem, ten, email FROM NGUOI_DUNG WHERE ten = 'Sơn' AND ho = 'Hoàng' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX idx_nguoi_dung_ten_ho
ON NGUOI_DUNG (ten, ho);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_nguoi_dung_ten_ho';
    SELECT ma_nguoi_dung, ho, ten_dem, ten, email FROM NGUOI_DUNG WHERE ten = 'Sơn' AND ho = 'Hoàng' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    ROLLBACK TRANSACTION; -- Hoàn lại tình trạng chỉ mục như trước khối demo.
END TRY
BEGIN CATCH
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 02.2. DEMO CHỈ MỤC 2: BAN_SAO */
-- Bật Include Actual Execution Plan bằng Ctrl+M trước khi chạy khối.
-- Dùng dữ liệu hiện có; bảng nhỏ có thể vẫn Scan. Không ép INDEX.
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IF EXISTS idx_ban_sao_tinh_trang_ma_khu_vuc ON dbo.BAN_SAO;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'TRƯỚC KHI TẠO idx_ban_sao_tinh_trang_ma_khu_vuc';
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc FROM BAN_SAO WHERE tinh_trang = 'hư hỏng' AND ma_khu_vuc = 'KV02' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX idx_ban_sao_tinh_trang_ma_khu_vuc
ON BAN_SAO (tinh_trang, ma_khu_vuc);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_ban_sao_tinh_trang_ma_khu_vuc';
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc FROM BAN_SAO WHERE tinh_trang = 'hư hỏng' AND ma_khu_vuc = 'KV02' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    ROLLBACK TRANSACTION; -- Hoàn lại tình trạng chỉ mục như trước khối demo.
END TRY
BEGIN CATCH
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 02.3. DEMO CHỈ MỤC 3: CHI_TIET_PHIEU_MUON */
-- Bật Include Actual Execution Plan bằng Ctrl+M trước khi chạy khối.
-- Dùng dữ liệu hiện có; bảng nhỏ có thể vẫn Scan. Không ép INDEX.
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IF EXISTS idx_ctpm_chua_tra_han_tra ON dbo.CHI_TIET_PHIEU_MUON;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'TRƯỚC KHI TẠO idx_ctpm_chua_tra_han_tra';
    SELECT ma_phieu_muon, stt, han_tra FROM CHI_TIET_PHIEU_MUON WHERE ngay_tra_thuc_te IS NULL AND han_tra < '2026-12-03' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX idx_ctpm_chua_tra_han_tra
ON CHI_TIET_PHIEU_MUON (han_tra)
INCLUDE (ma_phieu_muon, ma_tai_lieu, so_thu_tu_ban_sao, ngay_tra_thuc_te)
WHERE ngay_tra_thuc_te IS NULL;

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_ctpm_chua_tra_han_tra';
    SELECT ma_phieu_muon, stt, han_tra FROM CHI_TIET_PHIEU_MUON WHERE ngay_tra_thuc_te IS NULL AND han_tra < '2026-12-03' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    ROLLBACK TRANSACTION; -- Hoàn lại tình trạng chỉ mục như trước khối demo.
END TRY
BEGIN CATCH
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 02.4. DEMO CHỈ MỤC 4: DAT_TRUOC */
-- Bật Include Actual Execution Plan bằng Ctrl+M trước khi chạy khối.
-- Dùng dữ liệu hiện có; bảng nhỏ có thể vẫn Scan. Không ép INDEX.
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IF EXISTS idx_dat_truoc_hang_doi ON dbo.DAT_TRUOC;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'TRƯỚC KHI TẠO idx_dat_truoc_hang_doi';
    SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai FROM DAT_TRUOC WHERE ma_tai_lieu = 'TL001' AND trang_thai = 'đang chờ' ORDER BY ngay_dat OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE INDEX idx_dat_truoc_hang_doi
ON DAT_TRUOC (ma_tai_lieu, trang_thai, ngay_dat, ma_dat_truoc);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_dat_truoc_hang_doi';
    SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai FROM DAT_TRUOC WHERE ma_tai_lieu = 'TL001' AND trang_thai = 'đang chờ' ORDER BY ngay_dat OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    ROLLBACK TRANSACTION; -- Hoàn lại tình trạng chỉ mục như trước khối demo.
END TRY
BEGIN CATCH
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 02.5. DEMO CHỈ MỤC 5: CA_TRUC */
-- Bật Include Actual Execution Plan bằng Ctrl+M trước khi chạy khối.
-- Dùng dữ liệu hiện có; bảng nhỏ có thể vẫn Scan. Không ép INDEX.
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IF EXISTS ix_ca_truc_ngay_truc ON dbo.CA_TRUC;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'TRƯỚC KHI TẠO ix_ca_truc_ngay_truc';
    SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc FROM CA_TRUC WHERE ngay_truc BETWEEN '2026-12-01' AND '2026-12-03' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX ix_ca_truc_ngay_truc
ON CA_TRUC (ngay_truc);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO ix_ca_truc_ngay_truc';
    SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc FROM CA_TRUC WHERE ngay_truc BETWEEN '2026-12-01' AND '2026-12-03' OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    ROLLBACK TRANSACTION; -- Hoàn lại tình trạng chỉ mục như trước khối demo.
END TRY
BEGIN CATCH
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO


/* 03A. TRUY VẤN 3 - XEM DỮ LIỆU ĐẦU VÀO */
SELECT ma_ncc, ten_ncc FROM NHA_CUNG_CAP ORDER BY ma_ncc;

SELECT ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ma_ncc
FROM PHIEU_NHAP ORDER BY ma_phieu_nhap;

SELECT ma_phieu_nhap, stt, so_luong, don_gia
FROM CHI_TIET_PHIEU_NHAP ORDER BY ma_phieu_nhap, stt;
GO

/* 03B. TRUY VẤN 3 - THỐNG KÊ TIỀN NHẬP THEO NHÀ CUNG CẤP VÀ THÁNG */
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT ncc.ma_ncc,
       ncc.ten_ncc,
       YEAR(pn.ngay_nhap)               AS nam,
       MONTH(pn.ngay_nhap)              AS thang,
       COUNT(DISTINCT pn.ma_phieu_nhap) AS so_phieu_nhap,
       SUM(ct.so_luong)                 AS tong_so_cuon,
       SUM(ct.so_luong * ct.don_gia)    AS tong_tien_nhap
FROM   NHA_CUNG_CAP        AS ncc
JOIN   PHIEU_NHAP          AS pn ON pn.ma_ncc = ncc.ma_ncc
JOIN   CHI_TIET_PHIEU_NHAP AS ct ON ct.ma_phieu_nhap = pn.ma_phieu_nhap
WHERE  pn.hinh_thuc_nhap = 'mua'
  AND  pn.ngay_nhap BETWEEN @tu_ngay AND @den_ngay
GROUP BY ncc.ma_ncc, ncc.ten_ncc, YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap)
ORDER BY nam, thang, tong_tien_nhap DESC;
GO

/* 04A. TRUY VẤN 4 - XEM DỮ LIỆU ĐẦU VÀO */
SELECT ma_phieu_phat, loai_phat, so_tien, ngay_lap, trang_thai
FROM PHIEU_PHAT ORDER BY ma_phieu_phat;
GO

/* 04B. TRUY VẤN 4 - THỐNG KÊ TIỀN PHẠT THEO THÁNG VÀ LOẠI */
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT YEAR(ngay_lap)  AS nam,
       MONTH(ngay_lap) AS thang,
       loai_phat,
       COUNT(*)        AS so_phieu,
       SUM(so_tien)    AS tong_tien_phat,
       SUM(CASE WHEN trang_thai = 'đã thu'   THEN so_tien ELSE 0 END) AS da_thu,
       SUM(CASE WHEN trang_thai = 'chưa thu' THEN so_tien ELSE 0 END) AS chua_thu
FROM   PHIEU_PHAT
WHERE  trang_thai <> 'đã hủy'
  AND  ngay_lap BETWEEN @tu_ngay AND @den_ngay
GROUP BY YEAR(ngay_lap), MONTH(ngay_lap), loai_phat
ORDER BY nam, thang, loai_phat;
GO


/* 05A. XÓA THAM SỐ - BỐN CA LỖI TỪ BÁO CÁO */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
DECLARE @qtv  VARCHAR(10) = (SELECT TOP (1) ma_nguoi_dung FROM dbo.NHAN_VIEN
                             WHERE chuc_vu = N'quản trị viên' AND trang_thai_lam_viec = N'đang làm'
                             ORDER BY ma_nguoi_dung);
DECLARE @cbtv VARCHAR(10) = (SELECT TOP (1) ma_nguoi_dung FROM dbo.NHAN_VIEN
                             WHERE chuc_vu = N'cán bộ thư viện' AND trang_thai_lam_viec = N'đang làm'
                             ORDER BY ma_nguoi_dung);

-- Dữ liệu trước khi thử
SELECT * FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so = 'SO_NGAY_MUON';

-- Lỗi 1: thiếu đầu vào (mã tham số rỗng)
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so @ma_tham_so = '', @pham_vi_ap_dung = 'tất cả', @ma_nv_thuc_hien = @qtv;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;

-- Lỗi 2: xóa tham số không tồn tại
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so @ma_tham_so = 'KHONG_CO', @pham_vi_ap_dung = 'tất cả', @ma_nv_thuc_hien = @qtv;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;

-- Lỗi 3: xóa tham số bắt buộc
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so @ma_tham_so = 'SO_NGAY_MUON', @pham_vi_ap_dung = 'sinh viên', @ma_nv_thuc_hien = @qtv;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;

-- Lỗi 4: người thực hiện không phải quản trị viên (BR21)
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so @ma_tham_so = 'SO_NGAY_MUON', @pham_vi_ap_dung = 'sinh viên', @ma_nv_thuc_hien = @cbtv;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;

-- Dữ liệu sau khi thử: không thay đổi
SELECT * FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so = 'SO_NGAY_MUON';
GO

/* 05B. XÓA THAM SỐ - CA ĐÚNG; THÊM, XÓA, HOÀN TÁC */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
DECLARE @qtv VARCHAR(10) = (
    SELECT TOP (1) nv.ma_nguoi_dung
    FROM NHAN_VIEN nv JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung=nv.ma_nguoi_dung
    WHERE nv.chuc_vu='quản trị viên' AND nv.trang_thai_lam_viec='đang làm'
      AND nd.trang_thai_tai_khoan='hoạt động'
    ORDER BY nv.ma_nguoi_dung);
IF EXISTS (SELECT 1 FROM THAM_SO_HE_THONG WHERE ma_tham_so='DEMO_THUY_XOA')
    THROW 51991, N'Mã demo đã tồn tại; hãy chọn một mã demo khác.', 1;
INSERT INTO THAM_SO_HE_THONG (ma_tham_so,pham_vi_ap_dung,gia_tri,don_vi,mo_ta)
VALUES ('DEMO_THUY_XOA','tất cả','7','ngày','Demo DELETE');
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='DEMO_THUY_XOA';
EXEC dbo.sp_xoa_tham_so 'DEMO_THUY_XOA', 'tất cả', @qtv;
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='DEMO_THUY_XOA';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 06A. LẬP PHIẾU MƯỢN - NĂM CA LỖI */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
DECLARE @kq TABLE (ca NVARCHAR(30), ma_loi INT, thong_bao NVARCHAR(200));

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PMT_L1', 'ND025', 'ND003', 'TL006:1', '2026-12-05';
    PRINT N'Ca không bị chặn: dữ liệu hiện tại có thể đã thay đổi.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 1', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PMT_L2', 'ND012', 'ND003', 'TL006:1', '2026-12-05';
    PRINT N'Ca không bị chặn: dữ liệu hiện tại có thể đã thay đổi.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 2', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PMT_L3', 'ND013', 'ND003',
        'TL006:1,TL008:1,TL009:2,TL010:1,TL011:1,TL014:1', '2026-12-05';
    PRINT N'Ca không bị chặn: dữ liệu hiện tại có thể đã thay đổi.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 3', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PMT_L4', 'ND013', 'ND003', 'TL003:1', '2026-12-05';
    PRINT N'Ca không bị chặn: dữ liệu hiện tại có thể đã thay đổi.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 4', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PMT_L5', 'ND013', 'ND003', 'TL001:2', '2026-12-05';
    PRINT N'Ca không bị chặn: dữ liệu hiện tại có thể đã thay đổi.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 5', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

SELECT * FROM @kq;

-- Khong co phieu nao duoc luu (ky vong 0)
SELECT COUNT(*) AS so_phieu_loi
FROM PHIEU_MUON
WHERE ma_phieu_muon IN ('PMT_L1', 'PMT_L2', 'PMT_L3', 'PMT_L4', 'PMT_L5');
GO

/* 06B. LẬP PHIẾU MƯỢN - CA ĐÚNG, KIỂM TRA TRƯỚC/SAU */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
-- Truoc khi thuc thi
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang
FROM BAN_SAO
WHERE ma_tai_lieu IN ('TL006', 'TL008') AND so_thu_tu_ban_sao = 1;

SELECT COUNT(*) AS so_phieu FROM PHIEU_MUON WHERE ma_phieu_muon = 'PMT_DUNG';

EXEC dbo.sp_lap_phieu_muon 'PMT_DUNG', 'ND013', 'ND003', 'TL006:1,TL008:1', '2026-12-05';

-- Sau khi thuc thi
SELECT pm.ma_phieu_muon, pm.ma_doc_gia, pm.ngay_muon,
       ct.stt, ct.ma_tai_lieu, ct.so_thu_tu_ban_sao, ct.han_tra, bs.tinh_trang
FROM PHIEU_MUON pm
JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon = pm.ma_phieu_muon
JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu
               AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
WHERE pm.ma_phieu_muon = 'PMT_DUNG';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 07A. HÀM PHẠT - BA ĐẦU VÀO KHÔNG HỢP LỆ */
SELECT dbo.fn_phat_tam_tinh(NULL) AS ket_qua_null,
       dbo.fn_phat_tam_tinh('   ') AS ket_qua_rong,
       dbo.fn_phat_tam_tinh('ND999') AS ket_qua_khong_ton_tai;
-- Theo dữ liệu mẫu: cả ba cột = -1.
GO

/* 07B. HÀM PHẠT - XEM SÁCH CHƯA TRẢ VÀ CẤU HÌNH */
SELECT pm.ma_doc_gia, ct.ma_phieu_muon, ct.stt, ct.han_tra,
       ct.ngay_tra_thuc_te, tl.gia_bia
FROM PHIEU_MUON pm
JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon=pm.ma_phieu_muon
JOIN TAI_LIEU tl ON tl.ma_tai_lieu=ct.ma_tai_lieu
WHERE pm.ma_doc_gia IN ('ND012','ND004') AND ct.ngay_tra_thuc_te IS NULL;
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='MUC_PHAT_QUA_HAN';
SELECT CAST(GETDATE() AS DATE) AS ngay_tinh,
       dbo.fn_phat_tam_tinh('ND012') AS phat_nd012,
       dbo.fn_phat_tam_tinh('ND004') AS phat_nd004;
-- ND012: cộng từng cuốn quá hạn, mỗi cuốn áp trần giá bìa.
-- Với đúng dữ liệu mẫu, ngày 07/12/2026: ND012 = 106000; ND004 = 0.
-- Ngày thực tế lấy từ máy SQL Server; kết quả sẽ thay đổi theo ngày và dữ liệu.
GO

/* 08A. ĐĂNG KÝ ĐỘC GIẢ - CA ĐÚNG, ĐÚNG MỘT LỚP CON VÀ MỘT THẺ */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia
    @ma_nguoi_thuc_hien='ND003', @ho='Lê', @ten='An',
    @email='demo.thuy.2026@libms.edu.vn', @ten_dang_nhap='demo_thuy_2026',
    @mat_khau='LibMS@2026', @loai_doc_gia='sinh viên', @ma_dinh_danh='DEMO_THUY_2026',
    @ten_dem='Hoài', @gioi_tinh='nữ', @ngay_sinh='2006-05-20',
    @don_vi='Khoa học và Kỹ thuật Máy tính', @lop='MT24KHM1', @nien_khoa='2024-2028',
    @so_dien_thoai='0912345678', @so_nha='12', @duong='Lý Thường Kiệt',
    @phuong_xa='Phường 7', @tinh_thanh='Thành phố Hồ Chí Minh';
SELECT nd.ma_nguoi_dung, nd.ten_dang_nhap, dg.ngay_dang_ky,
       (SELECT COUNT(*) FROM SINH_VIEN x WHERE x.ma_nguoi_dung=nd.ma_nguoi_dung) AS la_sv,
       (SELECT COUNT(*) FROM GIANG_VIEN x WHERE x.ma_nguoi_dung=nd.ma_nguoi_dung) AS la_gv,
       (SELECT COUNT(*) FROM NHAN_VIEN_KHAC x WHERE x.ma_nguoi_dung=nd.ma_nguoi_dung) AS la_nvk,
       t.so_the,t.ngay_cap,t.ngay_het_han,t.trang_thai
FROM NGUOI_DUNG nd
JOIN DOC_GIA dg ON dg.ma_nguoi_dung=nd.ma_nguoi_dung
JOIN THE_THU_VIEN t ON t.ma_doc_gia=nd.ma_nguoi_dung
WHERE nd.ten_dang_nhap='demo_thuy_2026';
SELECT s.* FROM NGUOI_DUNG_SDT s JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung=s.ma_nguoi_dung
WHERE nd.ten_dang_nhap='demo_thuy_2026';
SELECT d.* FROM DIA_CHI_LIEN_HE d JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung=d.ma_nguoi_dung
WHERE nd.ten_dang_nhap='demo_thuy_2026';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 08B. ĐĂNG KÝ - LỖI SĐT SAU KHI CHÈN NGƯỜI DÙNG, KIỂM TRA ROLLBACK */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia
    @ma_nguoi_thuc_hien='ND003', @ho='Lê', @ten='An',
    @email='demo.thuy.2026@libms.edu.vn', @ten_dang_nhap='demo_thuy_2026',
    @mat_khau='LibMS@2026', @loai_doc_gia='sinh viên', @ma_dinh_danh='DEMO_THUY_2026', @so_dien_thoai='abc123';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
SELECT COUNT(*) AS con_sot_lai FROM NGUOI_DUNG WHERE ten_dang_nhap='demo_thuy_2026';
-- Kỳ vọng: lỗi CHECK số điện thoại và con_sot_lai = 0.
GO

/* 08C. ĐĂNG KÝ - EMAIL TRÙNG, NGÀY SINH SAI, NHÂN VIÊN NGHỈ VIỆC */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia
    @ma_nguoi_thuc_hien='ND003', @ho='Lê', @ten='An',
    @email='trinh.vu.nd011@libms.edu.vn', @ten_dang_nhap='demo_thuy_2026',
    @mat_khau='LibMS@2026', @loai_doc_gia='sinh viên', @ma_dinh_danh='DEMO_THUY_2026';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia
    @ma_nguoi_thuc_hien='ND003', @ho='Lê', @ten='An',
    @email='demo.thuy.2026@libms.edu.vn', @ten_dang_nhap='demo_thuy_2026',
    @mat_khau='LibMS@2026', @loai_doc_gia='sinh viên', @ma_dinh_danh='DEMO_THUY_2026', @ngay_sinh='2099-01-01';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia
    @ma_nguoi_thuc_hien='ND010', @ho='Lê', @ten='An',
    @email='demo.thuy.2026@libms.edu.vn', @ten_dang_nhap='demo_thuy_2026',
    @mat_khau='LibMS@2026', @loai_doc_gia='sinh viên', @ma_dinh_danh='DEMO_THUY_2026';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

/* 08D. ĐĂNG KÝ - THIẾU CẤU HÌNH THỜI HẠN THẺ */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
DELETE FROM THAM_SO_HE_THONG WHERE ma_tham_so='THOI_HAN_THE';
EXEC dbo.sp_dang_ky_doc_gia
    @ma_nguoi_thuc_hien='ND003', @ho='Lê', @ten='An',
    @email='demo.thuy.2026@libms.edu.vn', @ten_dang_nhap='demo_thuy_2026',
    @mat_khau='LibMS@2026', @loai_doc_gia='sinh viên', @ma_dinh_danh='DEMO_THUY_2026';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='THOI_HAN_THE';
-- Kỳ vọng 50033; tham số được khôi phục sau ROLLBACK.
GO

/* 09. KIỂM TRA KHÔNG CÒN GIAO DỊCH DEMO ĐANG MỞ */
SELECT @@TRANCOUNT AS so_giao_dich_dang_mo; -- Mong đợi 0.
GO
