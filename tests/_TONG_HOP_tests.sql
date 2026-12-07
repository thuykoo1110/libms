-- ======================================================================
-- FILE TỔNG HỢP thư mục tests/  (CHỈ ĐỂ TRA CỨU: Ctrl+F)
-- Bản chép lại từ các file gốc. Sửa code thì sửa ở file gốc.
-- F5 cả file sẽ KHÔNG chạy gì (SET NOEXEC ON). Muốn chạy một đoạn:
-- bôi đen đúng đoạn đó (gồm cả khối từ CREATE đến trước GO) rồi F5.
-- ======================================================================
SET NOEXEC ON;
GO

/* MỤC LỤC (số dòng trong file này, bấm Ctrl+G để nhảy tới)
  [A_nguoi_dung.sql]  dòng 80
      dòng 92     fn_lay_tham_so
      dòng 97     fn_lay_tham_so_so
      dòng 99     fn_tuoi
      dòng 100    fn_tham_nien
      dòng 115    sp_them_tham_so
      dòng 157    sp_cap_nhat_tham_so
      dòng 190    sp_xoa_tham_so
  [B_tai_lieu.sql]  dòng 361
      dòng 397    chk_tai_lieu_nam_xb
      dòng 411    chk_tai_lieu_ebook_url
      dòng 425    chk_tai_lieu_nxb
      dòng 458    chk_viet_vai_tro
      dòng 472    chk_ban_sao_nguon
      dòng 486    chk_phieu_nhap_ncc
      dòng 503    trg_the_loai_br22
      dòng 640    idx_ban_sao_tinh_trang_ma_khu_vuc
      dòng 714    sp_cap_nhat_tham_so
      dòng 980    sp_lap_phieu_nhap
      dòng 1052   sp_them_tai_lieu
      dòng 1110   sp_cap_nhat_ban_sao
  [C_muon_tra.sql]  dòng 1151
      dòng 1168   fn_so_ngay_qua_han
      dòng 1170   fn_so_sach_dang_muon
      dòng 1171   fn_c_loai_doc_gia
      dòng 1262   sp_lap_phieu_muon
      dòng 1344   sp_gia_han
      dòng 1376   sp_ghi_nhan_tra
      dòng 1404   sp_bao_mat_hu_hong
      dòng 1405   sp_tim_lai_ban_sao
  [D_dat_truoc_phat.sql]  dòng 1468
      dòng 1474   sp_them_tham_so
      dòng 1653   sp_thu_phat
      dòng 1703   sp_huy_phieu_phat
      dòng 1755   sp_danh_gia
      dòng 1780   sp_huy_dat_truoc
      dòng 1805   sp_phan_bo_ban_sao
      dòng 1820   sp_dat_truoc
      dòng 1845   sp_lap_phieu_phat
      dòng 1872   fn_lay_tham_so
      dòng 1898   chk_d_dt_title
      dòng 1911   chk_d_dt_state
      dòng 1924   chk_d_dt_date
      dòng 1937   chk_d_dt_pair
      dòng 1950   chk_d_dt_ready
      dòng 1963   chk_d_dt_wait
      dòng 1989   chk_d_pp_money
      dòng 2002   chk_d_pp_type
      dòng 2041   chk_d_pp_cancel
      dòng 2054   chk_d_pp_payment
      dòng 2067   chk_d_pp_method
      dòng 2080   chk_d_pp_date
      dòng 2093   chk_d_dg_star
      dòng 2106   chk_d_dg_state
      dòng 2113   sp_d_huy_dat_truoc_he_thong
      dòng 2138   fn_tong_no_phat
      dòng 2138   fn_thu_tu_hang_doi
      dòng 2179   fn_phat_tam_tinh
  [E_ca_truc_thong_ke.sql]  dòng 2211
      dòng 2228   sp_them_tham_so
      dòng 2313   sp_cap_nhat_tham_so
      dòng 2395   sp_het_han_giu_cho
*/


-- ######################################################################
-- ##### NGUỒN: tests/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO
-- =====================================================================
-- LibMS | tests/A_nguoi_dung.sql  (SQL Server / T-SQL)
-- Ca thử cho: fn_lay_tham_so, fn_lay_tham_so_so, fn_tuoi, fn_tham_nien,
--             fn_kiem_tra_tham_so và 3 thủ tục 2.1 (THAM_SO_HE_THONG).
-- Chạy sau seed/A_nguoi_dung.sql. Chạy lại được nhiều lần (có dọn dòng thử).
-- Mỗi ca lỗi nằm trong TRY...CATCH để hiện mã lỗi + nội dung lỗi lên tab
-- Results, tiện chụp minh chứng. Cột mong_doi ghi kết quả đúng.
-- =====================================================================

-- ===== A. HÀM =====
SELECT 'fn_lay_tham_so SV'        AS ca, dbo.fn_lay_tham_so('SO_NGAY_MUON','sinh viên')      AS ket_qua, '14'    AS mong_doi
UNION ALL SELECT 'fn_lay_tham_so GV',       dbo.fn_lay_tham_so('SO_NGAY_MUON','giảng viên'),     '30'
UNION ALL SELECT 'lùi về tất cả',           dbo.fn_lay_tham_so('MUC_PHAT_QUA_HAN','sinh viên'),  '2000'
UNION ALL SELECT 'giờ ca chiều',            dbo.fn_lay_tham_so('GIO_BAT_DAU','ca chiều'),        '12:30'
UNION ALL SELECT 'không có tham số',        ISNULL(dbo.fn_lay_tham_so('KHONG_CO','tất cả'),'NULL'), 'NULL'
UNION ALL SELECT 'fn_lay_tham_so_so',       CAST(dbo.fn_lay_tham_so_so('NGUONG_NO_PHAT','tất cả') AS VARCHAR(20)), '50000.00'
UNION ALL SELECT 'số từ giá trị giờ',       ISNULL(CAST(dbo.fn_lay_tham_so_so('GIO_BAT_DAU','ca sáng') AS VARCHAR(20)),'NULL'), 'NULL'
UNION ALL SELECT 'fn_tuoi ND011',           CAST(dbo.fn_tuoi('ND011') AS VARCHAR(20)),           '22'
UNION ALL SELECT 'fn_tham_nien ND001',      CAST(dbo.fn_tham_nien('ND001') AS VARCHAR(20)),      '8'
UNION ALL SELECT 'fn_tham_nien không phải NV', ISNULL(CAST(dbo.fn_tham_nien('ND011') AS VARCHAR(20)),'NULL'), 'NULL';
GO

-- ===== B. THỦ TỤC 2.1 =====
-- Dọn dòng thử (nếu lần chạy trước bỏ dở)
DELETE FROM dbo.THAM_SO_HE_THONG WHERE ma_tham_so = 'SO_NGAY_THU_NGHIEM';
GO

PRINT N'--- Trước khi thử: bảng tham số (21 dòng) ---';
SELECT * FROM dbo.THAM_SO_HE_THONG ORDER BY ma_tham_so, pham_vi_ap_dung;
GO

-- ---- B1. sp_them_tham_so ----
PRINT N'--- B1.1 THÊM, trường hợp ĐÚNG: mong đợi 1 dòng SO_NGAY_THU_NGHIEM = 7 ---';
EXEC dbo.sp_them_tham_so @ma_tham_so = 'so_ngay_thu_nghiem', @pham_vi_ap_dung = 'tất cả',
     @gia_tri = '7', @don_vi = N'ngày', @mo_ta = N'Tham số thử nghiệm cho demo M11';
GO

PRINT N'--- B1.2 THÊM, LỖI trùng khóa: mong đợi 50033 "Tham số này đã tồn tại" ---';
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'SO_NGAY_MUON', 'sinh viên', '14';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B1.3 THÊM, LỖI phạm vi không hợp lệ: mong đợi 50033 "Phạm vi áp dụng không hợp lệ" ---';
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'SO_NGAY_THU_NGHIEM', 'quan_ly', '7';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B1.4 THÊM, LỖI giá trị không phải số: mong đợi 50033 "phải là số không âm" ---';
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'SO_NGAY_THU_NGHIEM', 'sinh viên', 'abc';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B1.5 THÊM, LỖI SO_* phải nguyên: mong đợi 50033 "phải là số nguyên" ---';
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'SO_NGAY_THU_NGHIEM', 'giảng viên', '7.5';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- ---- B2. sp_cap_nhat_tham_so ----
PRINT N'--- B2.1 SỬA, trường hợp ĐÚNG: mong đợi gia_tri_cu = 7, gia_tri_moi = 10 ---';
EXEC dbo.sp_cap_nhat_tham_so 'SO_NGAY_THU_NGHIEM', 'tất cả', '10';
GO

PRINT N'--- B2.2 SỬA, LỖI không có dòng: mong đợi 50033 "Không tìm thấy tham số cần sửa" ---';
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'SO_NGAY_THU_NGHIEM', 'sinh viên', '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B2.3 SỬA, LỖI TY_LE_PHAT_MAT < 100: mong đợi 50033 "BR16/BR28" ---';
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'TY_LE_PHAT_MAT', 'tất cả', '90';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B2.4 SỬA, LỖI giờ kết thúc ca sáng (06:00) trước giờ bắt đầu 07:00: mong đợi 50033 ---';
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'GIO_KET_THUC', 'ca sáng', '06:00';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

-- ---- B3. sp_xoa_tham_so ----
PRINT N'--- B3.1 XÓA, LỖI tham số bắt buộc: mong đợi 50033 "BR33: ... không được xóa" ---';
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so 'SO_NGAY_MUON', 'sinh viên';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B3.2 XÓA, LỖI không có dòng: mong đợi 50033 "Không tìm thấy tham số cần xóa" ---';
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so 'KHONG_CO', 'tất cả';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS thong_bao;
END CATCH;
GO

PRINT N'--- B3.3 XÓA, trường hợp ĐÚNG: mong đợi "Đã xóa tham số" ---';
EXEC dbo.sp_xoa_tham_so 'SO_NGAY_THU_NGHIEM', 'tất cả';
GO

PRINT N'--- Sau khi thử: mong đợi lại đúng 21 dòng, không còn SO_NGAY_THU_NGHIEM ---';
SELECT COUNT(*) AS so_dong, 21 AS mong_doi,
       SUM(CASE WHEN ma_tham_so = 'SO_NGAY_THU_NGHIEM' THEN 1 ELSE 0 END) AS con_dong_thu
FROM dbo.THAM_SO_HE_THONG;
GO

-- =====================================================================
-- C. TRIGGER (BR21, BR22): mỗi ca chạy trong BEGIN TRAN ... ROLLBACK nên
--    không đổi dữ liệu mẫu. Chạy sau khi đã nạp seed và triggers/A_nguoi_dung.sql.
--    Cây QUAN_LY: ND001 -> ND002, ND003; ND002 -> ND004, ND005, ND006, ND010;
--                 ND003 -> ND007, ND009; ND004 -> ND008.
--    ND008, ND010 đã nghỉ việc và tài khoản 'khóa'; ND005, ND006, ND007 đang làm.
-- =====================================================================
-- A01  BR21: nhân viên chuyển sang nghỉ việc thì tài khoản bị khóa
BEGIN TRY
 BEGIN TRAN;
 UPDATE NGUOI_DUNG SET trang_thai_tai_khoan = 'hoạt động' WHERE ma_nguoi_dung = 'ND005'; -- điểm xuất phát
 SELECT ma_nguoi_dung, trang_thai_tai_khoan AS truoc FROM NGUOI_DUNG WHERE ma_nguoi_dung = 'ND005';
 UPDATE NHAN_VIEN SET trang_thai_lam_viec = 'nghỉ việc' WHERE ma_nguoi_dung = 'ND005';
 SELECT ma_nguoi_dung, trang_thai_tai_khoan AS sau FROM NGUOI_DUNG WHERE ma_nguoi_dung = 'ND005';
 IF NOT EXISTS (SELECT 1 FROM NGUOI_DUNG WHERE ma_nguoi_dung = 'ND005' AND trang_thai_tai_khoan = 'khóa')
  THROW 51998, N'Sai kết quả mong đợi.', 1;
 ROLLBACK;
 PRINT N'PASS A01: BR21 nghỉ việc thì khóa tài khoản';
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 THROW;
END CATCH;
GO

-- A02  BR21: sửa cột khác (đổi lương) không đụng tới tài khoản
BEGIN TRY
 BEGIN TRAN;
 UPDATE NGUOI_DUNG SET trang_thai_tai_khoan = 'hoạt động' WHERE ma_nguoi_dung = 'ND006';
 UPDATE NHAN_VIEN SET luong_co_ban = luong_co_ban + 1000000 WHERE ma_nguoi_dung = 'ND006';
 IF NOT EXISTS (SELECT 1 FROM NGUOI_DUNG WHERE ma_nguoi_dung = 'ND006' AND trang_thai_tai_khoan = 'hoạt động')
  THROW 51998, N'Sai kết quả mong đợi.', 1;
 ROLLBACK;
 PRINT N'PASS A02: BR21 sửa cột khác không đổi tài khoản';
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 THROW;
END CATCH;
GO

-- A03  BR21: một câu UPDATE cho nhiều người nghỉ việc, ai cũng bị khóa (trigger chạy theo tập)
BEGIN TRY
 BEGIN TRAN;
 UPDATE NGUOI_DUNG SET trang_thai_tai_khoan = 'hoạt động' WHERE ma_nguoi_dung IN ('ND006', 'ND007');
 UPDATE NHAN_VIEN SET trang_thai_lam_viec = 'nghỉ việc' WHERE ma_nguoi_dung IN ('ND006', 'ND007');
 SELECT ma_nguoi_dung, trang_thai_tai_khoan FROM NGUOI_DUNG WHERE ma_nguoi_dung IN ('ND006', 'ND007');
 IF (SELECT COUNT(*) FROM NGUOI_DUNG WHERE ma_nguoi_dung IN ('ND006', 'ND007') AND trang_thai_tai_khoan = 'khóa') <> 2
  THROW 51998, N'Sai kết quả mong đợi.', 1;
 ROLLBACK;
 PRINT N'PASS A03: BR21 nhiều nhân viên trong một câu lệnh';
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 THROW;
END CATCH;
GO

-- A04  BR22 đúng: chuyển ND007 từ ND003 sang ND002
BEGIN TRY
 BEGIN TRAN;
 SELECT ma_nguoi_dung, ma_nguoi_quan_ly AS truoc FROM NHAN_VIEN WHERE ma_nguoi_dung = 'ND007';
 UPDATE NHAN_VIEN SET ma_nguoi_quan_ly = 'ND002' WHERE ma_nguoi_dung = 'ND007';
 SELECT ma_nguoi_dung, ma_nguoi_quan_ly AS sau FROM NHAN_VIEN WHERE ma_nguoi_dung = 'ND007';
 IF NOT EXISTS (SELECT 1 FROM NHAN_VIEN WHERE ma_nguoi_dung = 'ND007' AND ma_nguoi_quan_ly = 'ND002')
  THROW 51998, N'Sai kết quả mong đợi.', 1;
 ROLLBACK;
 PRINT N'PASS A04: BR22 đổi người quản lý hợp lệ';
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 THROW;
END CATCH;
GO

-- A05  BR22 đúng, nhiều dòng một lệnh: ND008 lên ngang ND004, ND004 xuống dưới ND008.
--      Trạng thái cuối: ND004 -> ND008 -> ND002, không có chu trình, nên hợp lệ
--      dù ở giữa chừng (nếu xét từng dòng theo dữ liệu cũ) trông như vòng lặp.
BEGIN TRY
 BEGIN TRAN;
 UPDATE NHAN_VIEN
 SET ma_nguoi_quan_ly = CASE ma_nguoi_dung WHEN 'ND004' THEN 'ND008' WHEN 'ND008' THEN 'ND002' END
 WHERE ma_nguoi_dung IN ('ND004', 'ND008');
 SELECT ma_nguoi_dung, ma_nguoi_quan_ly FROM NHAN_VIEN WHERE ma_nguoi_dung IN ('ND004', 'ND008');
 IF (SELECT COUNT(*) FROM NHAN_VIEN
     WHERE (ma_nguoi_dung = 'ND004' AND ma_nguoi_quan_ly = 'ND008')
        OR (ma_nguoi_dung = 'ND008' AND ma_nguoi_quan_ly = 'ND002')) <> 2
  THROW 51998, N'Sai kết quả mong đợi.', 1;
 ROLLBACK;
 PRINT N'PASS A05: BR22 đổi chỗ hai dòng trong một câu lệnh';
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 THROW;
END CATCH;
GO

-- A06  BR22 lỗi: chu trình 2 cấp (ND001 do ND002 quản lý, trong khi ND002 do ND001 quản lý)
BEGIN TRY
 BEGIN TRAN;
 UPDATE NHAN_VIEN SET ma_nguoi_quan_ly = 'ND002' WHERE ma_nguoi_dung = 'ND001';
 ROLLBACK;
 THROW 51999, N'FAIL: Câu lệnh sai đã lọt qua.', 1;
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 IF ERROR_NUMBER() <> 50022 THROW;
 SELECT 'PASS A06' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO

-- A07  BR22 lỗi: chu trình 4 cấp (ND001 do ND008 quản lý, mà ND008 -> ND004 -> ND002 -> ND001)
BEGIN TRY
 BEGIN TRAN;
 UPDATE NHAN_VIEN SET ma_nguoi_quan_ly = 'ND008' WHERE ma_nguoi_dung = 'ND001';
 ROLLBACK;
 THROW 51999, N'FAIL: Câu lệnh sai đã lọt qua.', 1;
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 IF ERROR_NUMBER() <> 50022 THROW;
 SELECT 'PASS A07' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO

-- A08  BR22 lỗi: tự quản lý chính mình. Ca này do CHECK chk_nhan_vien_khong_tu_quan_ly chặn
--      (lỗi 547), không phải trigger: minh họa phân công giữa CHECK và trigger.
BEGIN TRY
 BEGIN TRAN;
 UPDATE NHAN_VIEN SET ma_nguoi_quan_ly = 'ND002' WHERE ma_nguoi_dung = 'ND002';
 ROLLBACK;
 THROW 51999, N'FAIL: Câu lệnh sai đã lọt qua.', 1;
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK;
 IF ERROR_NUMBER() <> 547 THROW;
 SELECT 'PASS A08' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
GO

-- ######################################################################
-- ##### NGUỒN: tests/B_tai_lieu.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: tests/C_muon_tra.sql
-- ######################################################################

-- =====================================================================
-- LibMS | tests/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: Ca thử (đúng & bị chặn đúng mã BR) cho hàm, trigger, thủ tục mảng C (SQL Server).
-- =====================================================================

USE libms;
GO

PRINT '=== BAT DAU KIEM THU MANG C ===';
GO

-- ---------------------------------------------------------------------
-- T1. Kiểm thử các hàm (fn_so_ngay_qua_han, fn_so_sach_dang_muon, fn_c_loai_doc_gia)
-- ---------------------------------------------------------------------
SELECT
    dbo.fn_so_ngay_qua_han('PM003', 1) AS pm003_dung_han_ky_vong_0,
    dbo.fn_so_ngay_qua_han('PM004', 1) AS pm004_tre_han_ky_vong_7,
    dbo.fn_so_sach_dang_muon('ND012')  AS nd012_dang_muon_ky_vong_1,
    dbo.fn_c_loai_doc_gia('ND011')     AS nd011_loai_ky_vong_sinh_vien,
    dbo.fn_c_loai_doc_gia('ND041')     AS nd041_loai_ky_vong_giang_vien;
GO

-- ---------------------------------------------------------------------
-- T2. CHECK BR34 trên PHIEU_MUON (nhân viên không lập phiếu cho chính mình)
--     Kỳ vọng: bị chặn bởi chk_phieu_muon_nv_khac_doc_gia / BR34.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TEST_34', '2026-11-28', 'Tu lap cho minh', 'ND004', 'ND004');
    PRINT '[FAIL] T2: Khong chan duoc BR34!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T2 (BR34 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T3. Trigger BR30 trên CHI_TIET_PHIEU_MUON (han_tra < ngay_muon)
--     Kỳ vọng: bị chặn với thông báo BR30.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TEST_30', '2026-11-28', 'Test BR30', 'ND011', 'ND003');

    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES ('PM_TEST_30', 1, '2026-11-20', NULL, 0, NULL, 'TL001', 1, NULL);

    PRINT '[FAIL] T3: Khong chan duoc BR30!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T3 (BR30 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T4. Trigger BR09 (mượn bản sao đang được mượn chưa trả TL001 #2)
--     Kỳ vọng: bị chặn với thông báo BR09.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TEST_09', '2026-11-28', 'Test BR09', 'ND013', 'ND003');

    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES ('PM_TEST_09', 1, '2026-12-12', NULL, 0, NULL, 'TL001', 2, NULL);

    PRINT '[FAIL] T4: Khong chan duoc BR09!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T4 (BR09 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T5. Trigger BR19 (chặn xóa CHI_TIET_PHIEU_MUON)
--     Kỳ vọng: bị chặn với thông báo BR19.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM CHI_TIET_PHIEU_MUON WHERE ma_phieu_muon = 'PM003' AND stt = 1;
    PRINT '[FAIL] T5: Khong chan duoc xoa lich su BR19!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T5 (BR19 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T6. sp_lap_phieu_muon — Ca ĐÚNG (ND013 mượn TL001 #1, nhân viên ND003)
--     Kỳ vọng: lập phiếu thành công, BAN_SAO TL001 #1 chuyển sang 'đang mượn'.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon
        @ma_phieu_muon     = 'PM_OK_01',
        @ma_doc_gia        = 'ND013',
        @ma_nv_xu_ly       = 'ND003',
        @danh_sach_ban_sao = 'TL001:1',
        @ngay_muon         = '2026-11-28',
        @ghi_chu           = 'Test lap phieu muon thanh cong';

    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang
    FROM BAN_SAO
    WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 1;

    PRINT '[PASS] T6: sp_lap_phieu_muon thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[FAIL] T6: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T7. sp_lap_phieu_muon — Các ca BỊ CHẶN theo BR
-- ---------------------------------------------------------------------
-- T7a. BR05: thẻ bị khóa (ND022 có thẻ TH012 trạng thái 'khóa')
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR05', 'ND022', 'ND003', 'TL001:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7a: Khong chan duoc BR05!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7a (BR05): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T7b. BR10: độc giả đang có sách quá hạn chưa trả (ND012 có PM002 quá hạn)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR10', 'ND012', 'ND003', 'TL001:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7b: Khong chan duoc BR10!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7b (BR10): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T7c. BR21: nhân viên đã nghỉ việc (ND008 trạng thái 'nghỉ việc')
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR21', 'ND013', 'ND008', 'TL001:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7c: Khong chan duoc BR21!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7c (BR21): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T7d. BR08: mượn tài liệu luận văn ở khu 'luận văn' (TL003 #1 ở KV04)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR08', 'ND013', 'ND003', 'TL003:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7d: Khong chan duoc BR08!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7d (BR08): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T8. sp_gia_han — Ca ĐÚNG và ca BỊ CHẶN (BR11, BR34)
-- ---------------------------------------------------------------------
-- T8a. Ca ĐÚNG: gia hạn PM001 (còn hạn tới 2026-12-04, so_lan_gia_han = 0)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_gia_han 'PM001', 1, 'ND003', '2026-11-28';
    SELECT ma_phieu_muon, stt, han_tra, so_lan_gia_han
    FROM CHI_TIET_PHIEU_MUON
    WHERE ma_phieu_muon = 'PM001' AND stt = 1;
    PRINT '[PASS] T8a: sp_gia_han thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[FAIL] T8a: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T8b. BR11: gia hạn dòng đã quá hạn (PM002 hạn 2026-10-15)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_gia_han 'PM002', 1, 'ND003', '2026-11-28';
    PRINT '[FAIL] T8b: Khong chan duoc BR11 qua han!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T8b (BR11 qua han): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T9. sp_ghi_nhan_tra, sp_bao_mat_hu_hong, sp_tim_lai_ban_sao (cần D trên SQL Server)
-- ---------------------------------------------------------------------
-- T9a. Trả đúng hạn PM001 (kèm sp_phan_bo_ban_sao)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_ghi_nhan_tra 'PM001', 1, 'ND004', '2026-11-28', NULL;
    PRINT '[PASS] T9a: sp_ghi_nhan_tra dung han thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[INFO/CHECK] T9a: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T9b. BR34: nhân viên tự nhận trả cho phiếu mượn của chính mình
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_NV_01', 'ND004', 'ND003', 'TL001:1', '2026-11-28', NULL;
    EXEC dbo.sp_ghi_nhan_tra 'PM_NV_01', 1, 'ND004', '2026-11-28', NULL;
    PRINT '[FAIL] T9b: Khong chan duoc BR34 khi nhan tra!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T9b (BR34): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T9c. sp_bao_mat_hu_hong (báo mất) + sp_tim_lai_ban_sao (tìm lại sách mất, BR35)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_MAT_01', 'ND013', 'ND003', 'TL001:1', '2026-11-28', NULL;
    EXEC dbo.sp_bao_mat_hu_hong 'PM_MAT_01', 1, 'mất', 'ND004', 'PP_MAT_01', NULL, NULL, '2026-11-28';
    EXEC dbo.sp_tim_lai_ban_sao 'PM_MAT_01', 1, 'ND004', '2026-11-29', NULL;
    PRINT '[PASS] T9c: sp_bao_mat_hu_hong & sp_tim_lai_ban_sao thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[INFO/CHECK] T9c: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

PRINT '=== KET THUC KIEM THU MANG C ===';
GO

-- ---------------------------------------------------------------------
-- T10. sp_tim_lai_ban_sao — Ca lỗi (BR35, BR30) & Ca đúng (PM006, BR35 + BR15 + BR12)
-- ---------------------------------------------------------------------
-- T10a. Ca lỗi: dòng mượn không báo mất (BR35) & ngày mang trả nhỏ hơn ngày mượn (BR30)
BEGIN TRY
    EXEC dbo.sp_tim_lai_ban_sao 'PM001', 1, 'ND003', '2026-03-10', NULL;
END TRY
BEGIN CATCH
    PRINT N'[PASS] T10a-1 (BR35): Msg ' + CAST(ERROR_NUMBER() AS VARCHAR) + N': ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    EXEC dbo.sp_tim_lai_ban_sao 'PM006', 1, 'ND003', '2026-02-20', NULL;
END TRY
BEGIN CATCH
    PRINT N'[PASS] T10a-2 (BR30): Msg ' + CAST(ERROR_NUMBER() AS VARCHAR) + N': ' + ERROR_MESSAGE();
END CATCH;
GO

-- T10b. Ca đúng: tìm lại bản sao PM006 (TL001 #5), hủy PP003, lập PP_QH_TEST, phân bổ giữ chỗ
BEGIN TRANSACTION;

SELECT ct.ma_phieu_muon, ct.stt, ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
       bs.ma_tai_lieu, bs.so_thu_tu_ban_sao, bs.tinh_trang AS tt_ban_sao,
       pp.ma_phieu_phat, pp.loai_phat, pp.so_tien, pp.trang_thai AS tt_phieu_phat
FROM CHI_TIET_PHIEU_MUON ct
JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
LEFT JOIN PHIEU_PHAT pp ON pp.ma_phieu_muon = ct.ma_phieu_muon AND pp.stt_chi_tiet = ct.stt
WHERE ct.ma_phieu_muon = 'PM006' AND ct.stt = 1;

EXEC dbo.sp_tim_lai_ban_sao 'PM006', 1, 'ND001', '2026-12-05', 'PP_QH_TEST';

SELECT ct.ma_phieu_muon, ct.stt, ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
       bs.ma_tai_lieu, bs.so_thu_tu_ban_sao, bs.tinh_trang AS tt_ban_sao,
       pp.ma_phieu_phat, pp.loai_phat, pp.so_tien, pp.trang_thai AS tt_phieu_phat
FROM CHI_TIET_PHIEU_MUON ct
JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
LEFT JOIN PHIEU_PHAT pp ON pp.ma_phieu_muon = ct.ma_phieu_muon AND pp.stt_chi_tiet = ct.stt
WHERE ct.ma_phieu_muon = 'PM006' AND ct.stt = 1
ORDER BY pp.ma_phieu_phat;

PRINT N'[PASS] T10b: sp_tim_lai_ban_sao thanh cong (da rollback giu nguyen du lieu mau)!';
ROLLBACK TRANSACTION;
GO
GO

-- ######################################################################
-- ##### NGUỒN: tests/D_dat_truoc_phat.sql
-- ######################################################################

-- Chọn database demo trong SSMS trước khi chạy.
GO
-- 01   2.1.a Thêm
BEGIN TRY
 BEGIN TRAN;
 SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='KY_TEST';
EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='KY_TEST',
      @pham_vi_ap_dung='tất cả', @gia_tri='3';
SELECT * FROM THAM_SO_HE_THONG WHERE ma_tham_so='KY_TEST';IF NOT (EXISTS(SELECT 1 FROM THAM_SO_HE_THONG WHERE ma_tham_so='KY_TEST' AND gia_tri='3')) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 01: 2.1.a Thêm';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 02   Sai quyền
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND003', @ma_tham_so='KY_TEST',
      @pham_vi_ap_dung='tất cả', @gia_tri='3';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Chỉ quản trị viên', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 02' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 03   Trùng khóa
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='SO_NGAY_GIU_CHO',
      @pham_vi_ap_dung='tất cả', @gia_tri='3';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Tham số đã tồn tại', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 03' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 04   Sai phạm vi
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='KY_TEST',
      @pham_vi_ap_dung='abc', @gia_tri='3';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Phạm vi áp dụng không hợp lệ', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 04' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 05   Giờ sai
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='GIO_BAT_DAU',
      @pham_vi_ap_dung='ca sáng', @gia_tri='27:61';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Giờ phải có dạng HH:MM', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 05' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06   Sai tỷ lệ
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='TY_LE_PHAT_MAT',
      @pham_vi_ap_dung='tất cả', @gia_tri='99';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'tối thiểu 100%', ERROR_MESSAGE()) = 0 THROW;
 SELECT 'PASS 06' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06a Giờ bắt đầu phải trước
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='GIO_BAT_DAU',
        @pham_vi_ap_dung='ca sáng', @gia_tri='11:30';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Giờ bắt đầu phải trước', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06a' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06b Quy định mượn
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='SO_NGAY_MUON',
        @pham_vi_ap_dung='tất cả', @gia_tri='7';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Quy định mượn', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06b' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06c phải lớn hơn 0
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='MUC_PHAT_QUA_HAN',
        @pham_vi_ap_dung='tất cả', @gia_tri='0';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'phải lớn hơn 0', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06c' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06d Giờ kết thúc phải sau
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='GIO_KET_THUC',
        @pham_vi_ap_dung='ca sáng', @gia_tri='06:59';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Giờ kết thúc phải sau', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06d' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 06e Tham số dùng chung
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_them_tham_so @ma_nv_thuc_hien='ND001', @ma_tham_so='NGUONG_NO_PHAT',
        @pham_vi_ap_dung='sinh viên', @gia_tri='5';
    ROLLBACK TRANSACTION;
    THROW 51999, N'FAIL: Ca lỗi đã được chấp nhận.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 50033 OR CHARINDEX(N'Tham số dùng chung', ERROR_MESSAGE()) = 0 THROW;
    SELECT 'PASS 06e' AS ket_qua, ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 07   2.2.a INSERT hợp lệ
BEGIN TRY
 BEGIN TRAN;
 INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet) VALUES('PPTEST','quá hạn',2000,GETDATE(),'PM006',1); SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST';
 ROLLBACK;
 PRINT N'PASS 07: 2.2.a INSERT hợp lệ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 08   INSERT mới đã thu
BEGIN TRY
 BEGIN TRAN;
 INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet,trang_thai,ngay_thu,phuong_thuc_thu,ma_nv_thu) VALUES('PPTEST','quá hạn',2000,GETDATE(),'PM006',1,'đã thu',GETDATE(),'tiền mặt','ND003');
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 THROW;
 SELECT 'PASS 08' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 09   Thu đúng
BEGIN TRY
 BEGIN TRAN;
 SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003'; EXEC dbo.sp_thu_phat 'PP003','ND003','tiền mặt'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003';IF NOT (EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003' AND trang_thai='đã thu')) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 09: Thu đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 10   Sửa nhiều dòng gồm phiếu đã thu
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET so_tien=so_tien+1 WHERE ma_phieu_phat IN ('PP001','PP003');
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50017 THROW;
 SELECT 'PASS 10' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 11   Xóa đã thu
BEGIN TRY
 BEGIN TRAN;
 DELETE PHIEU_PHAT WHERE ma_phieu_phat='PP001';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50019 THROW;
 SELECT 'PASS 11' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 12   Xóa chưa thu
BEGIN TRY
 BEGIN TRAN;
 DELETE PHIEU_PHAT WHERE ma_phieu_phat='PP003'; IF @@ROWCOUNT<>1 THROW 51998,N'Sai số dòng.',1;
 ROLLBACK;
 PRINT N'PASS 12: Xóa chưa thu';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 13   Hủy đúng
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_phieu_phat 'PP003','ND003',N'Điều chỉnh'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 PRINT N'PASS 13: Hủy đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 14   Hủy lại
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_phieu_phat 'PP002','ND003','Test';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 THROW;
 SELECT 'PASS 14' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 15   Thu lại
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_thu_phat 'PP001','ND003','tiền mặt';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50017 THROW;
 SELECT 'PASS 15' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- Kiểm tra trực tiếp trigger khi mở lại phiếu đã hủy, không đi qua thủ tục.
BEGIN TRY
 BEGIN TRAN;
 UPDATE dbo.PHIEU_PHAT SET trang_thai='chua_thu', ly_do_huy=NULL WHERE ma_phieu_phat='PP002';
 ROLLBACK;
 THROW 51999,N'Trigger chưa chặn mở lại phiếu đã hủy.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50035 THROW;
 PRINT N'ĐẠT: trigger đã chặn mở lại phiếu.';
END CATCH;
GO

-- 16   Đánh giá đúng
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_danh_gia 'ND014','TL002',4,N'Rõ ràng'; SELECT * FROM DANH_GIA WHERE ma_doc_gia='ND014';
 ROLLBACK;
 PRINT N'PASS 16: Đánh giá đúng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 17   BR18 ghi trực tiếp
BEGIN TRY
 BEGIN TRAN;
 INSERT DANH_GIA(ma_doc_gia,ma_tai_lieu,so_sao,ngay_danh_gia) VALUES('ND018','TL001',5,GETDATE());
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50018 THROW;
 SELECT 'PASS 17' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 18   Hủy và cấp lại FIFO
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_dat_truoc 'DT001','ND018';IF NOT (EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_dat_truoc='DT002' AND trang_thai='sẵn sàng nhận')) THROW 51998,N'Sai kết quả mong đợi.',1; SELECT * FROM DAT_TRUOC WHERE ma_dat_truoc IN ('DT001','DT002');
 ROLLBACK;
 PRINT N'PASS 18: Hủy và cấp lại FIFO';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 19   Sai chủ yêu cầu
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_huy_dat_truoc 'DT001','ND011';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50014 THROW;
 SELECT 'PASS 19' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 20   Sai mã bản sao
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_phan_bo_ban_sao 'TL002',-1;
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50012 THROW;
 SELECT 'PASS 20' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 21   Đặt hợp lệ
BEGIN TRY
 BEGIN TRAN;
 UPDATE THE_THU_VIEN SET ngay_cap=DATEADD(day,-1,GETDATE()),ngay_het_han=DATEADD(day,60,GETDATE()),trang_thai='hoạt động' WHERE ma_doc_gia='ND022';
UPDATE BAN_SAO SET tinh_trang='đang mượn' WHERE ma_tai_lieu='TL001' AND tinh_trang='sẵn sàng' AND so_thu_tu_ban_sao=1;
EXEC dbo.sp_dat_truoc 'DTTEST','ND022','TL001'; SELECT * FROM DAT_TRUOC WHERE ma_dat_truoc='DTTEST';
 ROLLBACK;
 PRINT N'PASS 21: Đặt hợp lệ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 22   Sai tài liệu
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_dat_truoc 'DTTEST','ND022','TLNONE';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50013 THROW;
 SELECT 'PASS 22' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 23   Phần thêm lập phạt thật
BEGIN TRY
 BEGIN TRAN;
 UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te=DATEADD(day,3,han_tra),ma_nv_nhan_tra='ND003',tinh_trang_khi_tra='bình thường' WHERE ma_phieu_muon='PM002' AND stt=1; EXEC dbo.sp_lap_phieu_phat 'PPTEST','PM002',1,'quá hạn',NULL,'ND003'; SELECT * FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST';IF NOT (EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPTEST' AND so_tien=6000)) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 23: Phần thêm lập phạt thật';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 24   Chưa trả
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_lap_phieu_phat 'PPTEST','PM002',1,'quá hạn',NULL,'ND003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50029 THROW;
 SELECT 'PASS 24' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 25   Trần hư hỏng
BEGIN TRY
 BEGIN TRAN;
 UPDATE CHI_TIET_PHIEU_MUON SET ngay_tra_thuc_te=DATEADD(day,400,han_tra),ma_nv_nhan_tra='ND003',tinh_trang_khi_tra='hư hỏng' WHERE ma_phieu_muon='PM002' AND stt=1; EXEC dbo.sp_lap_phieu_phat 'PPT1','PM002',1,'quá hạn',NULL,'ND003'; EXEC dbo.sp_lap_phieu_phat 'PPT2','PM002',1,'hư hỏng',999999,'ND003'; DECLARE @gia_bia decimal(18,0), @ngay_phat decimal(18,4), @ty_le decimal(18,4);
 SELECT @gia_bia=t.gia_bia FROM CHI_TIET_PHIEU_MUON c JOIN TAI_LIEU t ON t.ma_tai_lieu=c.ma_tai_lieu WHERE c.ma_phieu_muon='PM002' AND c.stt=1;
 SELECT @ngay_phat=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('MUC_PHAT_QUA_HAN','tất cả')),
        @ty_le=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('TY_LE_PHAT_MAT','tất cả'));
 DECLARE @qh decimal(18,0)=CASE WHEN 400*@ngay_phat>@gia_bia THEN @gia_bia ELSE 400*@ngay_phat END;
 DECLARE @hh decimal(18,0);
 SELECT @hh=MIN(v) FROM (VALUES (CAST(999999 AS decimal(18,0))),(@gia_bia),(ROUND(@gia_bia*@ty_le/100,0)-@qh)) x(v);
 IF NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPT1' AND so_tien=@qh)
 OR NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_phat='PPT2' AND so_tien=@hh)
 THROW 51998,N'BR16: Số tiền lưu trên phiếu khác mức trần dự kiến.',1;
 SELECT * FROM PHIEU_PHAT WHERE ma_phieu_muon='PM002';
 ROLLBACK;
 PRINT N'PASS 25: Trần hư hỏng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 26   CHECK DAT_TRUOC dt_title
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET ma_tai_lieu_giu_cho='TL001' WHERE ma_dat_truoc='DT005';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_title',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 26' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 27   CHECK DAT_TRUOC dt_state
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET trang_thai='sai' WHERE ma_dat_truoc='DT006';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_state',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 27' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 28   CHECK DAT_TRUOC dt_date
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET han_nhan=DATEADD(day,-1,ngay_dat) WHERE ma_dat_truoc='DT007';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_date',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 28' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 29   CHECK DAT_TRUOC dt_pair
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET so_thu_tu_giu_cho=NULL WHERE ma_dat_truoc='DT007';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_pair',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 29' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 30   CHECK DAT_TRUOC dt_ready
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET han_nhan=NULL WHERE ma_dat_truoc='DT001';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_ready',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 30' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 31   CHECK DAT_TRUOC dt_wait
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET han_nhan=DATEADD(day,1,ngay_dat) WHERE ma_dat_truoc='DT002';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dt_wait',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 31' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 32   CHECK DAT_TRUOC so_thu_tu_giu_cho=0
BEGIN TRY
 BEGIN TRAN;
 UPDATE DAT_TRUOC SET so_thu_tu_giu_cho=0 WHERE ma_dat_truoc='DT007';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 THROW;
 SELECT 'PASS 32' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 33   CHECK PHIEU_PHAT pp_money
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET so_tien=-1 WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_money',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 33' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 34   CHECK PHIEU_PHAT pp_type
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET loai_phat='sai' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_type',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 34' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 35   CHECK PHIEU_PHAT stt_chi_tiet=0
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET stt_chi_tiet=0 WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 THROW;
 SELECT 'PASS 35' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 36   CHECK PHIEU_PHAT trang_thai='sai'
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='sai' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 THROW;
 SELECT 'PASS 36' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 37   CHECK PHIEU_PHAT pp_cancel
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã hủy' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_cancel',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 37' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 38   CHECK PHIEU_PHAT pp_payment
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=GETDATE(),phuong_thuc_thu='tiền mặt' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_payment',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 38' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 39   CHECK PHIEU_PHAT pp_method
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=GETDATE(),phuong_thuc_thu='sai',ma_nv_thu='ND003' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_method',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 39' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 40   CHECK PHIEU_PHAT pp_date
BEGIN TRY
 BEGIN TRAN;
 UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=DATEADD(day,-1,ngay_lap),phuong_thuc_thu='tiền mặt',ma_nv_thu='ND003' WHERE ma_phieu_phat='PP003';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_pp_date',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 40' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 41   CHECK DANH_GIA dg_star
BEGIN TRY
 BEGIN TRAN;
 UPDATE DANH_GIA SET so_sao=6 WHERE ma_doc_gia='ND014';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dg_star',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 41' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 42   CHECK DANH_GIA dg_state
BEGIN TRY
 BEGIN TRAN;
 UPDATE DANH_GIA SET trang_thai_hien_thi='sai' WHERE ma_doc_gia='ND014';
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR CHARINDEX('chk_d_dg_state',ERROR_MESSAGE())=0 THROW;
 SELECT 'PASS 42' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 43   Khóa thẻ tài khoản và hủy giữ chỗ
BEGIN TRY
 BEGIN TRAN;
 UPDATE NGUOI_DUNG SET trang_thai_tai_khoan='khóa' WHERE ma_nguoi_dung='ND018'; EXEC dbo.sp_d_huy_dat_truoc_he_thong 'ND018',NULL;IF NOT (EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_dat_truoc='DT001' AND trang_thai='đã hủy')) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 43: Khóa thẻ tài khoản và hủy giữ chỗ';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO
-- 44   Từ chối hủy hệ thống khi tài khoản còn hoạt động
BEGIN TRY
 BEGIN TRAN;
 EXEC dbo.sp_d_huy_dat_truoc_he_thong 'ND018',NULL;
 ROLLBACK;
 THROW 51999,N'FAIL: Câu lệnh sai đã lọt qua.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50014 THROW;
 SELECT 'PASS 44' AS ket_qua,ERROR_MESSAGE() AS loi_du_kien;
END CATCH;
GO
-- 45   Hàm tổng nợ và vị trí đầu hàng
BEGIN TRY
 BEGIN TRAN;
 SELECT dbo.fn_tong_no_phat('ND016') AS no,dbo.fn_thu_tu_hang_doi('DT002') AS vi_tri;IF NOT (dbo.fn_tong_no_phat('ND016')=1200000 AND ISNULL(dbo.fn_thu_tu_hang_doi('DT002'),0)=1) THROW 51998,N'Sai kết quả mong đợi.',1;
 ROLLBACK;
 PRINT N'PASS 45: Hàm tổng nợ và vị trí đầu hàng';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
GO

-- 46   BR18 - đổi đánh giá qua tài liệu chưa từng mượn
BEGIN TRY
 BEGIN TRAN;
 UPDATE DANH_GIA SET ma_tai_lieu='TL002' WHERE ma_doc_gia='ND015' AND ma_tai_lieu='TL001';
 ROLLBACK;
 THROW 51999,N'FAIL: Đổi được tài liệu chưa từng mượn.',1;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50018 THROW;
END CATCH;
GO
-- 47   FR33 - kiểm tra tổng hai tháng trên seed đã chốt
IF NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ngay_lap>='20260301' AND ngay_lap<'20260401' AND trang_thai<>'đã hủy' AND loai_phat='mất' HAVING SUM(so_tien)=1200000)
 OR NOT EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ngay_lap>='20260401' AND ngay_lap<'20260501' AND trang_thai<>'đã hủy' AND loai_phat='quá hạn' HAVING SUM(so_tien)=12000)
 THROW 51998,N'FR33: Kiểm tra seed và tổng tháng.',1;
GO
-- 48   BR13 - còn bản khả dụng thì không cho đặt
BEGIN TRY
 BEGIN TRAN;
 UPDATE THE_THU_VIEN SET ngay_cap=DATEADD(day,-1,GETDATE()),ngay_het_han=DATEADD(day,60,GETDATE()),trang_thai='hoạt động' WHERE ma_doc_gia='ND022';
 UPDATE BAN_SAO SET tinh_trang='sẵn sàng' WHERE ma_tai_lieu='TL001' AND so_thu_tu_ban_sao=1;
 EXEC dbo.sp_dat_truoc 'DTTEST','ND022','TL001';
 ROLLBACK;
 THROW 51999,N'FAIL: Cho đặt khi còn bản khả dụng.',1;
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>50013 THROW;
END CATCH;
GO
-- 49   Hàm fn_phat_tam_tinh - ca lỗi đầu vào (NULL, rỗng, không tồn tại)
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
-- 50   Hàm fn_phat_tam_tinh - ca đúng (độc giả quá hạn ND012 và không quá hạn ND004)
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
GO

-- ######################################################################
-- ##### NGUỒN: tests/E_ca_truc_thong_ke.sql
-- ######################################################################

-- =====================================================================
-- LibMS | tests/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Ca thử: mỗi thủ tục ít nhất 1 ca chạy đúng và 1 ca bị chặn đúng BR.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Ca thử cho từng thủ tục, hàm, trigger của mảng E

-- demo insert
-- Ca lỗi 1: Mã tham số để trống
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = '',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 2: Phạm vi áp dụng không hợp lệ
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'DEMO_LINH',
        @pham_vi_ap_dung = 'không hợp lệ',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- Ca lỗi 3: Giá trị tham số để trống
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'DEMO_LINH',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 4: Tỉ lệ phạt mất nhỏ hơn 100%
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'TY_LE_PHAT_MAT',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '50';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- Ca lỗi 5: Thêm tham số đã tồn tại
BEGIN TRY
    EXEC dbo.sp_them_tham_so
        @ma_tham_so = 'SO_CUON_TOI_DA',
        @pham_vi_ap_dung = 'sinh viên',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- THÀNH CÔNG
BEGIN TRANSACTION;

SELECT *
FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'DEMO_LINH_INSERT';
EXEC dbo.sp_them_tham_so
    @ma_tham_so = 'DEMO_LINH_INSERT',
    @pham_vi_ap_dung = 'tất cả',
    @gia_tri = '10',
    @don_vi = N'đơn vị',
    @mo_ta = N'Tham số dùng để demo INSERT';

ROLLBACK TRANSACTION;
GO

-- demo update
-- Ca lỗi 1: Giá trị tham số không đúng định dạng số
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'SO_CUON_TOI_DA',
        @pham_vi_ap_dung = 'sinh viên',
        @gia_tri = 'abc';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 2: Mã tham số không tồn tại
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'DEMO_KHONG_TON_TAI',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- Ca lỗi 3: Phạm vi áp dụng không hợp lệ
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'SO_CUON_TOI_DA',
        @pham_vi_ap_dung = 'không hợp lệ',
        @gia_tri = '10';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- Ca lỗi 4: Tỉ lệ phạt mất nhỏ hơn 100%
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so
        @ma_tham_so = 'TY_LE_PHAT_MAT',
        @pham_vi_ap_dung = 'tất cả',
        @gia_tri = '50';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO


-- thành công
BEGIN TRANSACTION;

-- Kiểm tra giá trị trước khi cập nhật
SELECT *
FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'SO_CUON_TOI_DA'
  AND pham_vi_ap_dung = 'sinh viên';

-- Cập nhật tham số
EXEC dbo.sp_cap_nhat_tham_so
    @ma_tham_so = 'SO_CUON_TOI_DA',
    @pham_vi_ap_dung = 'sinh viên',
    @gia_tri = '6';

-- Kiểm tra giá trị sau khi cập nhật
SELECT *
FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so = 'SO_CUON_TOI_DA'
  AND pham_vi_ap_dung = 'sinh viên';

-- Hoàn tác dữ liệu demo
ROLLBACK TRANSACTION;
GO



-- demo 2.3
-- lỗi 
BEGIN TRY
    EXEC dbo.sp_het_han_giu_cho
        @ngay_xet = NULL;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Ma_loi,
           ERROR_MESSAGE() AS Noi_dung_loi;
END CATCH;
GO

-- thành công
BEGIN TRANSACTION;

-- Kiểm tra các yêu cầu đang sẵn sàng nhận
SELECT *
FROM dbo.DAT_TRUOC
WHERE trang_thai = N'sẵn sàng nhận';

-- Tính ngày xét trước khi gọi stored procedure
DECLARE @ngay_xet_demo DATETIME = DATEADD(DAY, 4, GETDATE());

-- Thực hiện xét hết hạn
EXEC dbo.sp_het_han_giu_cho
    @ngay_xet = @ngay_xet_demo;

-- Kiểm tra các yêu cầu sau khi xử lý
SELECT *
FROM dbo.DAT_TRUOC
WHERE trang_thai IN (N'hết hạn', N'sẵn sàng nhận');

-- Hoàn tác toàn bộ thay đổi của demo
ROLLBACK TRANSACTION;
GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
