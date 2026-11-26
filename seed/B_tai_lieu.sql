-- =====================================================================
-- LibMS | seed/B_tai_lieu.sql
-- Mảng B: Tài liệu, bản sao, nhập kho
-- Người phụ trách: Châu Mạnh Phát
-- Nội dung: INSERT dữ liệu mẫu, chỉ dùng mã trong khoảng của mảng mình.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================

USE libms;
GO

-- Việc cần làm:
--   [x] Khoảng mã: TL001–TL040, tác giả TG001–, NXB NXB01–, thể loại TLO01–, khu vực KV01–KV06, NCC NCC01–NCC05, phiếu nhập PN001–
--   [x] Làm sớm sau A. Phủ đủ: sách in, giáo trình, luận văn (ma_nxb NULL), e-book (có đường dẫn, không bản sao); bản sao đủ 6 trạng thái; khu vực đủ 4 loại; thể loại cha-con 3 cấp; tài liệu ngừng phục vụ.

-- =====================================================================
-- 1. THỂ LOẠI (TLO01 - ...)
-- * TLO01, TLO04: Thể loại gốc (ma_the_loai_cha = NULL)
-- * TLO02, TLO05: Thể loại cấp 2
-- * TLO03, TLO06: Thể loại cấp 3
-- =====================================================================
INSERT INTO THE_LOAI (ma_the_loai, ten_the_loai, mo_ta, ma_the_loai_cha) VALUES
('TLO01', N'Khoa học Công nghệ', N'Các tài liệu kỹ thuật và công nghệ', NULL),
('TLO02', N'Công nghệ thông tin', N'Tài liệu chuyên ngành CNTT', 'TLO01'),
('TLO03', N'Kỹ thuật Lập trình', N'Các sách về lập trình goto, có cấu trúc và hướng đối tượng', 'TLO02'),
('TLO04', N'Khoa học Cơ bản', N'Các tài liệu khoa học tự nhiên', NULL),
('TLO05', N'Toán cao cấp', N'Tài liệu các môn toán đại cương', 'TLO04'),
('TLO06', N'Giải tích', N'Các sách về bộ môn giải tích', 'TLO04');

-- =====================================================================
-- 2. NHÀ XUẤT BẢN & SĐT (NXB01 - ...)
-- * NXB01: NXB trong nước
-- * NXB02: NXB trong nước
-- * NXB03: NXB quốc tế
-- =====================================================================
INSERT INTO NHA_XUAT_BAN (ma_nxb, ten_nxb, email, so_nha, duong, phuong_xa, tinh_thanh) VALUES
('NXB01', N'NXB Đại học Quốc gia TP.HCM', 'ttmtien.nxb@vnuhcm.edu.vn', '1', N'Võ Trường Toản', N'Thủ Đức', N'Thành phố Hồ Chí Minh'),
('NXB02', N'NXB Khoa học và Kỹ thuật', 'nhaxuatbankhkt@gmail.com', '70', N'Trần Hưng Đạo', N'Cửa Nam', N'Hà Nội'),
('NXB03', N'Cengage Learning', 'contact@cengage.com', '200', N'Pier 4 Boulevard', N'Boston', N'Massachusetts');

INSERT INTO NXB_SDT (ma_nxb, so_dien_thoai) VALUES
('NXB01', '02862726361'),
('NXB02', '0982435558'),
('NXB03', '18003549706');

-- =====================================================================
-- 3. TÁC GIẢ (TG001 - ...)
-- * TG001, TG002: Tác giả trong nước (nam_sinh NULL)
-- * TG003: Tác giả quốc tế
-- * TG004: Tác giả quốc tế (nam_sinh NULL)
-- * TG005: Tác giả James Stewart
-- =====================================================================
INSERT INTO TAC_GIA (ma_tac_gia, ho, ten_dem, ten, quoc_tich, nam_sinh, tieu_su) VALUES
('TG001', N'Nguyễn', N'Trung', N'Trực', N'Việt Nam', NULL, N'Tác giả sách Kỹ thuật Lập trình'),
('TG002', N'Nguyễn', N'Hoàng', N'Hiếu', N'Việt Nam', NULL, N'Học viên Cao học HCMUT'),
('TG003', N'Elmasri', N'', N'Ramez', N'Mỹ', 1950, N'Tác giả sách Fundamentals of Database Systems'),
('TG004', N'Fruton', N'S.', N'Joseph', N'Mỹ', NULL, N'Tác giả sách Molecules and life'),
('TG005', N'Stewart', N'', N'James', N'Canada', 1941, N'Giáo sư toán học, tác giả sách Calculus');

-- =====================================================================
-- 4. TÀI LIỆU (TL001 - TL040)
-- * TL001: sách in (trạng thái: đang phục vụ)
-- * TL002: giáo trình
-- * TL003: luận văn (ma_nxb BẮT BUỘC là NULL)
-- * TL004: e-book (BẮT BUỘC có duong_dan_dien_tu) - Dữ liệu thật từ Internet Archive dùng làm minh họa
-- * TL005: sách in (trạng thái: ngừng phục vụ)
-- =====================================================================
INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, lan_tai_ban, so_trang, ngon_ngu, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, tom_tat, duong_dan_dien_tu, ma_nxb) VALUES
('TL001', 'QP517', N'Molecules and life', 1972, 1, 579, N'Tiếng Anh', N'sách in', N'đang phục vụ', 800000, N'Historical essays on biochemistry', NULL, 'NXB02'),
('TL002', '9786047362844', N'Kỹ thuật Lập trình', 2018, 1, 945, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 155000, N'Giáo trình chuẩn HCMUT', NULL, 'NXB01'),
('TL003', NULL, N'Giảm vị đắng của dịch thủy phân protein thịt hến (Corbiculidae sp.)', 2025, 1, 123, N'Tiếng Việt', N'luận văn', N'đang phục vụ', 0, N'Nghiên cứu khoa học', NULL, NULL),
('TL004', '9780495841333', N'Calculus, 6E', 2008, 6, 1386, N'English', N'e-book', N'đang phục vụ', 0, N'Custom Edition For Vanderbilt University', 'https://archive.org/details/isbn_9780495841333', 'NXB03'),
('TL005', '9789999999999', N'Sách cũ ngừng lưu hành', 2000, 1, 100, N'Tiếng Việt', N'sách in', N'ngừng phục vụ', 50000, N'Tài liệu đã lỗi thời', NULL, 'NXB01');

-- =====================================================================
-- 5. CÁC BẢNG LIÊN KẾT TÀI LIỆU (VIET, THUOC, TAI_LIEU_TU_KHOA)
-- * Phủ đủ vai trò: 'tác giả chính', 'chủ biên'
-- * Thuộc đủ các thể loại đã tạo
-- * Có từ khóa tương ứng
-- =====================================================================
INSERT INTO VIET (ma_tac_gia, ma_tai_lieu, vai_tro, thu_tu_tac_gia) VALUES
('TG004', 'TL001', N'tác giả chính', 1), 
('TG001', 'TL002', N'chủ biên', 1),
('TG002', 'TL003', N'tác giả chính', 1),
('TG005', 'TL004', N'tác giả chính', 1);

INSERT INTO THUOC (ma_tai_lieu, ma_the_loai) VALUES
('TL001', 'TLO04'),
('TL002', 'TLO03'),
('TL003', 'TLO01'),
('TL004', 'TLO06');

INSERT INTO TAI_LIEU_TU_KHOA (ma_tai_lieu, tu_khoa) VALUES
('TL001', N'Chemistry'),
('TL001', N'Biology'),
('TL002', N'Fundamental programming'), 
('TL003', N'Protein thịt hến'),
('TL004', N'Calculus');

-- =====================================================================
-- 6. KHU VỰC (KV01 - KV06)
-- * Phủ đủ 4 loại khu vực: 'mượn về', 'đọc tại chỗ', 'tham khảo', 'luận văn'
-- =====================================================================
INSERT INTO KHU_VUC (ma_khu_vuc, ten_khu_vuc, tang, suc_chua, loai_khu_vuc) VALUES
('KV01', N'Kho mượn về Sinh viên', 1, 5000, N'mượn về'),
('KV02', N'Phòng đọc tự học', 2, 200, N'đọc tại chỗ'),
('KV03', N'Phòng tài liệu chuyên ngành', 3, 100, N'tham khảo'),
('KV04', N'Kho Lưu chiểu & Luận văn', 4, 500, N'luận văn');

-- =====================================================================
-- 7. NHÀ CUNG CẤP & PHIẾU NHẬP
-- * Phủ 2 trạng thái NCC: 'đang hợp tác', 'ngừng hợp tác'
-- * Phủ 3 hình thức nhập: 'mua' (có NCC), 'nộp lưu chiểu' (không NCC), 'biếu tặng' (không NCC)
-- * Lưu ý: Kiểm tra mã nhân viên trong seed/A_... (dải ND001-ND010) để khớp khóa ngoại
-- =====================================================================
INSERT INTO NHA_CUNG_CAP (ma_ncc, ten_ncc, ma_so_thue, nguoi_lien_he, email, so_nha, duong, phuong_xa, tinh_thanh, trang_thai_hop_tac) VALUES
('NCC01', N'Nhà sách Fahasa', '0304201111', N'Nguyễn Văn A', 'contact@fahasa.com', '387', N'Hai Bà Trưng', N'Phường 8, Quận 3', N'TP.HCM', N'đang hợp tác'),
('NCC02', N'Công ty Sách Phương Nam', '0304202222', N'Lê Thị B', 'info@pnc.com.vn', '12', N'Lê Duẩn', N'Bến Nghé, Quận 1', N'TP.HCM', N'ngừng hợp tác');

INSERT INTO NCC_SDT (ma_ncc, so_dien_thoai) VALUES
('NCC01', '1900636467'),
('NCC02', '1900123456');

INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ghi_chu, ma_ncc, ma_nv_lap) VALUES
('PN001', '2026-10-01', N'mua', N'Nhập đợt 1', 'NCC01', 'ND001'),
('PN002', '2026-10-15', N'nộp lưu chiểu', N'Sinh viên nộp luận văn', NULL, 'ND001'),
('PN003', '2026-10-20', N'biếu tặng', N'Trường bạn biếu tặng', NULL, 'ND001');

INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu) VALUES
('PN001', 1, 5, 800000, 'TL001'),
('PN001', 2, 2, 155000, 'TL002'),
('PN002', 1, 1, 0, 'TL003');

-- =====================================================================
-- 8. BẢN SAO
-- * TL001: Phủ đủ 5 trạng thái ('sẵn sàng', 'đang mượn', 'đang giữ chỗ', 'hư hỏng', 'mất')
-- * TL002: Trạng thái 'thanh lý'
-- * TL003 (Luận văn): Trạng thái 'sẵn sàng', xếp ở khu 'luận văn'
-- * TL004 (E-book): KHÔNG CÓ bản sao
-- =====================================================================
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
('TL001', 1, N'sẵn sàng', '2026-10-01', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 2, N'đang mượn', '2026-10-01', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 3, N'đang giữ chỗ', '2026-10-01', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 4, N'hư hỏng', '2026-10-01', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL001', 5, N'mất', '2026-10-01', 800000, N'Kệ A1', 'KV01', 'PN001', 1),
('TL002', 1, N'thanh lý', '2026-10-01', 155000, N'Kệ B2', 'KV03', 'PN001', 2),
('TL003', 1, N'sẵn sàng', '2026-10-15', 0, N'Kệ LV01', 'KV04', 'PN002', 1);

-- =====================================================================
-- 9. KHU VỰC SOẠN LỆNH TEST LỖI (BẪY NGHIỆP VỤ - CHỈ SOẠN, KHÔNG CHẠY)
-- Hướng dẫn: Bỏ dấu comment (--) khi cần chạy trực tiếp để demo báo lỗi.
-- =====================================================================

-- =====================================================================
-- 9. KHU VỰC SOẠN LỆNH TEST LỖI (BẪY NGHIỆP VỤ - CHỈ SOẠN, KHÔNG CHẠY CHUNG)
-- Hướng dẫn: Bôi đen TỪNG CÂU một rồi bấm F5 để kiểm tra báo lỗi.
-- =====================================================================

-- LỖI 1 (Test BR32 - Trigger BAN_SAO): Chèn bản sao Luận văn (TL003) vào khu 'mượn về' (KV01).
-- INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES ('TL003', 2, N'sẵn sàng', '2026-10-15', 0, N'Kệ A1', 'KV01', 'PN002', 1);

-- LỖI 2 (Test BR26 - Trigger BAN_SAO): Tạo bản sao vật lý cho 'e-book' (TL004).
-- INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES ('TL004', 1, N'sẵn sàng', '2026-10-20', 0, N'Kệ E1', 'KV02', NULL, NULL);

-- LỖI 3 (Test BR26 - Trigger CTPN): Nhập kho 'e-book' (TL004) vào chi tiết phiếu nhập.
-- INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu) VALUES ('PN003', 1, 10, 50000, 'TL004');

-- LỖI 4 (Test CHECK chk_phieu_nhap_ncc): Phiếu nhập 'mua' nhưng ma_ncc = NULL.
-- INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ghi_chu, ma_ncc, ma_nv_lap) VALUES ('PN004', '2026-10-21', N'mua', N'Lỗi nhập', NULL, 'ND001');

-- LỖI 5 (Test CHECK chk_phieu_nhap_ncc): Phiếu nhập 'biếu tặng' nhưng có ma_ncc.
-- INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ghi_chu, ma_ncc, ma_nv_lap) VALUES ('PN005', '2026-10-21', N'biếu tặng', N'Lỗi nhập', 'NCC01', 'ND001');

-- LỖI 6 (Test BR22 - Trigger THE_LOAI): Sửa TLO01 nhận cháu TLO03 làm cha -> tạo vòng lặp TLO01 -> TLO03 -> TLO02 -> TLO01.
-- UPDATE THE_LOAI SET ma_the_loai_cha = 'TLO03' WHERE ma_the_loai = 'TLO01';

-- LỖI 7 (Test BR36a - Trigger BAN_SAO): Đổi khu vực (KV01 -> KV02) khi bản sao TL001-2 đang ở trạng thái 'đang mượn'.
-- UPDATE BAN_SAO SET ma_khu_vuc = 'KV02' WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 2;

-- LỖI 8 (Test BR36b - Trigger BAN_SAO): Chuyển thẳng bản sao 'đang mượn' (TL001-2) sang 'thanh lý' (sai bước).
-- UPDATE BAN_SAO SET tinh_trang = N'thanh lý' WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 2;
GO