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
