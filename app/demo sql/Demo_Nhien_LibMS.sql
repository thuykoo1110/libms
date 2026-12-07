USE libms;
GO

/* KIỂM TRA CSDL VÀ CÁC ĐỐI TƯỢNG CẦN DEMO (PHẦN PHỤ TRÁCH CỦA NHIÊN) */
SELECT DB_NAME() AS csdl, CAST(GETDATE() AS DATE) AS ngay_may_chu;
SELECT x.ten, o.type_desc,
       CASE WHEN o.object_id IS NULL THEN N'THIẾU' ELSE N'ĐÃ CÓ' END AS tinh_trang
FROM (VALUES ('fn_phat_tam_tinh'),
             ('fn_dem_ban_sao_kha_dung_the_loai'),
             ('fn_so_ngay_qua_han'),
             ('sp_tim_lai_ban_sao')) x(ten)
LEFT JOIN sys.objects o ON o.object_id = OBJECT_ID('dbo.' + x.ten);
SELECT COUNT(*) AS so_nguoi_dung FROM NGUOI_DUNG;
SELECT COUNT(*) AS so_ban_sao FROM BAN_SAO;
SELECT COUNT(*) AS so_chi_tiet_muon FROM CHI_TIET_PHIEU_MUON;
SELECT COUNT(*) AS so_dat_truoc FROM DAT_TRUOC;
SELECT COUNT(*) AS so_ca_truc FROM CA_TRUC;
GO

/* 01A. KIỂM TRA 5 CHỈ MỤC ĐÃ TẠO (MỤC 1.2.a VÀ 1.2.b) */
SELECT OBJECT_NAME(i.object_id) AS ten_bang,
       i.name AS ten_chi_muc,
       i.type_desc AS loai_chi_muc,
       i.has_filter,
       i.filter_definition
FROM sys.indexes i
WHERE i.name IN (
    'idx_nguoi_dung_ten_ho',
    'idx_dat_truoc_hang_doi',
    'idx_ctpm_chua_tra_han_tra',
    'idx_ban_sao_tinh_trang_ma_khu_vuc',
    'ix_ca_truc_ngay_truc'
)
ORDER BY ten_bang, ten_chi_muc;
-- Kỳ vọng: đủ 5 chỉ mục thuộc 1.2.a (NGUOI_DUNG, DAT_TRUOC, CHI_TIET_PHIEU_MUON) và 1.2.b (BAN_SAO, CA_TRUC).
GO

/* 01.1. DEMO CHỈ MỤC 1 (1.2.a): NGUOI_DUNG */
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
    SELECT ma_nguoi_dung, ho, ten_dem, ten, email
    FROM NGUOI_DUNG
    WHERE ten = 'Sơn' AND ho = 'Hoàng'
    OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX idx_nguoi_dung_ten_ho
    ON NGUOI_DUNG (ten, ho);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_nguoi_dung_ten_ho';
    SELECT ma_nguoi_dung, ho, ten_dem, ten, email
    FROM NGUOI_DUNG
    WHERE ten = 'Sơn' AND ho = 'Hoàng'
    OPTION (RECOMPILE);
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

/* 01.2. DEMO CHỈ MỤC 2 (1.2.a): DAT_TRUOC */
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
    SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai
    FROM DAT_TRUOC
    WHERE ma_tai_lieu = 'TL001' AND trang_thai = 'đang chờ'
    ORDER BY ngay_dat
    OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE INDEX idx_dat_truoc_hang_doi
    ON DAT_TRUOC (ma_tai_lieu, trang_thai, ngay_dat, ma_dat_truoc);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_dat_truoc_hang_doi';
    SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai
    FROM DAT_TRUOC
    WHERE ma_tai_lieu = 'TL001' AND trang_thai = 'đang chờ'
    ORDER BY ngay_dat
    OPTION (RECOMPILE);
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

/* 01.3. DEMO CHỈ MỤC 3 (1.2.a): CHI_TIET_PHIEU_MUON */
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
    SELECT ma_phieu_muon, stt, han_tra
    FROM CHI_TIET_PHIEU_MUON
    WHERE ngay_tra_thuc_te IS NULL AND han_tra < '2026-12-03'
    OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX idx_ctpm_chua_tra_han_tra
    ON CHI_TIET_PHIEU_MUON (han_tra)
    INCLUDE (ma_phieu_muon, ma_tai_lieu, so_thu_tu_ban_sao, ngay_tra_thuc_te)
    WHERE ngay_tra_thuc_te IS NULL;

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_ctpm_chua_tra_han_tra';
    SELECT ma_phieu_muon, stt, han_tra
    FROM CHI_TIET_PHIEU_MUON
    WHERE ngay_tra_thuc_te IS NULL AND han_tra < '2026-12-03'
    OPTION (RECOMPILE);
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

/* 01.4. DEMO CHỈ MỤC 4 (1.2.b): BAN_SAO */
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
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc
    FROM BAN_SAO
    WHERE tinh_trang = 'hư hỏng' AND ma_khu_vuc = 'KV02'
    OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX idx_ban_sao_tinh_trang_ma_khu_vuc
    ON BAN_SAO (tinh_trang, ma_khu_vuc);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO idx_ban_sao_tinh_trang_ma_khu_vuc';
    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc
    FROM BAN_SAO
    WHERE tinh_trang = 'hư hỏng' AND ma_khu_vuc = 'KV02'
    OPTION (RECOMPILE);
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

/* 01.5. DEMO CHỈ MỤC 5 (1.2.b): CA_TRUC */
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
    SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc
    FROM CA_TRUC
    WHERE ngay_truc BETWEEN '2026-12-01' AND '2026-12-03'
    OPTION (RECOMPILE);
    SET STATISTICS IO OFF;
    SET STATISTICS TIME OFF;

    CREATE NONCLUSTERED INDEX ix_ca_truc_ngay_truc
    ON CA_TRUC (ngay_truc);

    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    PRINT N'SAU KHI TẠO ix_ca_truc_ngay_truc';
    SELECT ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc
    FROM CA_TRUC
    WHERE ngay_truc BETWEEN '2026-12-01' AND '2026-12-03'
    OPTION (RECOMPILE);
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

/* 02A. TRUY VẤN 2 (1.3.b) - XEM DỮ LIỆU ĐẦU VÀO CỦA ĐỘC GIẢ ND012 */
SELECT ma_phieu_muon, ngay_muon, ma_doc_gia, ma_nv_xu_ly
FROM PHIEU_MUON
WHERE ma_doc_gia = 'ND012'
ORDER BY ngay_muon DESC, ma_phieu_muon;

SELECT ct.ma_phieu_muon, ct.stt, ct.ma_tai_lieu, ct.so_thu_tu_ban_sao,
       ct.han_tra, ct.ngay_tra_thuc_te, ct.so_lan_gia_han, ct.tinh_trang_khi_tra
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
WHERE pm.ma_doc_gia = 'ND012'
ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon, ct.stt;
GO

/* 02B. TRUY VẤN 2 (1.3.b) - LỊCH SỬ MƯỢN CỦA ĐỘC GIẢ ND012 (FR09) */
DECLARE @ma_doc_gia VARCHAR(10) = 'ND012';

SELECT
    pm.ma_phieu_muon,
    ct.stt,
    pm.ngay_muon,
    ct.ma_tai_lieu,
    tl.tieu_de,
    ct.so_thu_tu_ban_sao,
    ct.han_tra,
    ct.ngay_tra_thuc_te,
    ct.so_lan_gia_han,
    ct.tinh_trang_khi_tra,
    dbo.fn_so_ngay_qua_han(ct.ma_phieu_muon, ct.stt) AS so_ngay_qua_han,
    CASE
        WHEN ct.ngay_tra_thuc_te IS NOT NULL THEN 'đã kết thúc'
        WHEN ct.han_tra < CAST(GETDATE() AS DATE) THEN 'quá hạn'
        ELSE 'đang mượn'
    END AS trang_thai_dong
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
WHERE pm.ma_doc_gia = @ma_doc_gia
ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon DESC, ct.stt ASC;
-- Kỳ vọng theo dữ liệu mẫu: PM002 (stt=1, TL001 #2, hạn 2026-10-15, chưa trả -> quá hạn).
GO

/* 03A. HÀM 1 (2.4.a) fn_phat_tam_tinh - BA ĐẦU VÀO KHÔNG HỢP LỆ */
SELECT dbo.fn_phat_tam_tinh(NULL) AS ket_qua_null,
       dbo.fn_phat_tam_tinh('   ') AS ket_qua_rong,
       dbo.fn_phat_tam_tinh('ND999') AS ket_qua_khong_ton_tai;
-- Theo dữ liệu mẫu: cả ba cột = -1.
GO

/* 03B. HÀM 1 (2.4.a) fn_phat_tam_tinh - XEM SÁCH CHƯA TRẢ, CẤU HÌNH VÀ GỌI HÀM */
SELECT pm.ma_doc_gia, ct.ma_phieu_muon, ct.stt, ct.han_tra,
       ct.ngay_tra_thuc_te, tl.gia_bia
FROM PHIEU_MUON pm
JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon = pm.ma_phieu_muon
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ma_doc_gia IN ('ND012', 'ND004') AND ct.ngay_tra_thuc_te IS NULL;

SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN';

SELECT CAST(GETDATE() AS DATE) AS ngay_tinh,
       dbo.fn_phat_tam_tinh('ND012') AS phat_nd012,
       dbo.fn_phat_tam_tinh('ND004') AS phat_nd004;
-- ND012: cộng từng cuốn quá hạn, mỗi cuốn áp trần giá bìa.
-- Với đúng dữ liệu mẫu, ngày 07/12/2026: ND012 = 106000; ND004 = 0.
-- Ngày thực tế lấy từ máy SQL Server; kết quả sẽ thay đổi theo ngày và dữ liệu.
GO

/* 04A. HÀM 2 (2.4.b) fn_dem_ban_sao_kha_dung_the_loai - BA ĐẦU VÀO KHÔNG HỢP LỆ */
SELECT dbo.fn_dem_ban_sao_kha_dung_the_loai(NULL) AS kq_null,
       dbo.fn_dem_ban_sao_kha_dung_the_loai('   ') AS kq_rong,
       dbo.fn_dem_ban_sao_kha_dung_the_loai('TL999') AS kq_khong_ton_tai;
-- Theo dữ liệu mẫu: cả ba cột = -1.
GO

/* 04B. HÀM 2 (2.4.b) fn_dem_ban_sao_kha_dung_the_loai - XEM CÂY THỂ LOẠI VÀ GỌI HÀM */
SELECT ma_the_loai, ten_the_loai, ma_the_loai_cha
FROM THE_LOAI
WHERE ma_the_loai IN ('TLO04', 'TLO05', 'TLO06')
ORDER BY ma_the_loai;

SELECT dbo.fn_dem_ban_sao_kha_dung_the_loai('TLO04') AS kq_cha_tlo04,
       dbo.fn_dem_ban_sao_kha_dung_the_loai('TLO05') AS kq_con_tlo05,
       dbo.fn_dem_ban_sao_kha_dung_the_loai('TLO06') AS kq_con_tlo06;
-- Theo dữ liệu mẫu: TLO04 = 17 (bao gồm cả thể loại con TLO05 = 4 và TLO06 = 12, cộng bản sao gắn trực tiếp TLO04).
GO

/* 05A. PHẦN THÊM 3 (sp_tim_lai_ban_sao) - CA LỖI 1: DÒNG MƯỢN KHÔNG BÁO MẤT (BR35) */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_tim_lai_ban_sao
        @ma_phieu_muon = 'PM001',
        @stt = 1,
        @ma_nv_xu_ly = 'ND003',
        @ngay_mang_tra = '2026-03-10',
        @ma_phieu_phat_qua_han = NULL;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
-- Kỳ vọng: lỗi 50035 (BR35: chỉ được tìm lại bản sao đối với dòng mượn đang báo mất).
GO

/* 05B. PHẦN THÊM 3 (sp_tim_lai_ban_sao) - CA LỖI 2: NGÀY MANG TRẢ NHỎ HƠN NGÀY MƯỢN (BR30) */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_tim_lai_ban_sao
        @ma_phieu_muon = 'PM006',
        @stt = 1,
        @ma_nv_xu_ly = 'ND003',
        @ngay_mang_tra = '2026-02-20',
        @ma_phieu_phat_qua_han = NULL;
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
-- Kỳ vọng: lỗi 50030 (BR30: ngày mang trả không được nhỏ hơn ngày mượn).
GO

/* 05C. PHẦN THÊM 3 (sp_tim_lai_ban_sao) - CA ĐÚNG: HỦY PHIẾU PHẠT MẤT, LẬP PHẠT QUÁ HẠN, PHÂN BỔ BẢN SAO */
IF @@TRANCOUNT <> 0
    THROW 51990, N'Hãy hoàn tất giao dịch đang mở trước khi chạy khối demo.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    PRINT N'TRƯỚC KHI GỌI sp_tim_lai_ban_sao (PM006, stt = 1)';
    SELECT ct.ma_phieu_muon, ct.stt, ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
           bs.ma_tai_lieu, bs.so_thu_tu_ban_sao, bs.tinh_trang AS tt_ban_sao,
           pp.ma_phieu_phat, pp.loai_phat, pp.so_tien, pp.trang_thai AS tt_phieu_phat
    FROM CHI_TIET_PHIEU_MUON ct
    JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
    LEFT JOIN PHIEU_PHAT pp ON pp.ma_phieu_muon = ct.ma_phieu_muon AND pp.stt_chi_tiet = ct.stt
    WHERE ct.ma_phieu_muon = 'PM006' AND ct.stt = 1;

    EXEC dbo.sp_tim_lai_ban_sao
        @ma_phieu_muon = 'PM006',
        @stt = 1,
        @ma_nv_xu_ly = 'ND001',
        @ngay_mang_tra = '2026-12-05',
        @ma_phieu_phat_qua_han = 'PP_QH_DEMO';

    PRINT N'SAU KHI GỌI sp_tim_lai_ban_sao (PM006, stt = 1)';
    SELECT ct.ma_phieu_muon, ct.stt, ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
           bs.ma_tai_lieu, bs.so_thu_tu_ban_sao, bs.tinh_trang AS tt_ban_sao,
           pp.ma_phieu_phat, pp.loai_phat, pp.so_tien, pp.trang_thai AS tt_phieu_phat
    FROM CHI_TIET_PHIEU_MUON ct
    JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
    LEFT JOIN PHIEU_PHAT pp ON pp.ma_phieu_muon = ct.ma_phieu_muon AND pp.stt_chi_tiet = ct.stt
    WHERE ct.ma_phieu_muon = 'PM006' AND ct.stt = 1
    ORDER BY pp.ma_phieu_phat;

    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION; -- Hoàn lại dữ liệu mẫu sau khi demo.
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
-- Kỳ vọng: PP003 (mất) chuyển sang 'đã hủy', lập mới PP_QH_DEMO (quá hạn), bản sao TL001 #5 được đưa về sẵn sàng/phân bổ giữ chỗ, sau đó ROLLBACK sạch.
GO

/* 06. KIỂM TRA KHÔNG CÒN GIAO DỊCH DEMO ĐANG MỞ */
SELECT @@TRANCOUNT AS so_giao_dich_dang_mo; -- Mong đợi 0.
GO
