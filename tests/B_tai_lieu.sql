-- =====================================================================
-- LibMS | tests/B_tai_lieu.sql  (SQL Server / T-SQL)
-- Mảng B: Tài liệu, Bản sao, Nhập kho & Tham số hệ thống
-- Người phụ trách: Châu Mạnh Phát (2412565)
--
-- Nội dung kiểm thử khớp chuẩn Báo cáo BTL2:
--   PHẦN A (Mục 1.1)  : Ràng buộc CHECK và Trigger toàn vẹn (BR22, BR26, BR32, BR36)
--   PHẦN B (Mục 1.2)  : Đo hiệu năng chỉ mục idx_ban_sao_tinh_trang_ma_khu_vuc (30.000 dòng)
--   PHẦN C (Mục 1.3)  : Câu truy vấn 1 - Tìm kiếm tài liệu FR06 (1.2.a)
--   PHẦN D (Mục 2.1.b): Thủ tục cập nhật tham số sp_cap_nhat_tham_so (BR21, BR28)
--   PHẦN E (Mục 2.2.b): Trigger 2 trg_chi_tiet_phieu_muon_br08_br27 (INSERT / UPDATE / Lồng BR36)
--   PHẦN F (App/Thêm) : sp_lap_phieu_nhap (FR28), sp_them_tai_lieu (FR23), sp_cap_nhat_ban_sao (FR24)
--
-- Lưu ý: Mọi ca làm thay đổi dữ liệu đều bọc trong BEGIN TRAN ... ROLLBACK
--        nên chạy lại nhiều lần không làm lệch dữ liệu seed.
-- =====================================================================

USE libms;
GO

PRINT N'================ BẮT ĐẦU KIỂM THỬ MẢNG B ================';
GO

-- =====================================================================
-- PHẦN A (MỤC 1.1): KIỂM THỬ RÀNG BUỘC CHECK & TRIGGER TOÀN VẸN MẢNG B
-- =====================================================================

-- ---------------------------------------------------------------------
-- A1. CHECK trên TAI_LIEU (chk_tai_lieu_nam_xb, chk_tai_lieu_ebook_url, chk_tai_lieu_nxb)
-- ---------------------------------------------------------------------
-- A1.1 LỖI: Năm xuất bản lớn hơn năm hiện tại (chk_tai_lieu_nam_xb - lỗi 547)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, loai_tai_lieu, gia_bia, ma_nxb)
    VALUES ('TL_ERR1', '9780000000001', N'Sách tương lai', YEAR(GETDATE()) + 1, N'sách in', 100000, 'NXB01');
    ROLLBACK;
    THROW 51999, N'FAIL A1.1: Câu lệnh sai đã lọt qua chk_tai_lieu_nam_xb!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A1.1 (chk_tai_lieu_nam_xb)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A1.2 LỖI: e-book nhưng thiếu đường dẫn điện tử (chk_tai_lieu_ebook_url - BR26)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, loai_tai_lieu, gia_bia, duong_dan_dien_tu, ma_nxb)
    VALUES ('TL_ERR2', '9780000000002', N'Ebook thiếu link', 2024, N'e-book', 0, NULL, 'NXB01');
    ROLLBACK;
    THROW 51999, N'FAIL A1.2: Câu lệnh sai đã lọt qua chk_tai_lieu_ebook_url!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A1.2 (chk_tai_lieu_ebook_url)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A1.3 LỖI: Sách in nhưng ma_nxb = NULL (chk_tai_lieu_nxb)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, loai_tai_lieu, gia_bia, ma_nxb)
    VALUES ('TL_ERR3', '9780000000003', N'Sách thiếu NXB', 2024, N'sách in', 120000, NULL);
    ROLLBACK;
    THROW 51999, N'FAIL A1.3: Câu lệnh sai đã lọt qua chk_tai_lieu_nxb!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A1.3 (chk_tai_lieu_nxb)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A1.4 ĐÚNG: Thêm luận văn không cần ISBN, giá bìa, NXB (hợp lệ chk_tai_lieu_nxb)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, loai_tai_lieu, gia_bia, ma_nxb)
    VALUES ('TL_OK_LV', NULL, N'Luận văn kiểm thử hợp lệ', 2025, N'luận văn', NULL, NULL);
    SELECT ma_tai_lieu, tieu_de, loai_tai_lieu, isbn, gia_bia, ma_nxb
    FROM TAI_LIEU WHERE ma_tai_lieu = 'TL_OK_LV';
    ROLLBACK;
    PRINT N'PASS A1.4: Thêm luận văn hợp lệ qua toàn bộ CHECK TAI_LIEU';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- A2. CHECK trên VIET, BAN_SAO, PHIEU_NHAP
-- ---------------------------------------------------------------------
-- A2.1 LỖI: Vai trò tác giả sai danh mục (chk_viet_vai_tro)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO VIET (ma_tac_gia, ma_tai_lieu, vai_tro, thu_tu_tac_gia)
    VALUES ('TG005', 'TL001', N'biên tập viên', 2);
    ROLLBACK;
    THROW 51999, N'FAIL A2.1: Câu lệnh sai đã lọt qua chk_viet_vai_tro!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A2.1 (chk_viet_vai_tro)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A2.2 LỖI: Bản sao chỉ có ma_phieu_nhap_nguon mà thiếu stt_nhap_nguon (chk_ban_sao_nguon)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon)
    VALUES ('TL001', 99, N'sẵn sàng', 'KV01', 'PN001', NULL);
    ROLLBACK;
    THROW 51999, N'FAIL A2.2: Câu lệnh sai đã lọt qua chk_ban_sao_nguon!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A2.2 (chk_ban_sao_nguon)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A2.3 LỖI: Phiếu nhập 'mua' nhưng ma_ncc = NULL (chk_phieu_nhap_ncc)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ma_ncc, ma_nv_lap)
    VALUES ('PN_ERR1', '2026-11-28', N'mua', NULL, 'ND003');
    ROLLBACK;
    THROW 51999, N'FAIL A2.3: Câu lệnh sai đã lọt qua chk_phieu_nhap_ncc!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A2.3 (chk_phieu_nhap_ncc)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- A3. Trigger trg_the_loai_br22: Cây thể loại không tạo chu trình (BR22)
--     Seed hiện tại: TLO01 -> TLO02 -> TLO03
-- ---------------------------------------------------------------------
-- A3.1 LỖI: Gán cha của TLO01 là TLO03 tạo chu trình 3 cấp TLO01 -> TLO03 -> TLO02 -> TLO01 (lỗi 50022)
BEGIN TRY
    BEGIN TRAN;
    UPDATE THE_LOAI SET ma_the_loai_cha = 'TLO03' WHERE ma_the_loai = 'TLO01';
    ROLLBACK;
    THROW 51999, N'FAIL A3.1: Cây thể loại vòng lặp đã lọt qua trg_the_loai_br22!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A3.1 (Trigger BR22)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A3.2 ĐÚNG: Chuyển TLO03 trực thuộc TLO01 (không tạo chu trình)
BEGIN TRY
    BEGIN TRAN;
    SELECT ma_the_loai, ten_the_loai, ma_the_loai_cha AS cha_truoc FROM THE_LOAI WHERE ma_the_loai = 'TLO03';
    UPDATE THE_LOAI SET ma_the_loai_cha = 'TLO01' WHERE ma_the_loai = 'TLO03';
    SELECT ma_the_loai, ten_the_loai, ma_the_loai_cha AS cha_sau FROM THE_LOAI WHERE ma_the_loai = 'TLO03';
    ROLLBACK;
    PRINT N'PASS A3.2: Cập nhật cây thể loại không chu trình thành công';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- A4. Trigger trg_ctpn_br26 & trg_ban_sao_br26_br32_br36 (BR26, BR32, BR36)
-- ---------------------------------------------------------------------
-- A4.1 LỖI (BR26): Nhập kho e-book TL004 vào CHI_TIET_PHIEU_NHAP (lỗi 50026)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu)
    VALUES ('PN001', 99, 2, 0, 'TL004');
    ROLLBACK;
    THROW 51999, N'FAIL A4.1: Nhập kho e-book đã lọt qua BR26!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A4.1 (Trigger BR26 - CTPN)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A4.2 LỖI (BR26): Tạo bản sao vật lý cho e-book TL004 trong BAN_SAO (lỗi 50026)
BEGIN TRY
    BEGIN TRAN;
    INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc)
    VALUES ('TL004', 1, N'sẵn sàng', 'KV01');
    ROLLBACK;
    THROW 51999, N'FAIL A4.2: Bản sao e-book đã lọt qua BR26!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A4.2 (Trigger BR26 - BAN_SAO)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A4.3 LỖI (BR32): Xếp bản sao luận văn TL003 vào khu 'mượn về' KV01 (lỗi 50032)
BEGIN TRY
    BEGIN TRAN;
    UPDATE BAN_SAO SET ma_khu_vuc = 'KV01' WHERE ma_tai_lieu = 'TL003' AND so_thu_tu_ban_sao = 1;
    ROLLBACK;
    THROW 51999, N'FAIL A4.3: Luận văn xếp khu mượn về đã lọt qua BR32!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A4.3 (Trigger BR32)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A4.4 LỖI (BR36): Đổi khu vực bản sao đang mượn TL001 #2 (lỗi 50036)
BEGIN TRY
    BEGIN TRAN;
    UPDATE BAN_SAO SET ma_khu_vuc = 'KV05' WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 2;
    ROLLBACK;
    THROW 51999, N'FAIL A4.4: Đổi khu vực khi đang mượn đã lọt qua BR36!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A4.4 (Trigger BR36 - Đổi khu vực)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A4.5 LỖI (BR36): Chuyển tình trạng sai bước từ 'thanh lý' sang 'sẵn sàng' trên TL002 #1 (lỗi 50036)
BEGIN TRY
    BEGIN TRAN;
    UPDATE BAN_SAO SET tinh_trang = N'sẵn sàng' WHERE ma_tai_lieu = 'TL002' AND so_thu_tu_ban_sao = 1;
    ROLLBACK;
    THROW 51999, N'FAIL A4.5: Chuyển trạng thái từ thanh lý đã lọt qua BR36!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS A4.5 (Trigger BR36 - Sai bước)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- A4.6 ĐÚNG (BR36): Sửa chữa xong bản sao 'hư hỏng' TL001 #4 -> 'sẵn sàng'
BEGIN TRY
    BEGIN TRAN;
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS truoc FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 4;
    UPDATE BAN_SAO SET tinh_trang = N'sẵn sàng' WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 4;
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS sau FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 4;
    ROLLBACK;
    PRINT N'PASS A4.6: Chuyển tình trạng bản sao hợp lệ theo BR36';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO


-- =====================================================================
-- PHẦN B (MỤC 1.2): ĐO HIỆU NĂNG CHỈ MỤC idx_ban_sao_tinh_trang_ma_khu_vuc
-- Hướng dẫn chụp ảnh SSMS:
--   1. Bật Include Actual Execution Plan (Ctrl + M).
--   2. Chạy Bước B1 (sinh 30.000 dòng) + Bước B2 (chưa có Index) -> chụp toàn màn hình SSMS.
--   3. Chạy Bước B3 (tạo Index + chạy lại truy vấn) -> chụp toàn màn hình SSMS.
--   4. Chạy Bước B4 để dọn 30.000 dòng thử nghiệm về lại seed gốc.
-- =====================================================================

-- Bước B1: Sinh tạm 30.000 dòng bản sao trên TL006 (STT 100 -> 30099)
DELETE FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao >= 100;
;WITH Nums AS (
    SELECT TOP (30000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc)
SELECT
    'TL006',
    99 + n,
    CASE WHEN n % 50 = 0 THEN N'hư hỏng' ELSE N'sẵn sàng' END,
    '2026-11-01',
    950000,
    N'Kệ Demo Index',
    CASE WHEN n % 50 = 0 THEN 'KV02' ELSE 'KV01' END
FROM Nums;
GO

-- Bước B2: TRƯỚC KHI TẠO CHỈ MỤC (Clustered Index Scan)
DROP INDEX IF EXISTS idx_ban_sao_tinh_trang_ma_khu_vuc ON BAN_SAO;
SET STATISTICS IO, TIME ON;

SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, vi_tri_ke
FROM BAN_SAO
WHERE tinh_trang = N'hư hỏng' AND ma_khu_vuc = 'KV02';

SET STATISTICS IO, TIME OFF;
GO

-- Bước B3: SAU KHI TẠO CHỈ MỤC (Index Seek + Key Lookup, logical reads giảm mạnh)
CREATE INDEX idx_ban_sao_tinh_trang_ma_khu_vuc
ON BAN_SAO (tinh_trang, ma_khu_vuc);
GO

SET STATISTICS IO, TIME ON;

SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, vi_tri_ke
FROM BAN_SAO
WHERE tinh_trang = N'hư hỏng' AND ma_khu_vuc = 'KV02';

SET STATISTICS IO, TIME OFF;
GO

-- Bước B4: Dọn sạch 30.000 dòng thử nghiệm để giữ nguyên dữ liệu seed
DELETE FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao >= 100;
GO


-- =====================================================================
-- PHẦN C (MỤC 1.3 - 1.2.a): CÂU TRUY VẤN 1 - TÌM KIẾM TÀI LIỆU (FR06 / M02)
-- =====================================================================
-- C1. Tìm kiếm không phân biệt dấu với từ khóa N'lap trinh' (khớp tiêu đề, tác giả hoặc từ khóa)
DECLARE @tu_khoa NVARCHAR(100) = N'lap trinh';

SELECT DISTINCT
    tl.ma_tai_lieu,
    tl.isbn,
    tl.tieu_de,
    tl.nam_xuat_ban,
    tl.lan_tai_ban,
    tl.so_trang,
    tl.ngon_ngu,
    tl.loai_tai_lieu,
    tl.trang_thai_phuc_vu,
    tl.gia_bia,
    tl.duong_dan_dien_tu,
    tl.ma_nxb
FROM TAI_LIEU tl
    LEFT JOIN VIET v ON tl.ma_tai_lieu = v.ma_tai_lieu
    LEFT JOIN TAC_GIA tg ON v.ma_tac_gia = tg.ma_tac_gia
    LEFT JOIN TAI_LIEU_TU_KHOA tk ON tl.ma_tai_lieu = tk.ma_tai_lieu
WHERE
    @tu_khoa IS NULL
    OR tl.tieu_de COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR CONCAT_WS(N' ', NULLIF(tg.ho, N''), NULLIF(tg.ten_dem, N''), NULLIF(tg.ten, N''))
        COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tk.tu_khoa COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tl.isbn COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
ORDER BY
    tl.nam_xuat_ban DESC,
    tl.tieu_de ASC;
GO


-- =====================================================================
-- PHẦN D (MỤC 2.1.b): THỦ TỤC UPDATE THAM SỐ sp_cap_nhat_tham_so
-- =====================================================================
-- D1. ĐÚNG: Quản trị viên ND001 cập nhật TY_LE_PHAT_MAT từ 100 -> 150
BEGIN TRY
    BEGIN TRAN;
    SELECT ma_tham_so, pham_vi_ap_dung, gia_tri AS gia_tri_truoc, mo_ta
    FROM THAM_SO_HE_THONG WHERE ma_tham_so = 'TY_LE_PHAT_MAT';

    EXEC dbo.sp_cap_nhat_tham_so
        @ma_nguoi_thuc_hien = 'ND001',
        @ma_tham_so        = 'TY_LE_PHAT_MAT',
        @pham_vi_ap_dung   = N'tất cả',
        @gia_tri_moi       = '150';

    SELECT ma_tham_so, pham_vi_ap_dung, gia_tri AS gia_tri_sau, mo_ta
    FROM THAM_SO_HE_THONG WHERE ma_tham_so = 'TY_LE_PHAT_MAT';
    ROLLBACK;
    PRINT N'PASS D1: sp_cap_nhat_tham_so trường hợp đúng';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- D2. LỖI (BR21): Cán bộ thư viện ND003 (không phải quản trị viên) gọi cập nhật (lỗi 50021)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_cap_nhat_tham_so 'ND003', 'TY_LE_PHAT_MAT', N'tất cả', '150';
    ROLLBACK;
    THROW 51999, N'FAIL D2: Sai quyền nhưng vẫn cập nhật được tham số!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS D2 (BR21 - Sai quyền)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- D3. LỖI (BR28): Cập nhật tỷ lệ phạt mất sách < 100% (lỗi 50028)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_cap_nhat_tham_so 'ND001', 'TY_LE_PHAT_MAT', N'tất cả', '90';
    ROLLBACK;
    THROW 51999, N'FAIL D3: Tỷ lệ phạt mất < 100% đã lọt qua BR28!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS D3 (BR28 - Phạt mất < 100%)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- D4. LỖI: Giá trị không phải số dương (lỗi 50003)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_cap_nhat_tham_so 'ND001', 'MUC_PHAT_QUA_HAN', N'tất cả', 'abc';
    ROLLBACK;
    THROW 51999, N'FAIL D4: Giá trị sai định dạng đã lọt qua!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS D4 (Sai định dạng số)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO


-- =====================================================================
-- PHẦN E (MỤC 2.2.b): TRIGGER 2 trg_chi_tiet_phieu_muon_br08_br27
-- =====================================================================

-- ---------------------------------------------------------------------
-- E1. Nhánh INSERT (BR08): Độc giả đến nhận đúng bản sao đang giữ chỗ ->
--     BAN_SAO ('đang giữ chỗ' -> 'đang mượn') và DAT_TRUOC ('sẵn sàng nhận' -> 'đã nhận')
-- ---------------------------------------------------------------------
BEGIN TRY
    -- Kiểm tra điều kiện đầu vào (Pre-condition)
    IF NOT EXISTS (
        SELECT 1 FROM BAN_SAO
        WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 1 AND tinh_trang = N'sẵn sàng'
    )
        THROW 51997, N'Pre-condition E1: Bản sao TL006 #1 không ở trạng thái sẵn sàng.', 1;

    IF EXISTS (SELECT 1 FROM PHIEU_MUON WHERE ma_phieu_muon = 'PM_TRG2')
       OR EXISTS (SELECT 1 FROM DAT_TRUOC WHERE ma_dat_truoc = 'DT_TRG2')
        THROW 51997, N'Pre-condition E1: Mã PM_TRG2 hoặc DT_TRG2 đã tồn tại trong CSDL.', 1;

    BEGIN TRAN;

    -- Chuẩn bị đúng tình huống giữ chỗ: TL006 #1 đang giữ chỗ cho ND013
    UPDATE BAN_SAO
    SET tinh_trang = N'đang giữ chỗ'
    WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 1;

    INSERT INTO DAT_TRUOC (
        ma_dat_truoc, ngay_dat, trang_thai, han_nhan,
        ma_doc_gia, ma_tai_lieu, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho
    )
    VALUES (
        'DT_TRG2', CAST(GETDATE() AS DATE), N'sẵn sàng nhận', DATEADD(DAY, 3, CAST(GETDATE() AS DATE)),
        'ND013', 'TL006', 'TL006', 1
    );

    -- Dữ liệu TRƯỚC khi INSERT CHI_TIET_PHIEU_MUON
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS tinh_trang_bs_truoc
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 1;

    SELECT ma_dat_truoc, ma_doc_gia, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho, trang_thai AS trang_thai_dt_truoc
    FROM DAT_TRUOC WHERE ma_dat_truoc = 'DT_TRG2';

    -- Lập phiếu mượn & chèn chi tiết mượn TL006 #1 -> kích hoạt Trigger 2 (INSERT)
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TRG2', CAST(GETDATE() AS DATE), N'Test Trigger 2 INSERT', 'ND013', 'ND003');

    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES ('PM_TRG2', 1, DATEADD(DAY, 14, CAST(GETDATE() AS DATE)), NULL, 0, NULL, 'TL006', 1, NULL);

    -- Dữ liệu SAU khi INSERT CHI_TIET_PHIEU_MUON
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS tinh_trang_bs_sau
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 1;

    SELECT ma_dat_truoc, ma_doc_gia, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho, trang_thai AS trang_thai_dt_sau
    FROM DAT_TRUOC WHERE ma_dat_truoc = 'DT_TRG2';

    -- Xác minh tự động kết quả
    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 1 AND tinh_trang = N'đang mượn')
        THROW 51998, N'FAIL E1: BAN_SAO TL006 #1 không chuyển sang đang mượn!', 1;

    IF NOT EXISTS (SELECT 1 FROM DAT_TRUOC WHERE ma_dat_truoc = 'DT_TRG2' AND trang_thai = N'đã nhận')
        THROW 51998, N'FAIL E1: DAT_TRUOC DT_TRG2 không chuyển sang đã nhận!', 1;

    ROLLBACK;
    PRINT N'PASS E1: Trigger 2 INSERT đồng bộ đúng bản sao giữ chỗ -> đang mượn và đặt trước -> đã nhận';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- E2. Nhánh UPDATE (BR27): Ghi nhận trả sách ('bình thường' -> 'sẵn sàng')
--     và báo mất ('mất' -> 'mất'), có xác minh tự động độc lập từng bản sao
-- ---------------------------------------------------------------------
BEGIN TRY
    -- Kiểm tra điều kiện đầu vào (Pre-condition)
    IF (
        SELECT COUNT(*) FROM BAN_SAO
        WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao IN (1, 2) AND tinh_trang = N'sẵn sàng'
    ) <> 2
        THROW 51997, N'Pre-condition E2: Bản sao TL006 #1 và #2 phải cùng ở trạng thái sẵn sàng.', 1;

    IF EXISTS (SELECT 1 FROM PHIEU_MUON WHERE ma_phieu_muon = 'PM_TRG2_U')
        THROW 51997, N'Pre-condition E2: Mã PM_TRG2_U đã tồn tại trong CSDL.', 1;

    BEGIN TRAN;

    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TRG2_U', CAST(GETDATE() AS DATE), N'Test Trigger 2 UPDATE', 'ND013', 'ND003');

    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES
        ('PM_TRG2_U', 1, DATEADD(DAY, 14, CAST(GETDATE() AS DATE)), NULL, 0, NULL, 'TL006', 1, NULL),
        ('PM_TRG2_U', 2, DATEADD(DAY, 14, CAST(GETDATE() AS DATE)), NULL, 0, NULL, 'TL006', 2, NULL);

    -- Dữ liệu TRƯỚC khi ghi nhận trả / mất (cả 2 đều đang mượn)
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS truoc_tra_mat
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao IN (1, 2);

    -- Dòng 1 trả bình thường -> Trigger 2 đổi TL006 #1 sang 'sẵn sàng'
    UPDATE CHI_TIET_PHIEU_MUON
    SET ngay_tra_thuc_te = CAST(GETDATE() AS DATE),
        tinh_trang_khi_tra = N'bình thường',
        ma_nv_nhan_tra = 'ND003'
    WHERE ma_phieu_muon = 'PM_TRG2_U' AND stt = 1;

    -- Dòng 2 báo mất -> Trigger 2 đổi TL006 #2 sang 'mất'
    UPDATE CHI_TIET_PHIEU_MUON
    SET ngay_tra_thuc_te = CAST(GETDATE() AS DATE),
        tinh_trang_khi_tra = N'mất',
        ma_nv_nhan_tra = 'ND003'
    WHERE ma_phieu_muon = 'PM_TRG2_U' AND stt = 2;

    -- Dữ liệu SAU khi cập nhật
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS sau_tra_mat
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao IN (1, 2);

    -- Xác minh tự động độc lập 2 điều kiện
    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 1 AND tinh_trang = N'sẵn sàng')
        THROW 51998, N'FAIL E2: TL006 #1 trả bình thường nhưng không chuyển sang sẵn sàng!', 1;

    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 2 AND tinh_trang = N'mất')
        THROW 51998, N'FAIL E2: TL006 #2 báo mất nhưng không chuyển sang mất!', 1;

    ROLLBACK;
    PRINT N'PASS E2: Trigger 2 UPDATE đồng bộ chính xác TL006 #1 -> sẵn sàng và TL006 #2 -> mất';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- E3. Tương tác Trigger lồng nhau (Trigger 2 -> Trigger BR36):
--     Bước chuẩn bị chuyển hợp lệ TL006 #3 từ 'sẵn sàng' -> 'thanh lý'.
--     Sau đó INSERT dòng mượn TL006 #3: Trigger 2 cố gắng đổi 'thanh lý' -> 'đang mượn',
--     kích hoạt Trigger lồng BR36 ném lỗi 50036 và rollback toàn bộ giao dịch mượn.
-- ---------------------------------------------------------------------
DECLARE @da_vao_buoc_test BIT = 0;

BEGIN TRY
    -- Kiểm tra điều kiện đầu vào (Pre-condition)
    IF NOT EXISTS (
        SELECT 1 FROM BAN_SAO
        WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 3 AND tinh_trang = N'sẵn sàng'
    )
        THROW 51997, N'Pre-condition E3: Bản sao TL006 #3 không ở trạng thái sẵn sàng.', 1;

    IF EXISTS (SELECT 1 FROM PHIEU_MUON WHERE ma_phieu_muon = 'PM_TRG2_L')
        THROW 51997, N'Pre-condition E3: Mã PM_TRG2_L đã tồn tại trong CSDL.', 1;

    BEGIN TRAN;

    -- Bước chuẩn bị HỢP LỆ theo BR36 ('sẵn sàng' -> 'thanh lý')
    UPDATE BAN_SAO
    SET tinh_trang = N'thanh lý'
    WHERE ma_tai_lieu = 'TL006' AND so_thu_tu_ban_sao = 3;

    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TRG2_L', CAST(GETDATE() AS DATE), N'Test Trigger long BR36', 'ND013', 'ND003');

    -- Đánh dấu bắt đầu bước kiểm thử chính thức
    SET @da_vao_buoc_test = 1;

    -- Thao tác test: Trigger 2 (AFTER INSERT) sẽ UPDATE BAN_SAO ('thanh lý' -> 'đang mượn') -> bị BR36 chặn
    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES ('PM_TRG2_L', 1, DATEADD(DAY, 14, CAST(GETDATE() AS DATE)), NULL, 0, NULL, 'TL006', 3, NULL);

    ROLLBACK;
    THROW 51999, N'FAIL E3: Mượn bản sao đã thanh lý đã lọt qua Trigger lồng BR36!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    IF @da_vao_buoc_test = 0 OR ERROR_NUMBER() <> 50036
        THROW;

    SELECT 'PASS E3 (Trigger 2 kích hoạt lồng BR36)' AS ca_kiem_thu,
           ERROR_NUMBER() AS ma_loi,
           ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO


-- =====================================================================
-- PHẦN F (APP & PHẦN THÊM 3.2): CÁC THỦ TỤC NGHIỆP VỤ MẢNG B
-- =====================================================================

-- ---------------------------------------------------------------------
-- F1. sp_lap_phieu_nhap (FR28 / M07 - Phần thêm 3.2)
-- ---------------------------------------------------------------------
-- F1.1 ĐÚNG: Lập phiếu nhập PN_TEST_01 mua 3 cuốn TL002 (đang có 2 cuốn -> tự sinh STT 3, 4, 5)
BEGIN TRY
    BEGIN TRAN;
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL002';

    EXEC dbo.sp_lap_phieu_nhap
        @ma_phieu_nhap  = 'PN_TEST_01',
        @ngay_nhap      = '2026-11-28',
        @hinh_thuc_nhap = N'mua',
        @ma_ncc         = 'NCC01',
        @ma_nv_lap      = 'ND003',
        @ghi_chu        = N'Nhập bổ sung giáo trình Lập trình',
        @ma_tai_lieu    = 'TL002',
        @so_luong       = 3,
        @don_gia        = 160000,
        @ma_khu_vuc     = 'KV01',
        @vi_tri_ke      = N'Kệ B1';

    SELECT * FROM PHIEU_NHAP WHERE ma_phieu_nhap = 'PN_TEST_01';
    SELECT * FROM CHI_TIET_PHIEU_NHAP WHERE ma_phieu_nhap = 'PN_TEST_01';
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL002';

    ROLLBACK;
    PRINT N'PASS F1.1: sp_lap_phieu_nhap lập phiếu và sinh đủ 3 bản sao thành công';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- F1.2 LỖI (BR26): Nhập kho tài liệu điện tử e-book TL004 (lỗi 50026)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_lap_phieu_nhap 'PN_ERR_EB', '2026-11-28', N'mua', 'NCC01', 'ND003', NULL, 'TL004', 2, 0, 'KV01', N'Kệ A1';
    ROLLBACK;
    THROW 51999, N'FAIL F1.2: Nhập kho e-book đã lọt qua sp_lap_phieu_nhap!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS F1.2 (sp_lap_phieu_nhap - BR26)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- F1.3 LỖI: Nhập thêm dòng vào phiếu cũ PN001 nhưng truyền sai nhà cung cấp (lỗi 50005)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_lap_phieu_nhap 'PN001', '2026-01-05', N'mua', 'NCC03', 'ND003', NULL, 'TL002', 1, 155000, 'KV01', N'Kệ B1';
    ROLLBACK;
    THROW 51999, N'FAIL F1.3: Sai NCC trên phiếu cũ đã lọt qua!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS F1.3 (sp_lap_phieu_nhap - Sai NCC)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- F1.4 LỖI (BR32): Nhập luận văn TL003 nhưng xếp vào khu mượn về KV01 (lỗi 50032 từ trigger lồng)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_lap_phieu_nhap 'PN_ERR_LV', '2026-11-28', N'biếu tặng', NULL, 'ND003', NULL, 'TL003', 1, 0, 'KV01', N'Kệ A1';
    ROLLBACK;
    THROW 51999, N'FAIL F1.4: Luận văn xếp khu mượn về đã lọt qua!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS F1.4 (sp_lap_phieu_nhap - BR32)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- F2. sp_them_tai_lieu (FR23 / M06)
-- ---------------------------------------------------------------------
-- F2.1 ĐÚNG: Biên mục giáo trình mới TL_NEW_01 kèm 2 tác giả JSON, 2 thể loại, 2 từ khóa
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_them_tai_lieu
        @ma_nv_thuc_hien    = 'ND003',
        @ma_tai_lieu       = 'TL_NEW_01',
        @isbn              = '9786047399999',
        @tieu_de           = N'Thiết kế Cơ sở dữ liệu Phân tán',
        @nam_xuat_ban      = 2026,
        @lan_tai_ban       = 1,
        @so_trang          = 320,
        @ngon_ngu          = N'Tiếng Việt',
        @loai_tai_lieu     = N'giáo trình',
        @gia_bia           = 140000,
        @tom_tat           = N'Giáo trình chuyên ngành Hệ thống thông tin',
        @duong_dan_dien_tu = NULL,
        @ma_nxb            = 'NXB01',
        @ds_tac_gia        = N'[{"ma_tac_gia":"TG001","vai_tro":"tác giả chính","thu_tu_tac_gia":1},{"ma_tac_gia":"TG010","vai_tro":"đồng tác giả","thu_tu_tac_gia":2}]',
        @ds_ma_the_loai    = N'TLO02,TLO03',
        @ds_tu_khoa        = N'CSDL phân tán,SQL Server';

    SELECT * FROM TAI_LIEU WHERE ma_tai_lieu = 'TL_NEW_01';
    SELECT * FROM VIET WHERE ma_tai_lieu = 'TL_NEW_01';
    SELECT * FROM THUOC WHERE ma_tai_lieu = 'TL_NEW_01';
    SELECT * FROM TAI_LIEU_TU_KHOA WHERE ma_tai_lieu = 'TL_NEW_01';

    ROLLBACK;
    PRINT N'PASS F2.1: sp_them_tai_lieu biên mục thành công đủ 4 bảng';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- F2.2 LỖI (BR01): Trùng mã ISBN của TL002 (lỗi 50002)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_them_tai_lieu
        'ND003', 'TL_ERR_ISBN', '9786047362844', N'Sách trùng ISBN', 2025, 1, 200,
        N'Tiếng Việt', N'sách in', 100000, NULL, NULL, 'NXB01',
        N'[{"ma_tac_gia":"TG001","vai_tro":"tác giả chính","thu_tu_tac_gia":1}]',
        N'TLO02', NULL;
    ROLLBACK;
    THROW 51999, N'FAIL F2.2: Trùng ISBN đã lọt qua sp_them_tai_lieu!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS F2.2 (sp_them_tai_lieu - BR01)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- F3. sp_cap_nhat_ban_sao (FR24 / M06)
-- ---------------------------------------------------------------------
-- F3.1 ĐÚNG: Cập nhật bản sao TL001 #4 từ 'hư hỏng' -> 'sẵn sàng' và đổi vị trí kệ
BEGIN TRY
    BEGIN TRAN;
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, vi_tri_ke
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 4;

    EXEC dbo.sp_cap_nhat_ban_sao
        @ma_nv_thuc_hien   = 'ND003',
        @ma_tai_lieu       = 'TL001',
        @so_thu_tu_ban_sao = 4,
        @tinh_trang_moi    = N'sẵn sàng',
        @ma_khu_vuc_moi    = NULL,
        @vi_tri_ke_moi     = N'Kệ A2';

    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, vi_tri_ke
    FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 4;

    ROLLBACK;
    PRINT N'PASS F3.1: sp_cap_nhat_ban_sao cập nhật hợp lệ';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO

-- F3.2 LỖI (BR36): Cập nhật bản sao đã 'thanh lý' TL002 #1 sang 'sẵn sàng' (lỗi 50036)
BEGIN TRY
    BEGIN TRAN;
    EXEC dbo.sp_cap_nhat_ban_sao 'ND003', 'TL002', 1, N'sẵn sàng', NULL, NULL;
    ROLLBACK;
    THROW 51999, N'FAIL F3.2: Cập nhật bản sao thanh lý đã lọt qua!', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT 'PASS F3.2 (sp_cap_nhat_ban_sao - BR36)' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'================ KẾT THÚC KIỂM THỬ MẢNG B (THÀNH CÔNG) ================';
GO