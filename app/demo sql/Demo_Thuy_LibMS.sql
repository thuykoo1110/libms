USE libms;
GO

/* 00. KIỂM TRA TRƯỚC KHI DEMO */
SELECT DB_NAME() AS csdl, CAST(GETDATE() AS DATE) AS ngay_hien_tai;
SELECT name, type_desc
FROM sys.objects
WHERE name IN ('sp_xoa_tham_so','sp_lap_phieu_muon','fn_phat_tam_tinh','sp_dang_ky_doc_gia');
SELECT COUNT(*) AS so_nguoi_dung FROM NGUOI_DUNG;
SELECT COUNT(*) AS so_ban_sao FROM BAN_SAO;
SELECT COUNT(*) AS so_chi_tiet_muon FROM CHI_TIET_PHIEU_MUON;
SELECT COUNT(*) AS so_dat_truoc FROM DAT_TRUOC;
SELECT COUNT(*) AS so_ca_truc FROM CA_TRUC;
GO

/* 01A. 15 BẢNG THUỘC MẢNG A, C, D */
SELECT name AS ten_bang FROM sys.tables
WHERE name IN ('NGUOI_DUNG', 'NGUOI_DUNG_SDT', 'DIA_CHI_LIEN_HE', 'DOC_GIA', 'SINH_VIEN', 'GIANG_VIEN', 'NHAN_VIEN_KHAC', 'NHAN_VIEN', 'THE_THU_VIEN', 'THAM_SO_HE_THONG', 'PHIEU_MUON', 'CHI_TIET_PHIEU_MUON', 'DAT_TRUOC', 'PHIEU_PHAT', 'DANH_GIA') ORDER BY name;
GO

/* 01B. XEM CHECK, FK, PK VÀ UNIQUE CỦA 15 BẢNG */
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
BEGIN TRY
    BEGIN TRANSACTION;
UPDATE NGUOI_DUNG SET ngay_sinh = '2099-01-01' WHERE ma_nguoi_dung = 'ND011';
PRINT N'Không bị chặn: kiểm tra dòng mẫu và định nghĩa CHECK.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 01D. CHECK C: BỘ BA TRẢ SÁCH - MONG ĐỢI LỖI 547 */
BEGIN TRY
    BEGIN TRANSACTION;
UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te = '2026-12-01'
WHERE ma_phieu_muon = 'PM002' AND stt = 1;
PRINT N'Không bị chặn: kiểm tra dòng mẫu và định nghĩa CHECK.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 01E. CHECK D: ĐANG CHỜ THÌ CHƯA CÓ HẠN NHẬN - MONG ĐỢI LỖI 547 */
BEGIN TRY
    BEGIN TRANSACTION;
UPDATE DAT_TRUOC SET han_nhan = DATEADD(DAY,1,GETDATE())
WHERE ma_dat_truoc = 'DT002';
PRINT N'Không bị chặn: kiểm tra dòng mẫu và định nghĩa CHECK.';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 01F. BA CA KHÓA NGOẠI TRONG BÁO CÁO - IN LỖI Ở MESSAGES */
-- Ca hợp lệ: ND011 mượn, ND003 xử lý.
BEGIN TRY
    BEGIN TRANSACTION;
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
VALUES ('PM999', '2026-12-01', N'Kiểm thử khóa ngoại', 'ND011', 'ND003');
SELECT * FROM PHIEU_MUON WHERE ma_phieu_muon = 'PM999';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;

-- Ca lỗi 1: ND002 không có trong DOC_GIA.
BEGIN TRY
    BEGIN TRANSACTION;
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
VALUES ('PM999', '2026-12-01', N'Kiểm thử khóa ngoại', 'ND002', 'ND003');
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;

-- Ca lỗi 2: NXB01 đang được tài liệu tham chiếu.
BEGIN TRY
    BEGIN TRANSACTION;
DELETE FROM NHA_XUAT_BAN WHERE ma_nxb = 'NXB01';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 01G. TRIGGER MẢNG A: NHÂN VIÊN NGHỈ VIỆC THÌ KHÓA TÀI KHOẢN */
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
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 02.1. DEMO CHỈ MỤC 1: NGUOI_DUNG */
-- 02.1A. SINH DỮ LIỆU (chạy một lần cho lượt demo này)
BEGIN TRANSACTION;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

--DELETE FROM NGUOI_DUNG
--WHERE ma_nguoi_dung LIKE 'XT%';
--GO

;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1
    FROM n
    WHERE i < 3000
)
INSERT INTO NGUOI_DUNG (
    ma_nguoi_dung,
    ho,
    ten,
    email,
    ten_dang_nhap,
    mat_khau_ma_hoa,
    trang_thai_tai_khoan
)
SELECT
    'XT' + CAST(i AS VARCHAR(5)),
    'Ho',
    'Ten' + CAST(i AS VARCHAR(5)),
    'xt' + CAST(i AS VARCHAR(5)) + '@test.vn',
    'xt' + CAST(i AS VARCHAR(5)),
    'x',
    N'hoạt động'
FROM n
OPTION (MAXRECURSION 0);
GO
SELECT COUNT(*) FROM NGUOI_DUNG
-- 02.1B. ĐO TRƯỚC KHI TẠO CHỈ MỤC
DROP INDEX IF EXISTS idx_nguoi_dung_ten_ho ON NGUOI_DUNG;
    PRINT N'CHỈ MỤC 1 - TRƯỚC KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_nguoi_dung, ho, ten_dem, ten, email
FROM NGUOI_DUNG
WHERE ten = 'Sơn' AND ho = 'Hoàng';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.1C. TẠO CHỈ MỤC
CREATE NONCLUSTERED INDEX idx_nguoi_dung_ten_ho
ON NGUOI_DUNG (ten, ho);
GO

-- 02.1D. ĐO SAU KHI TẠO CHỈ MỤC
PRINT N'CHỈ MỤC 1 - SAU KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_nguoi_dung, ho, ten_dem, ten, email
FROM NGUOI_DUNG
WHERE ten = 'Sơn' AND ho = 'Hoàng';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.1E. HOÀN TÁC SAU KHI XEM/CHỤP KẾT QUẢ
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT N'Đã hoàn tác các thay đổi còn trong giao dịch demo.';
GO


/* 02.2. DEMO CHỈ MỤC 2: BAN_SAO */)
BEGIN TRANSACTION;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DISABLE TRIGGER trg_c_ctpm_aiu
ON CHI_TIET_PHIEU_MUON;

;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1
    FROM n
    WHERE i < 10000
)
INSERT INTO BAN_SAO (
    ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang,
    ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc
)
SELECT
    'TL006',
    99 + i,
    CASE WHEN i % 100 = 0
         THEN N'hư hỏng' ELSE N'sẵn sàng' END,
    '2026-11-01',
    950000,
    N'Kệ Demo',
    CASE WHEN i % 100 = 0
         THEN 'KV02' ELSE 'KV01' END
FROM n
OPTION (MAXRECURSION 0);
GO
SELECT COUNT(*) FROM BAN_SAO
-- 02.2B. ĐO TRƯỚC KHI TẠO CHỈ MỤC
DROP INDEX IF EXISTS idx_ban_sao_tinh_trang_ma_khu_vuc ON BAN_SAO;
    PRINT N'CHỈ MỤC 2 - TRƯỚC KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc
FROM BAN_SAO
WHERE tinh_trang = 'hư hỏng' AND ma_khu_vuc = 'KV02';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.2C. TẠO CHỈ MỤC
CREATE NONCLUSTERED INDEX idx_ban_sao_tinh_trang_ma_khu_vuc
ON BAN_SAO (tinh_trang, ma_khu_vuc);
GO

-- 02.2D. ĐO SAU KHI TẠO CHỈ MỤC
PRINT N'CHỈ MỤC 2 - SAU KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc
FROM BAN_SAO
WHERE tinh_trang = 'hư hỏng' AND ma_khu_vuc = 'KV02';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.2E. HOÀN TÁC SAU KHI XEM/CHỤP KẾT QUẢ
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT N'Đã hoàn tác các thay đổi còn trong giao dịch demo.';
GO

/* 02.3. DEMO CHỈ MỤC 3: CHI_TIET_PHIEU_MUON */
-- 02.3A. SINH DỮ LIỆU (chạy một lần cho lượt demo này)
BEGIN TRANSACTION;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DISABLE TRIGGER trg_c_ctpm_aiu
ON CHI_TIET_PHIEU_MUON;
;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1 FROM n WHERE i < 1000
)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc)
SELECT 'TL006', 99 + i, N'đang mượn', 'KV01'
FROM n
OPTION (MAXRECURSION 0);

;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1 FROM n WHERE i < 1000
)
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ma_doc_gia, ma_nv_xu_ly)
SELECT 'XM' + RIGHT('00000' + CAST(i AS VARCHAR(5)), 5),
       '2026-06-01', 'ND018', 'ND003'
FROM n
OPTION (MAXRECURSION 0);

;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1
    FROM n
    WHERE i < 10000
)
INSERT INTO CHI_TIET_PHIEU_MUON
    (ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
     so_lan_gia_han, tinh_trang_khi_tra,
     ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra)
SELECT
    'XM' + RIGHT('00000' + CAST((i-1)/10+1 AS VARCHAR(5)), 5),
    (i-1)%10+1,
    CASE
        WHEN i <= 10 THEN '2026-11-20'
        WHEN i <= 1000 THEN '2026-12-20'
        ELSE '2026-06-15'
    END,
    CASE WHEN i <= 1000 THEN NULL ELSE '2026-06-10' END,
    0,
    CASE WHEN i <= 1000 THEN NULL ELSE N'bình thường' END,
    'TL006',
    100 + (i-1)%1000,
    CASE WHEN i <= 1000 THEN NULL ELSE 'ND003' END
FROM n
OPTION (MAXRECURSION 0);
GO

-- 02.3B. ĐO TRƯỚC KHI TẠO CHỈ MỤC
DROP INDEX IF EXISTS idx_ctpm_chua_tra_han_tra ON CHI_TIET_PHIEU_MUON;
    PRINT N'CHỈ MỤC 3 - TRƯỚC KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_phieu_muon, stt, han_tra
FROM CHI_TIET_PHIEU_MUON
WHERE ngay_tra_thuc_te IS NULL AND han_tra < '2026-12-03';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.3C. TẠO CHỈ MỤC
CREATE NONCLUSTERED INDEX idx_ctpm_chua_tra_han_tra
ON CHI_TIET_PHIEU_MUON (han_tra)
INCLUDE (ma_phieu_muon, ma_tai_lieu, so_thu_tu_ban_sao, ngay_tra_thuc_te)
WHERE ngay_tra_thuc_te IS NULL;
GO

-- 02.3D. ĐO SAU KHI TẠO CHỈ MỤC
PRINT N'CHỈ MỤC 3 - SAU KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_phieu_muon, stt, han_tra
FROM CHI_TIET_PHIEU_MUON
WHERE ngay_tra_thuc_te IS NULL AND han_tra < '2026-12-03';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.3E. HOÀN TÁC SAU KHI XEM/CHỤP KẾT QUẢ
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT N'Đã hoàn tác các thay đổi còn trong giao dịch demo.';
GO

/* 02.4. DEMO CHỈ MỤC 4: DAT_TRUOC */
BEGIN TRANSACTION;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1
    FROM n
    WHERE i < 3000
)
INSERT INTO DAT_TRUOC (
    ma_dat_truoc, ngay_dat, trang_thai, han_nhan,
    ma_doc_gia, ma_tai_lieu, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho
)
SELECT
    'XD' + RIGHT('00000' + CAST(i AS VARCHAR(5)), 5),
    DATEADD(MINUTE, -30 * i, GETDATE()),
    N'đã hủy',
    NULL,
    'ND018',
    'TL' + RIGHT('000' + CAST((i % 35) + 1 AS VARCHAR(3)), 3),
    NULL,
    NULL
FROM n
OPTION (MAXRECURSION 0);
GO
-- 02.4B. ĐO TRƯỚC KHI TẠO CHỈ MỤC
DROP INDEX IF EXISTS idx_dat_truoc_hang_doi ON DAT_TRUOC;
    PRINT N'CHỈ MỤC 4 - TRƯỚC KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai
FROM DAT_TRUOC
WHERE ma_tai_lieu = 'TL001' AND trang_thai = 'đang chờ'
ORDER BY ngay_dat;
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.4C. TẠO CHỈ MỤC
CREATE INDEX idx_dat_truoc_hang_doi
ON DAT_TRUOC (ma_tai_lieu, trang_thai, ngay_dat, ma_dat_truoc);
GO

-- 02.4D. ĐO SAU KHI TẠO CHỈ MỤC
PRINT N'CHỈ MỤC 4 - SAU KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai
FROM DAT_TRUOC
WHERE ma_tai_lieu = 'TL001' AND trang_thai = 'đang chờ'
ORDER BY ngay_dat;
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.4E. HOÀN TÁC SAU KHI XEM/CHỤP KẾT QUẢ
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT N'Đã hoàn tác các thay đổi còn trong giao dịch demo.';
GO

/* 02.5. DEMO CHỈ MỤC 5: CA_TRUC */
BEGIN TRANSACTION;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
;WITH n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1
    FROM n
    WHERE i < 10000
)
INSERT INTO CA_TRUC (
    ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc
)
SELECT
    'XC' + RIGHT('00000' + CAST(i AS VARCHAR(5)), 5),
    CHOOSE((i - 1) % 3 + 1, N'sáng', N'chiều', N'tối'),
    DATEADD(DAY, (i - 1) / 3, CAST('1960-01-01' AS DATE)),
    CHOOSE((i - 1) % 3 + 1, '07:00', '12:30', '17:00'),
    CHOOSE((i - 1) % 3 + 1, '11:30', '17:00', '21:00')
FROM n
OPTION (MAXRECURSION 0);
GO

-- 02.5B. ĐO TRƯỚC KHI TẠO CHỈ MỤC
DROP INDEX IF EXISTS ix_ca_truc_ngay_truc ON CA_TRUC;
    PRINT N'CHỈ MỤC 5 - TRƯỚC KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc
FROM CA_TRUC
WHERE ngay_truc BETWEEN '2026-12-01' AND '2026-12-03';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.5C. TẠO CHỈ MỤC
CREATE NONCLUSTERED INDEX ix_ca_truc_ngay_truc
ON CA_TRUC (ngay_truc);
GO

-- 02.5D. ĐO SAU KHI TẠO CHỈ MỤC
PRINT N'CHỈ MỤC 5 - SAU KHI TẠO';
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc
FROM CA_TRUC
WHERE ngay_truc BETWEEN '2026-12-01' AND '2026-12-03';
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;
GO

-- 02.5E. HOÀN TÁC SAU KHI XEM/CHỤP KẾT QUẢ
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT N'Đã hoàn tác các thay đổi còn trong giao dịch demo.';
GO

/* 03A. TRUY VẤN 3 - XEM DỮ LIỆU MẪU */
SELECT ma_ncc, ten_ncc FROM NHA_CUNG_CAP ORDER BY ma_ncc;

SELECT ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ma_ncc
FROM PHIEU_NHAP ORDER BY ma_phieu_nhap;

SELECT ma_phieu_nhap, stt, so_luong, don_gia
FROM CHI_TIET_PHIEU_NHAP ORDER BY ma_phieu_nhap, stt;
GO

/* 03B. TRUY VẤN 3 - CHẠY SELECT THỐNG KÊ */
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

/* 04A. TRUY VẤN 4 - XEM DỮ LIỆU MẪU */
SELECT ma_phieu_phat, loai_phat, so_tien, ngay_lap, trang_thai
FROM PHIEU_PHAT ORDER BY ma_phieu_phat;
GO

/* 04B. TRUY VẤN 4 - CHẠY SELECT THỐNG KÊ theo tháng nếu có phạt */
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

/* 05A. XÓA THAM SỐ - BỐN CA LỖI NHƯ BÁO CÁO */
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

/* 05B. XÓA THAM SỐ - CA ĐÚNG */
BEGIN TRY
    BEGIN TRANSACTION;
DECLARE @qtv VARCHAR(10) = (SELECT TOP (1) ma_nguoi_dung FROM dbo.NHAN_VIEN
                            WHERE chuc_vu = N'quản trị viên' AND trang_thai_lam_viec = N'đang làm'
                            ORDER BY ma_nguoi_dung);

-- Dựng tham số thử nghiệm
DELETE FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so = 'SO_NGAY_THU_NGHIEM';
INSERT INTO dbo.THAM_SO_HE_THONG (ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta)
VALUES ('SO_NGAY_THU_NGHIEM', 'tất cả', '7', N'ngày', N'Tham số dùng để demo DELETE');

-- Trước khi xóa: 1 dòng
SELECT * FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so = 'SO_NGAY_THU_NGHIEM';

EXEC dbo.sp_xoa_tham_so @ma_tham_so = 'SO_NGAY_THU_NGHIEM', @pham_vi_ap_dung = 'tất cả', @ma_nv_thuc_hien = @qtv;

-- Sau khi xóa: 0 dòng
SELECT * FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so = 'SO_NGAY_THU_NGHIEM';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 06A. LẬP PHIẾU MƯỢN - NĂM CA LỖI TRONG BÁO CÁO */
DECLARE @kq TABLE (ca NVARCHAR(30), ma_loi INT, thong_bao NVARCHAR(200));

-- lỗi 1: lập phiếu mượn sau hạn 
BEGIN TRY
    BEGIN TRANSACTION;

    SELECT *
    FROM THE_THU_VIEN
    WHERE ma_doc_gia = 'ND025';

    EXEC dbo.sp_lap_phieu_muon 'PMT_L1', 'ND025', 'ND003', 'TL006:1', '2026-12-05';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 1', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

-- lỗi 2: sách quá hạn chưa trả 
BEGIN TRY
    BEGIN TRANSACTION;

    SELECT pm.ma_doc_gia, ct.ma_tai_lieu,
       ct.han_tra, ct.ngay_tra_thuc_te
    FROM PHIEU_MUON pm
    JOIN CHI_TIET_PHIEU_MUON ct
        ON pm.ma_phieu_muon = ct.ma_phieu_muon
    WHERE pm.ma_doc_gia = 'ND012'
    AND ct.ngay_tra_thuc_te IS NULL
    AND ct.han_tra < '2026-12-05';

    EXEC dbo.sp_lap_phieu_muon 'PMT_L2', 'ND012', 'ND003', 'TL006:1', '2026-12-05';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 2', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

-- lỗi 3: vượt số cuốn tối đa 
BEGIN TRY
    BEGIN TRANSACTION;

    -- Kiểm tra loại độc giả
    SELECT dbo.fn_c_loai_doc_gia('ND013') AS loai_doc_gia;

    -- Kiểm tra số cuốn đang mượn
    SELECT dbo.fn_so_sach_dang_muon('ND013') AS so_cuon_dang_muon;

    -- Kiểm tra hạn mức mượn
    SELECT *
    FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = 'SO_CUON_TOI_DA';

    EXEC dbo.sp_lap_phieu_muon 'PMT_L3', 'ND013', 'ND003',
        'TL006:1,TL008:1,TL009:2,TL010:1,TL011:1,TL014:1', '2026-12-05';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 3', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

-- lỗi 4: Không được phép mượn về
BEGIN TRY
    BEGIN TRANSACTION;

    SELECT bs.ma_tai_lieu, bs.so_thu_tu_ban_sao,
       tl.loai_tai_lieu, tl.trang_thai_phuc_vu,
       kv.loai_khu_vuc
    FROM BAN_SAO bs
    JOIN TAI_LIEU tl
        ON bs.ma_tai_lieu = tl.ma_tai_lieu
    JOIN KHU_VUC kv
        ON bs.ma_khu_vuc = kv.ma_khu_vuc
    WHERE bs.ma_tai_lieu = 'TL003'
    AND bs.so_thu_tu_ban_sao = 1;

    EXEC dbo.sp_lap_phieu_muon 'PMT_L4', 'ND013', 'ND003', 'TL003:1', '2026-12-05';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @kq VALUES (N'Lỗi 4', ERROR_NUMBER(), ERROR_MESSAGE());
END CATCH;

-- lỗi 5: Bản sao đang được mượn
BEGIN TRY
    BEGIN TRANSACTION;

    SELECT *
    FROM BAN_SAO
    WHERE ma_tai_lieu = 'TL001'
    AND so_thu_tu_ban_sao = 2;

    EXEC dbo.sp_lap_phieu_muon 'PMT_L5', 'ND013', 'ND003', 'TL001:2', '2026-12-05';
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

/* 06B. LẬP PHIẾU MƯỢN - CA ĐÚNG  */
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
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 07A. HÀM PHẠT - BA CA LỖI, PASS 49 */
BEGIN TRY
 DECLARE @p_null DECIMAL(18,0) = dbo.fn_phat_tam_tinh(NULL);
 DECLARE @p_rong DECIMAL(18,0) = dbo.fn_phat_tam_tinh('   ');
 DECLARE @p_khong_ton_tai DECIMAL(18,0) = dbo.fn_phat_tam_tinh('ND999');
 SELECT @p_null AS ket_qua_null, @p_rong AS ket_qua_rong, @p_khong_ton_tai AS ket_qua_khong_ton_tai;
 IF NOT (@p_null = -1 AND @p_rong = -1 AND @p_khong_ton_tai = -1)
  THROW 51998, N'Sai kết quả mong đợi cho ca lỗi fn_phat_tam_tinh.', 1;
 PRINT N'PASS 49: fn_phat_tam_tinh ca lỗi trả về -1';
END TRY
BEGIN CATCH
 THROW;
END CATCH;
GO

/* 07B. HÀM PHẠT - HAI CA ĐÚNG, PASS 50 NHƯ BÁO CÁO */

-- dữ liệu đầu vào 
SELECT ct.ma_tai_lieu,
       ct.han_tra,
       tl.gia_bia,
       DATEDIFF(DAY, ct.han_tra, GETDATE()) AS so_ngay_qua_han
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm
    ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN TAI_LIEU tl
    ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ma_doc_gia = 'ND012'
AND ct.ngay_tra_thuc_te IS NULL;
-- tính
BEGIN TRY
 DECLARE @p_qua_han DECIMAL(18,0) = dbo.fn_phat_tam_tinh('ND012');
 DECLARE @p_khong_qua_han DECIMAL(18,0) = dbo.fn_phat_tam_tinh('ND004');
 DECLARE @ky_vong_nd012 DECIMAL(18,0) = DATEDIFF(DAY, '2026-10-15', CAST(GETDATE() AS DATE)) * 2000;
 SELECT @p_qua_han AS phat_nd012, @ky_vong_nd012 AS ky_vong_nd012, @p_khong_qua_han AS phat_nd004;
 IF NOT (@p_qua_han = @ky_vong_nd012 AND @p_khong_qua_han = 0)
  THROW 51998, N'Sai kết quả mong đợi cho ca đúng fn_phat_tam_tinh.', 1;
 PRINT N'PASS 50: fn_phat_tam_tinh ca đúng hợp lệ';
END TRY
BEGIN CATCH
 THROW;
END CATCH;
GO


/* 08A. ĐĂNG KÝ ĐỘC GIẢ - XEM DỮ LIỆU TRƯỚC KHI THỬ */
-- Dữ liệu trước khi kiểm thử
SELECT COUNT(*) AS so_nguoi_dung, MAX(ma_nguoi_dung) AS ma_lon_nhat FROM NGUOI_DUNG;
SELECT COUNT(*) AS so_the, MAX(so_the) AS the_lon_nhat FROM THE_THU_VIEN;
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so = 'THOI_HAN_THE';
GO

/* 08B1. ĐĂNG KÝ - EMAIL TRÙNG */
-- tìm email 
SELECT ma_nguoi_dung, ho, ten, email
FROM NGUOI_DUNG
WHERE email = 'trinh.vu.nd011@libms.edu.vn';

BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND003', @ho = 'Lê', @ten = 'An',
     @email = 'trinh.vu.nd011@libms.edu.vn', @ten_dang_nhap = '2599001',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'sinh viên', @ma_dinh_danh = '2599001';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 08B2. ĐĂNG KÝ - MSSV TRÙNG */
SELECT *
FROM SINH_VIEN
WHERE mssv = '2510001';

BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND003', @ho = 'Lê', @ten = 'An',
     @email = 'an.le.pt1@libms.edu.vn', @ten_dang_nhap = '2599001',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'sinh viên', @ma_dinh_danh = '2510001';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 08B3. ĐĂNG KÝ - NGÀY SINH TƯƠNG LAI */
SELECT CAST(GETDATE() AS DATE) AS ngay_hien_tai,
       CAST('2030-01-01' AS DATE) AS ngay_sinh;

BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND003', @ho = 'Lê', @ten = 'An',
     @email = 'an.le.pt1@libms.edu.vn', @ten_dang_nhap = '2599001',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'sinh viên', @ma_dinh_danh = '2599001',
     @ngay_sinh = '2030-01-01';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 08B4. ĐĂNG KÝ - NHÂN VIÊN NGHỈ VIỆC */
SELECT ma_nguoi_dung, chuc_vu, trang_thai_lam_viec
FROM NHAN_VIEN
WHERE ma_nguoi_dung = 'ND010';

BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND010', @ho = 'Lê', @ten = 'An',
     @email = 'an.le.pt1@libms.edu.vn', @ten_dang_nhap = '2599001',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'sinh viên', @ma_dinh_danh = '2599001';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 08B5. ĐĂNG KÝ - SỐ ĐIỆN THOẠI SAI */
BEGIN TRY
    BEGIN TRANSACTION;
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND003', @ho = 'Lê', @ten = 'An',
     @email = 'loi.sdt.pt1@libms.edu.vn', @ten_dang_nhap = '2599009',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'sinh viên', @ma_dinh_danh = '2599009',
     @so_dien_thoai = 'abc123';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
SELECT COUNT(*) AS con_sot_lai FROM NGUOI_DUNG WHERE ten_dang_nhap = '2599009';
GO

/* 08B6. ĐĂNG KÝ - THIẾU CẤU HÌNH THỜI HẠN THẺ */
-- Kiểm tra trước khi xóa
SELECT * FROM THAM_SO_HE_THONG
WHERE ma_tham_so = 'THOI_HAN_THE';

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = 'THOI_HAN_THE';

    -- Chứng minh cấu hình không còn tồn tại
    SELECT * FROM THAM_SO_HE_THONG
    WHERE ma_tham_so = 'THOI_HAN_THE';

    EXEC dbo.sp_dang_ky_doc_gia
        @ma_nguoi_thuc_hien = 'ND003',
        @ho = 'Lê',
        @ten = 'An',
        @email = 'an.le.pt1@libms.edu.vn',
        @ten_dang_nhap = '2599001',
        @mat_khau = 'LibMS@2026',
        @loai_doc_gia = 'sinh viên',
        @ma_dinh_danh = '2599001';

    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT ERROR_MESSAGE();
END CATCH;

-- Chứng minh cấu hình đã được khôi phục
SELECT * FROM THAM_SO_HE_THONG
WHERE ma_tham_so = 'THOI_HAN_THE';
GO

/* 08C. ĐĂNG KÝ - BA LOẠI ĐỘC GIẢ VÀ SELECT KẾT QUẢ*/
BEGIN TRY
    BEGIN TRANSACTION;
-- ===== CÁC CA ĐÚNG =====

-- Sinh viên, đủ số điện thoại và địa chỉ
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND003', @ho = 'Lê',
     @ten_dem = 'Hoài', @ten = 'An',
     @email = 'an.le.pt1@libms.edu.vn', @ten_dang_nhap = '2599001',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'sinh viên', @ma_dinh_danh = '2599001',
     @gioi_tinh = 'nữ', @ngay_sinh = '2006-05-20',
     @don_vi = 'Khoa học và Kỹ thuật Máy tính', @lop = 'MT24KHM1',
     @nien_khoa = '2024-2028',
     @so_dien_thoai = '0912345678', @so_nha = '12', @duong = 'Lý Thường Kiệt',
     @phuong_xa = 'Phường 7', @tinh_thanh = 'Thành phố Hồ Chí Minh';

-- Giảng viên
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND003', @ho = 'Trần',
     @ten = 'Minh',
     @email = 'minh.tran.pt1@libms.edu.vn', @ten_dang_nhap = 'gv099',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'giảng viên', @ma_dinh_danh = 'GV099',
     @don_vi = 'Khoa học máy tính', @hoc_vi = 'thạc sĩ';

-- Nhân viên khác, không có số điện thoại và địa chỉ
EXEC dbo.sp_dang_ky_doc_gia @ma_nguoi_thuc_hien = 'ND001', @ho = 'Phạm', @ten = 'Lan',
     @email = 'lan.pham.pt1@libms.edu.vn', @ten_dang_nhap = 'nk099',
     @mat_khau = 'LibMS@2026', @loai_doc_gia = 'nhân viên khác',
     @ma_dinh_danh = 'NK099',
     @don_vi = 'Phòng Đào tạo';

-- Dữ liệu sau: mỗi độc giả đúng 1 lớp con , đúng 1 thẻ hạn 12 tháng 
SELECT nd.ma_nguoi_dung, nd.ten_dang_nhap, dg.ngay_dang_ky,
       (SELECT COUNT(*) FROM SINH_VIEN      x WHERE x.ma_nguoi_dung = nd.ma_nguoi_dung) AS la_sv,
       (SELECT COUNT(*) FROM GIANG_VIEN     x WHERE x.ma_nguoi_dung = nd.ma_nguoi_dung) AS la_gv,
       (SELECT COUNT(*) FROM NHAN_VIEN_KHAC x WHERE x.ma_nguoi_dung = nd.ma_nguoi_dung) AS la_nvk,
       t.so_the, t.ngay_cap, t.ngay_het_han, t.trang_thai
FROM NGUOI_DUNG nd
JOIN DOC_GIA      dg ON dg.ma_nguoi_dung = nd.ma_nguoi_dung
JOIN THE_THU_VIEN t  ON t.ma_doc_gia     = nd.ma_nguoi_dung
WHERE nd.email LIKE '%.pt1@libms.edu.vn'
ORDER BY nd.ma_nguoi_dung;

SELECT s.ma_nguoi_dung, s.so_dien_thoai
FROM NGUOI_DUNG_SDT s JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = s.ma_nguoi_dung
WHERE nd.email LIKE '%.pt1@libms.edu.vn';

SELECT d.*
FROM DIA_CHI_LIEN_HE d JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = d.ma_nguoi_dung
WHERE nd.email LIKE '%.pt1@libms.edu.vn';

-- Mật khẩu được băm: cùng mật khẩu với ND011 nên chuỗi băm giống nhau
SELECT ma_nguoi_dung, mat_khau_ma_hoa FROM NGUOI_DUNG
WHERE ten_dang_nhap IN ('2599001', '2510001');
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'Mã lỗi: ' + CAST(ERROR_NUMBER() AS NVARCHAR(10));
    PRINT ERROR_MESSAGE();
END CATCH;
GO

/* 09. KIỂM TRA KẾT THÚC DEMO */
SELECT @@TRANCOUNT AS so_giao_dich_dang_mo; -- Mong đợi 0.
GO
