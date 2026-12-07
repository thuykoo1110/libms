USE libms;
GO
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO


-- ============================================================================
-- MỤC 1: BẢNG & DỮ LIỆU MẪU (MẢNG B - 14 BẢNG, MẢNG E - 2 BẢNG)
-- ============================================================================

-- 1.1. Kiểm tra danh sách bảng Mảng B (14 dòng) và Mảng E (2 dòng)
SELECT name AS ten_bang_mang_B FROM sys.tables
WHERE name IN ('TAI_LIEU', 'TAI_LIEU_TU_KHOA', 'TAC_GIA', 'VIET',
               'NHA_XUAT_BAN', 'NXB_SDT', 'THE_LOAI', 'THUOC',
               'KHU_VUC', 'BAN_SAO', 'NHA_CUNG_CAP', 'NCC_SDT',
               'PHIEU_NHAP', 'CHI_TIET_PHIEU_NHAP')
ORDER BY name;

SELECT name AS ten_bang_mang_E FROM sys.tables
WHERE name IN ('CA_TRUC', 'PHAN_CONG')
ORDER BY name;
GO

-- 1.2. Đếm số dòng và xem mẫu tiếng Việt (Mảng B)
SELECT 'TAI_LIEU' AS ten_bang, COUNT(*) AS so_dong FROM TAI_LIEU
UNION ALL SELECT 'TAI_LIEU_TU_KHOA', COUNT(*) FROM TAI_LIEU_TU_KHOA
UNION ALL SELECT 'TAC_GIA', COUNT(*) FROM TAC_GIA
UNION ALL SELECT 'VIET', COUNT(*) FROM VIET
UNION ALL SELECT 'NHA_XUAT_BAN', COUNT(*) FROM NHA_XUAT_BAN
UNION ALL SELECT 'NXB_SDT', COUNT(*) FROM NXB_SDT
UNION ALL SELECT 'THE_LOAI', COUNT(*) FROM THE_LOAI
UNION ALL SELECT 'THUOC', COUNT(*) FROM THUOC
UNION ALL SELECT 'KHU_VUC', COUNT(*) FROM KHU_VUC
UNION ALL SELECT 'BAN_SAO', COUNT(*) FROM BAN_SAO
UNION ALL SELECT 'NHA_CUNG_CAP', COUNT(*) FROM NHA_CUNG_CAP
UNION ALL SELECT 'NCC_SDT', COUNT(*) FROM NCC_SDT
UNION ALL SELECT 'PHIEU_NHAP', COUNT(*) FROM PHIEU_NHAP
UNION ALL SELECT 'CHI_TIET_PHIEU_NHAP', COUNT(*) FROM CHI_TIET_PHIEU_NHAP;

SELECT TOP 3 ma_tai_lieu, tieu_de, loai_tai_lieu, trang_thai_phuc_vu, gia_bia
FROM TAI_LIEU ORDER BY ma_tai_lieu;

SELECT TOP 3 ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, vi_tri_ke, ma_khu_vuc
FROM BAN_SAO ORDER BY ma_tai_lieu, so_thu_tu_ban_sao;
GO

-- 1.3. Đếm số dòng và xem mẫu tiếng Việt (Mảng E)
SELECT 'CA_TRUC' AS ten_bang, COUNT(*) AS so_dong FROM CA_TRUC
UNION ALL SELECT 'PHAN_CONG', COUNT(*) FROM PHAN_CONG;

SELECT TOP 3 * FROM CA_TRUC ORDER BY ma_ca;
SELECT TOP 3 * FROM PHAN_CONG ORDER BY ma_ca, ma_nv;
GO


-- ============================================================================
-- MỤC 2: RÀNG BUỘC CHECK & FILTERED UNIQUE INDEX (MẢNG B, E)
-- ============================================================================

-- 2.1. Mảng B - HỢP LỆ: Thêm bản sao luận văn TL003 vào khu luận văn KV04
BEGIN TRANSACTION;
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon)
VALUES ('TL003', 99, N'sẵn sàng', '2026-12-01', 0, N'Kệ LV99', 'KV04', 'PN002', 1);

SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, vi_tri_ke, ma_khu_vuc
FROM BAN_SAO WHERE ma_tai_lieu = 'TL003' AND so_thu_tu_ban_sao = 99;
ROLLBACK TRANSACTION;
GO

-- 2.2. Mảng B - LỖI CHECK (Msg 547): e-book nhưng duong_dan_dien_tu = NULL (chk_tai_lieu_ebook_url)
BEGIN TRY
    INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, lan_tai_ban, so_trang, ngon_ngu, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, duong_dan_dien_tu, ma_nxb)
    VALUES ('TL999', NULL, N'Giáo trình thử nghiệm', 2026, 1, 200, N'Tiếng Việt', N'e-book', N'đang phục vụ', 0, NULL, 'NXB01');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 2.3. Mảng B - LỖI FILTERED UNIQUE INDEX (Msg 2601): Trùng ISBN của TL002 (uq_tai_lieu_isbn)
BEGIN TRY
    INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, lan_tai_ban, so_trang, ngon_ngu, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, duong_dan_dien_tu, ma_nxb)
    VALUES ('TL998', '9786047362844', N'Sách test trùng ISBN', 2026, 1, 150, N'Tiếng Việt', N'sách in', N'đang phục vụ', 100000, NULL, 'NXB01');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 2.4. Mảng E - HỢP LỆ: Thêm ca trực hợp lệ
BEGIN TRANSACTION;
INSERT INTO CA_TRUC (ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc)
VALUES ('CA9999', N'sáng', '2026-12-31', '07:00', '11:30');

SELECT * FROM CA_TRUC WHERE ma_ca = 'CA9999';
ROLLBACK TRANSACTION;
GO

-- 2.5. Mảng E - LỖI CHECK (Msg 547): Giờ kết thúc < giờ bắt đầu (chk_ca_truc_gio)
BEGIN TRY
    INSERT INTO CA_TRUC (ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc)
    VALUES ('CA9998', N'sáng', '2026-12-31', '11:30', '07:00');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- ============================================================================
-- MỤC 3: 4 TRIGGER RÀNG BUỘC (BR22, BR26, BR32/BR36, BR20)
-- ============================================================================

-- 3.1. trg_the_loai_br22 (Msg 50022): Tạo chu trình 3 cấp TLO07 -> TLO09 -> TLO08 -> TLO07
BEGIN TRY
    UPDATE THE_LOAI SET ma_the_loai_cha = 'TLO09' WHERE ma_the_loai = 'TLO07';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 3.2. trg_ctpn_br26 (Msg 50026): Cố tình nhập kho e-book (TL004)
BEGIN TRY
    INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu)
    VALUES ('PN001', 99, 1, 0, 'TL004');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 3.3. trg_ban_sao_br26_br32_br36: Chặn luận văn vào khu 'mượn về' (50032) & chuyển trạng thái sai (50036)
BEGIN TRY
    -- BR32: Luận văn TL003 xếp vào KV01 (mượn về)
    INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc)
    VALUES ('TL003', 99, N'sẵn sàng', '2026-12-01', 0, N'Kệ Test', 'KV01');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;

BEGIN TRY
    -- BR36: Đổi trạng thái bản sao TL002 #1 từ 'thanh lý' về 'sẵn sàng'
    UPDATE BAN_SAO SET tinh_trang = N'sẵn sàng'
    WHERE ma_tai_lieu = 'TL002' AND so_thu_tu_ban_sao = 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 3.4. trg_phan_cong_br20 (Msg 50020): Phân công NV nghỉ việc (ND008) & vượt số khu vực/ca (ND004 ca CA0006)
BEGIN TRY
    INSERT INTO PHAN_CONG (ma_nv, ma_ca, ma_khu_vuc)
    VALUES ('ND008', 'CA0001', 'KV01');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;

BEGIN TRY
    -- ND004 đã trực 2 khu (KV01, KV02) trong CA0006 -> thêm khu thứ 3 (KV03) bị chặn
    INSERT INTO PHAN_CONG (ma_nv, ma_ca, ma_khu_vuc)
    VALUES ('ND004', 'CA0006', 'KV03');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- ============================================================================
-- MỤC 4: TRIGGER 2 trg_chi_tiet_phieu_muon_br08_br27 (MỤC 2.2.2)
-- ============================================================================

-- 4.1. Ca lỗi bị chặn (trg_c_ctpm_aiu chạy First -> Msg 50009): Mượn bản sao 'hư hỏng'/'thanh lý' - Thử thêm trước khi vào trigger 2
DECLARE @tl_loi VARCHAR(10), @bs_loi INT;
SELECT TOP 1 @tl_loi = ma_tai_lieu, @bs_loi = so_thu_tu_ban_sao
FROM BAN_SAO WHERE tinh_trang IN (N'hư hỏng', N'thanh lý');

BEGIN TRY
    INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu_muon, stt, ma_tai_lieu, so_thu_tu_ban_sao, han_tra)
    VALUES ('PM001', 99, @tl_loi, @bs_loi, '2026-12-30');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 4.2. Ca đúng 1 (Mượn mới -> Trả sách bình thường): Đồng bộ BAN_SAO (sẵn sàng -> đang mượn -> sẵn sàng)
BEGIN TRANSACTION;

DECLARE @tl_ok VARCHAR(10), @bs_ok INT, @nv_tra VARCHAR(10);
SELECT TOP 1 @tl_ok = bs.ma_tai_lieu, @bs_ok = bs.so_thu_tu_ban_sao
FROM BAN_SAO bs
JOIN KHU_VUC kv ON kv.ma_khu_vuc = bs.ma_khu_vuc
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = bs.ma_tai_lieu
WHERE bs.tinh_trang = N'sẵn sàng'
  AND kv.loai_khu_vuc = N'mượn về'
  AND tl.trang_thai_phuc_vu = N'đang phục vụ'
  AND bs.ma_tai_lieu <> 'TL002'; -- PM001 đã mượn TL002

SELECT @nv_tra = ma_nv_xu_ly FROM PHIEU_MUON WHERE ma_phieu_muon = 'PM001';

-- Trước khi mượn
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS truoc_khi_muon
FROM BAN_SAO WHERE ma_tai_lieu = @tl_ok AND so_thu_tu_ban_sao = @bs_ok;

-- INSERT dòng mượn mới -> Trigger 2 đổi BAN_SAO sang 'đang mượn' (BR08)
INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu_muon, stt, ma_tai_lieu, so_thu_tu_ban_sao, han_tra)
VALUES ('PM001', 99, @tl_ok, @bs_ok, '2026-12-30');

SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS sau_khi_muon_BR08
FROM BAN_SAO WHERE ma_tai_lieu = @tl_ok AND so_thu_tu_ban_sao = @bs_ok;

-- UPDATE trả sách bình thường -> Trigger 2 đổi BAN_SAO về 'sẵn sàng' (BR27)
UPDATE CHI_TIET_PHIEU_MUON
SET ngay_tra_thuc_te = '2026-12-05',
    tinh_trang_khi_tra = N'bình thường',
    ma_nv_nhan_tra = @nv_tra
WHERE ma_phieu_muon = 'PM001' AND stt = 99;

SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS sau_khi_tra_BR27
FROM BAN_SAO WHERE ma_tai_lieu = @tl_ok AND so_thu_tu_ban_sao = @bs_ok;

ROLLBACK TRANSACTION;
GO

-- 4.3. Ca đúng 2 (Đồng bộ đủ 3 bảng có DAT_TRUOC): ND018 nhận bản TL001 #3 đang giữ chỗ cho DT001
BEGIN TRANSACTION;

-- Trước khi mượn: BAN_SAO = 'đang giữ chỗ', DAT_TRUOC = 'sẵn sàng nhận'
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS bs_truoc
FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 3;

SELECT ma_dat_truoc, ma_doc_gia, ma_tai_lieu, trang_thai AS dt_truoc
FROM DAT_TRUOC WHERE ma_dat_truoc = 'DT001';

INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
VALUES ('PM997', '2026-12-05', N'Demo nhận sách đặt trước DT001', 'ND018', 'ND003');

INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu_muon, stt, ma_tai_lieu, so_thu_tu_ban_sao, han_tra)
VALUES ('PM997', 1, 'TL001', 3, '2026-12-19');

-- Sau khi mượn: BAN_SAO -> 'đang mượn', DAT_TRUOC -> 'đã nhận'
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang AS bs_sau
FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 3;

SELECT ma_dat_truoc, ma_doc_gia, ma_tai_lieu, trang_thai AS dt_sau
FROM DAT_TRUOC WHERE ma_dat_truoc = 'DT001';

ROLLBACK TRANSACTION;
GO


-- ============================================================================
-- MỤC 5: TRUY VẤN(FR06 & FR31)
-- ============================================================================

-- 5.1. FR06 - Câu truy vấn 1: Tìm tài liệu theo tiêu đề, tác giả, từ khóa, ISBN (ra 3 dòng: TL010, TL009, TL002)
DECLARE @tu_khoa NVARCHAR(100) = N'giải tích';

SELECT DISTINCT
    tl.ma_tai_lieu, tl.isbn, tl.tieu_de, tl.nam_xuat_ban,
    tl.lan_tai_ban, tl.so_trang, tl.ngon_ngu, tl.loai_tai_lieu,
    tl.trang_thai_phuc_vu, tl.gia_bia, tl.duong_dan_dien_tu, tl.ma_nxb, tg.ho, tg.ten_dem, tg.ten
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

-- 5.2. FR31 - Câu truy vấn 5: Top tài liệu mượn nhiều nhất theo thể loại (2 Nested Query)
DECLARE @tu_ngay DATE = '2026-01-01', @den_ngay DATE = '2026-12-31';

SELECT tlo.ma_the_loai,
       tlo.ten_the_loai,
       tl.ma_tai_lieu,
       tl.tieu_de,
       COUNT(*) AS so_luot_muon
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN THUOC th      ON th.ma_tai_lieu = ct.ma_tai_lieu
JOIN THE_LOAI tlo  ON tlo.ma_the_loai = th.ma_the_loai
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY tlo.ma_the_loai, tlo.ten_the_loai, tl.ma_tai_lieu, tl.tieu_de
HAVING COUNT(*) = (
    SELECT MAX(d.so_luot)
    FROM (
        SELECT th2.ma_the_loai, ct2.ma_tai_lieu, COUNT(*) AS so_luot
        FROM CHI_TIET_PHIEU_MUON ct2
        JOIN PHIEU_MUON pm2 ON pm2.ma_phieu_muon = ct2.ma_phieu_muon
        JOIN THUOC th2      ON th2.ma_tai_lieu = ct2.ma_tai_lieu
        WHERE pm2.ngay_muon BETWEEN @tu_ngay AND @den_ngay
        GROUP BY th2.ma_the_loai, ct2.ma_tai_lieu
    ) AS d
    WHERE d.ma_the_loai = tlo.ma_the_loai
)
ORDER BY so_luot_muon DESC, tlo.ma_the_loai, tl.ma_tai_lieu;
GO


-- ============================================================================
-- MỤC 6: THỦ TỤC UPDATE - sp_cap_nhat_tham_so (MỤC 2.1.2)
-- ============================================================================

-- 6.1. Chạy 5 ca lỗi (Ca 1-4: Msg 50033 | Ca 5 - BR21: Msg 50021)
BEGIN TRY
    -- Ca lỗi 1: Sai định dạng số
    EXEC dbo.sp_cap_nhat_tham_so @ma_tham_so = 'SO_CUON_TOI_DA', @pham_vi_ap_dung = 'sinh viên', @gia_tri = 'abc', @ma_nv_thuc_hien = 'ND001';
END TRY
BEGIN CATCH SELECT 1 AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;

BEGIN TRY
    -- Ca lỗi 2: Mã tham số không tồn tại
    EXEC dbo.sp_cap_nhat_tham_so @ma_tham_so = 'DEMO_KHONG_TON_TAI', @pham_vi_ap_dung = 'tất cả', @gia_tri = '10', @ma_nv_thuc_hien = 'ND001';
END TRY
BEGIN CATCH SELECT 2 AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;

BEGIN TRY
    -- Ca lỗi 3: Phạm vi áp dụng không hợp lệ
    EXEC dbo.sp_cap_nhat_tham_so @ma_tham_so = 'SO_CUON_TOI_DA', @pham_vi_ap_dung = 'không hợp lệ', @gia_tri = '10', @ma_nv_thuc_hien = 'ND001';
END TRY
BEGIN CATCH SELECT 3 AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;

BEGIN TRY
    -- Ca lỗi 4: Tỷ lệ phạt mất < 100% (BR16/BR28)
    EXEC dbo.sp_cap_nhat_tham_so @ma_tham_so = 'TY_LE_PHAT_MAT', @pham_vi_ap_dung = 'tất cả', @gia_tri = '50', @ma_nv_thuc_hien = 'ND001';
END TRY
BEGIN CATCH SELECT 4 AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;

BEGIN TRY
    -- Ca lỗi 5: Không phải quản trị viên (ND003 là cán bộ thư viện -> BR21: 50021)
    EXEC dbo.sp_cap_nhat_tham_so @ma_tham_so = 'SO_CUON_TOI_DA', @pham_vi_ap_dung = 'sinh viên', @gia_tri = '6', @ma_nv_thuc_hien = 'ND003';
END TRY
BEGIN CATCH SELECT 5 AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;
GO

-- 6.2. Ca đúng: Quản trị viên ND001 cập nhật SO_CUON_TOI_DA (5 -> 6) rồi ROLLBACK
BEGIN TRANSACTION;

SELECT * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'SO_CUON_TOI_DA' AND pham_vi_ap_dung = 'sinh viên';

EXEC dbo.sp_cap_nhat_tham_so
    @ma_tham_so = 'SO_CUON_TOI_DA',
    @pham_vi_ap_dung = 'sinh viên',
    @gia_tri = '6',
    @ma_nv_thuc_hien = 'ND001';

SELECT * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'SO_CUON_TOI_DA' AND pham_vi_ap_dung = 'sinh viên';

ROLLBACK TRANSACTION;
GO


-- ============================================================================
-- MỤC 7: PHỤ LỤC DỰ PHÒNG DÙNG CHUNG NHÓM (MẢNG C & THỦ TỤC PHẦN THÊM 4.2)
-- ============================================================================

-- 7.1. Mảng C: Kiểm tra 2 bảng, số dòng & ràng buộc BR34 (nhân viên không tự lập phiếu mượn)
SELECT 'PHIEU_MUON' AS ten_bang, COUNT(*) AS so_dong FROM PHIEU_MUON
UNION ALL SELECT 'CHI_TIET_PHIEU_MUON', COUNT(*) FROM CHI_TIET_PHIEU_MUON;

BEGIN TRANSACTION;
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
VALUES ('PM999', '2026-12-05', N'Kiểm thử lập phiếu hợp lệ', 'ND004', 'ND003');
SELECT * FROM PHIEU_MUON WHERE ma_phieu_muon = 'PM999';
ROLLBACK TRANSACTION;

BEGIN TRY
    -- Vi phạm chk_phieu_muon_nv_khac_doc_gia (Msg 547)
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM998', '2026-12-05', N'Kiểm thử nhân viên tự mượn', 'ND004', 'ND004');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- 7.2. Phần thêm 4.2 - Thủ tục sp_lap_phieu_nhap: 2 ca lỗi (BR26, BR02) & 1 ca đúng có ROLLBACK
DECLARE @nv VARCHAR(20), @ncc VARCHAR(20), @kv VARCHAR(20), @tl_ebook VARCHAR(20), @tl_sach VARCHAR(20);
SELECT TOP 1 @nv = nv.ma_nguoi_dung
FROM NHAN_VIEN nv JOIN NGUOI_DUNG nd ON nv.ma_nguoi_dung = nd.ma_nguoi_dung
WHERE nv.chuc_vu = N'cán bộ thư viện' AND nv.trang_thai_lam_viec = N'đang làm' AND nd.trang_thai_tai_khoan = N'hoạt động';
SELECT TOP 1 @ncc = ma_ncc FROM NHA_CUNG_CAP;
SELECT TOP 1 @kv = ma_khu_vuc FROM KHU_VUC WHERE loai_khu_vuc = N'mượn về';
SELECT TOP 1 @tl_ebook = ma_tai_lieu FROM TAI_LIEU WHERE loai_tai_lieu = N'e-book';
SELECT TOP 1 @tl_sach = ma_tai_lieu FROM TAI_LIEU WHERE loai_tai_lieu = N'sách in';

BEGIN TRY
    EXEC dbo.sp_lap_phieu_nhap
        @ma_phieu_nhap = 'PN998', @ngay_nhap = '2026-12-04', @hinh_thuc_nhap = N'mua',
        @ma_ncc = @ncc, @ma_nv_lap = @nv, @ghi_chu = N'Test lỗi e-book',
        @ma_tai_lieu = @tl_ebook, @so_luong = 2, @don_gia = 100000, @ma_khu_vuc = @kv, @vi_tri_ke = N'Kệ A1';
END TRY
BEGIN CATCH SELECT 'BR26' AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;

BEGIN TRY
    EXEC dbo.sp_lap_phieu_nhap
        @ma_phieu_nhap = 'PN998', @ngay_nhap = '2026-12-04', @hinh_thuc_nhap = N'mua',
        @ma_ncc = @ncc, @ma_nv_lap = @nv, @ghi_chu = N'Test lỗi số lượng',
        @ma_tai_lieu = @tl_sach, @so_luong = 0, @don_gia = 100000, @ma_khu_vuc = @kv, @vi_tri_ke = N'Kệ A1';
END TRY
BEGIN CATCH SELECT 'BR02' AS Ca_loi, ERROR_NUMBER() AS Ma_loi, ERROR_MESSAGE() AS Noi_dung_loi; END CATCH;

BEGIN TRANSACTION;
SELECT @tl_sach AS ma_tai_lieu, COUNT(*) AS so_ban_sao_truoc FROM BAN_SAO WHERE ma_tai_lieu = @tl_sach;

EXEC dbo.sp_lap_phieu_nhap
    @ma_phieu_nhap = 'PN999', @ngay_nhap = '2026-12-04', @hinh_thuc_nhap = N'mua',
    @ma_ncc = @ncc, @ma_nv_lap = @nv, @ghi_chu = N'Nhập bổ sung kiểm thử',
    @ma_tai_lieu = @tl_sach, @so_luong = 2, @don_gia = 120000, @ma_khu_vuc = @kv, @vi_tri_ke = N'Kệ A1-T2';

SELECT @tl_sach AS ma_tai_lieu, COUNT(*) AS so_ban_sao_sau FROM BAN_SAO WHERE ma_tai_lieu = @tl_sach;
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ma_khu_vuc, vi_tri_ke, ma_phieu_nhap_nguon
FROM BAN_SAO WHERE ma_phieu_nhap_nguon = 'PN999';
ROLLBACK TRANSACTION;
GO