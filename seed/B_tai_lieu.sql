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
-- ...
-- =====================================================================
INSERT INTO THE_LOAI (ma_the_loai, ten_the_loai, mo_ta, ma_the_loai_cha) VALUES
    ('TLO01', N'Khoa học Công nghệ', N'Các tài liệu thuộc lĩnh vực khoa học tự nhiên, kỹ thuật và công nghệ', NULL),
    ('TLO02', N'Công nghệ thông tin', N'Tài liệu về công nghệ thông tin, hệ thống máy tính và ứng dụng công nghệ', 'TLO01'),
    ('TLO03', N'Kỹ thuật Lập trình', N'Các tài liệu về lập trình có cấu trúc, lập trình hướng đối tượng và phát triển phần mềm', 'TLO02'),
    ('TLO04', N'Khoa học Cơ bản', N'Các tài liệu thuộc lĩnh vực toán học, vật lý, hóa học và khoa học tự nhiên cơ bản', NULL),
    ('TLO05', N'Toán cao cấp', N'Tài liệu về toán học đại cương, đại số tuyến tính và các phương pháp toán học', 'TLO04'),
    ('TLO06', N'Giải tích', N'Các tài liệu về giải tích toán học, giới hạn, đạo hàm và tích phân', 'TLO04'),
    ('TLO07', N'Văn học', N'Các tài liệu thuộc lĩnh vực văn học Việt Nam và văn học thế giới', NULL),
    ('TLO08', N'Văn học Việt Nam', N'Tác phẩm văn học của các tác giả Việt Nam qua các thời kỳ', 'TLO07'),
    ('TLO09', N'Tiểu thuyết', N'Các tác phẩm tiểu thuyết thuộc văn học Việt Nam qua các thời kỳ', 'TLO08'),
    ('TLO10', N'Kinh tế và Quản trị', N'Tài liệu về kinh tế học, quản trị và hoạt động kinh doanh', NULL),
    ('TLO11', N'Quản trị kinh doanh', N'Tài liệu về quản lý, điều hành doanh nghiệp và hoạch định chiến lược kinh doanh', 'TLO10'),
    ('TLO12', N'Marketing', N'Tài liệu về tiếp thị, nghiên cứu thị trường và xây dựng thương hiệu', 'TLO11');
GO
-- =====================================================================
-- 2. NHÀ XUẤT BẢN & SĐT (NXB01 - ...)
-- * NXB01: NXB trong nước
-- * NXB02: NXB trong nước
-- * NXB03: NXB quốc tế
-- =====================================================================
INSERT INTO NHA_XUAT_BAN (ma_nxb, ten_nxb, email, so_nha, duong, phuong_xa, tinh_thanh) VALUES
('NXB01', N'NXB Đại học Quốc gia TP.HCM', 'ttmtien.nxb@vnuhcm.edu.vn', '1', N'Võ Trường Toản', N'Thủ Đức', N'Thành phố Hồ Chí Minh'),
('NXB02', N'NXB Khoa học và Kỹ thuật', 'nhaxuatbankhkt@gmail.com', '70', N'Trần Hưng Đạo', N'Cửa Nam', N'Hà Nội'),
('NXB03', N'Cengage Learning', 'contact@cengage.com', '200', N'Pier 4 Boulevard', N'Boston', N'Massachusetts'),
('NXB04', N'NXB Trẻ', NULL, NULL, NULL, NULL, NULL),
('NXB05', N'NXB Kim Đồng', NULL, NULL, NULL, NULL, NULL),
('NXB06', N'NXB Giáo dục Việt Nam', NULL, NULL, NULL, NULL, NULL);
GO

INSERT INTO NXB_SDT (ma_nxb, so_dien_thoai) VALUES
('NXB01', '02862726361'),
('NXB02', '0982435558'),
('NXB03', '18003549706'),
('NXB04', '0000000004'),
('NXB05', '0000000005'),
('NXB06', '0000000006');
GO

-- =====================================================================
-- 3. TÁC GIẢ (TG001 - TG025)
-- * Phủ đủ tác giả trong nước & quốc tế, có/không năm sinh,
--   và đủ nhân sự để ghép vai trò: tác giả chính, đồng tác giả, chủ biên, dịch giả.
-- =====================================================================
INSERT INTO TAC_GIA (ma_tac_gia, ho, ten_dem, ten, quoc_tich, nam_sinh, tieu_su) VALUES
('TG001', N'Nguyễn', N'Trung', N'Trực', N'Việt Nam', NULL, N'Tác giả sách Kỹ thuật Lập trình'),
('TG002', N'Nguyễn', N'Hoàng', N'Hiếu', N'Việt Nam', NULL, N'Học viên Cao học HCMUT'),
('TG003', N'Elmasri', N'', N'Ramez', N'Mỹ', 1950, N'Tác giả sách Fundamentals of Database Systems'),
('TG004', N'Fruton', N'S.', N'Joseph', N'Mỹ', NULL, N'Tác giả sách Molecules and life'),
('TG005', N'Stewart', N'', N'James', N'Canada', 1941, N'Giáo sư toán học, tác giả sách Calculus'),
-- Nhóm tác giả CNTT & Lập trình (TLO01 - TLO03)
('TG006', N'Navathe', N'B.', N'Shamkant', N'Mỹ', 1947, N'Đồng tác giả giáo trình Fundamentals of Database Systems'),
('TG007', N'Martin', N'C.', N'Robert', N'Mỹ', 1952, N'Kỹ sư phần mềm, tác giả sách Clean Code'),
('TG008', N'Cormen', N'H.', N'Thomas', N'Mỹ', 1956, N'Giáo sư khoa học máy tính, đồng tác giả Introduction to Algorithms'),
('TG009', N'Lê', N'Minh', N'Hoàng', N'Việt Nam', 1965, N'Tác giả sách Giải thuật và Lập trình'),
('TG010', N'Trần', N'Đan', N'Thư', N'Việt Nam', NULL, N'Giảng viên CNTT, chủ biên giáo trình Nhập môn Lập trình'),
-- Nhóm tác giả Toán học & Khoa học cơ bản (TLO04 - TLO06)
('TG011', N'Nguyễn', N'Đình', N'Trí', N'Việt Nam', 1933, N'Giáo sư toán học, chủ biên bộ giáo trình Toán học cao cấp'),
('TG012', N'Đỗ', N'Công', N'Khanh', N'Việt Nam', NULL, N'Giảng viên Đại học Bách Khoa TP.HCM, tác giả giáo trình Giải tích'),
('TG013', N'Lay', N'C.', N'David', N'Mỹ', 1940, N'Tác giả sách Đại số tuyến tính và ứng dụng'),
('TG014', N'Phạm', N'Hoàng', N'Quân', N'Việt Nam', 1978, N'Nghiên cứu sinh chuyên ngành Toán ứng dụng'),
-- Nhóm tác giả Văn học & Tiểu thuyết (TLO07 - TLO09)
('TG015', N'Nguyễn', N'Nhật', N'Ánh', N'Việt Nam', 1955, N'Nhà văn Việt Nam chuyên viết truyện dài và tiểu thuyết'),
('TG016', N'Nam', N'', N'Cao', N'Việt Nam', 1915, N'Nhà văn hiện thực xuất sắc của văn học Việt Nam hiện đại'),
('TG017', N'Vũ', N'Trọng', N'Phụng', N'Việt Nam', 1912, N'Nhà văn, nhà báo nổi tiếng với các tiểu thuyết trào phúng'),
('TG018', N'Tô', N'', N'Hoài', N'Việt Nam', 1920, N'Nhà văn lớn của văn học hiện đại Việt Nam'),
('TG019', N'Murakami', N'', N'Haruki', N'Nhật Bản', 1949, N'Tiểu thuyết gia đương đại nổi tiếng người Nhật Bản'),
('TG020', N'Lương', N'Việt', N'Dũng', N'Việt Nam', 1982, N'Dịch giả các tác phẩm văn học Nhật Bản và Âu Mỹ'),
-- Nhóm tác giả Kinh tế, Quản trị & Marketing (TLO10 - TLO12)
('TG021', N'Kotler', N'', N'Philip', N'Mỹ', 1931, N'Giáo sư Marketing, tác giả sách Principles of Marketing'),
('TG022', N'Armstrong', N'', N'Gary', N'Mỹ', 1945, N'Đồng tác giả sách Principles of Marketing'),
('TG023', N'Drucker', N'F.', N'Peter', N'Áo', 1909, N'Chuyên gia tư vấn quản trị, cha đẻ của quản trị kinh doanh hiện đại'),
('TG024', N'Nguyễn', N'Thị', N'Liên', N'Việt Nam', 1972, N'Giảng viên kinh tế, chủ biên giáo trình Quản trị học'),
('TG025', N'Vũ', N'Minh', N'Khang', N'Việt Nam', 1985, N'Dịch giả chuyên ngành kinh tế và quản trị kinh doanh');
GO

-- =====================================================================
-- 4. TÀI LIỆU (TL001 - TL035, dải quy định TL001 - TL040)
-- * TL001 - TL005: Bộ mẫu biên phủ đủ 4 loại tài liệu & trạng thái ngừng phục vụ
-- * TL006 - TL013: Nhánh Công nghệ thông tin & Kỹ thuật Lập trình (TLO01 - TLO03)
-- * TL014 - TL020: Nhánh Khoa học Cơ bản & Toán cao cấp (TLO04 - TLO06)
-- * TL021 - TL028: Nhánh Văn học Việt Nam & Tiểu thuyết (TLO07 - TLO09)
-- * TL029 - TL035: Nhánh Kinh tế, Quản trị & Marketing (TLO10 - TLO12)
-- * Quy ước đồng nhất:
--   - loai_tai_lieu chỉ dùng: N'sách in', N'giáo trình', N'luận văn', N'e-book'
--   - luận văn (TL003, TL012, TL019, TL034): isbn = NULL, gia_bia = NULL, ma_nxb = NULL
--   - e-book (TL004, TL013, TL020, TL028): bắt buộc có duong_dan_dien_tu, không có bản sao vật lý
-- =====================================================================
INSERT INTO TAI_LIEU (ma_tai_lieu, isbn, tieu_de, nam_xuat_ban, lan_tai_ban, so_trang, ngon_ngu, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, tom_tat, duong_dan_dien_tu, ma_nxb) VALUES
-- Nhóm nền tảng (TL001 - TL005)
('TL001', 'QP517', N'Molecules and life', 1972, 1, 579, N'Tiếng Anh', N'sách in', N'đang phục vụ', 800000, N'Historical essays on biochemistry', NULL, 'NXB02'),
('TL002', '9786047362844', N'Kỹ thuật Lập trình', 2018, 1, 945, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 155000, N'Giáo trình chuẩn HCMUT', NULL, 'NXB01'),
('TL003', NULL, N'Giảm vị đắng của dịch thủy phân protein thịt hến (Corbiculidae sp.)', 2025, 1, 123, N'Tiếng Việt', N'luận văn', N'đang phục vụ', NULL, N'Nghiên cứu khoa học công nghệ thực phẩm', NULL, NULL),
('TL004', '9780495841333', N'Calculus, 6E', 2008, 6, 1386, N'English', N'e-book', N'đang phục vụ', 0, N'Custom Edition For Vanderbilt University', 'https://archive.org/details/isbn_9780495841333', 'NXB03'),
('TL005', '9789999999999', N'Sách cũ ngừng lưu hành', 2000, 1, 100, N'Tiếng Việt', N'sách in', N'ngừng phục vụ', 50000, N'Tài liệu đã lỗi thời', NULL, 'NXB01'),

-- Nhánh Công nghệ thông tin & Lập trình (TL006 - TL013)
('TL006', '9780133970777', N'Fundamentals of Database Systems (7th Edition)', 2015, 7, 1272, N'Tiếng Anh', N'giáo trình', N'đang phục vụ', 950000, N'Giáo trình kinh điển về hệ quản trị cơ sở dữ liệu quan hệ', NULL, 'NXB03'),
('TL007', '9780132350884', N'Clean Code: A Handbook of Agile Software Craftsmanship', 2008, 1, 464, N'Tiếng Anh', N'sách in', N'đang phục vụ', 620000, N'Nguyên tắc viết mã nguồn sạch và tái cấu trúc phần mềm', NULL, 'NXB03'),
('TL008', '9780262033848', N'Introduction to Algorithms (3rd Edition)', 2009, 3, 1312, N'Tiếng Anh', N'giáo trình', N'đang phục vụ', 1100000, N'Tài liệu chuyên sâu về cấu trúc dữ liệu và thiết kế giải thuật', NULL, 'NXB03'),
('TL009', '9786047351121', N'Giải thuật và Lập trình', 2020, 4, 420, N'Tiếng Việt', N'sách in', N'đang phục vụ', 145000, N'Tài liệu hướng dẫn thuật toán và lập trình thi đấu', NULL, 'NXB01'),
('TL010', '9786047380190', N'Nhập môn Lập trình C/C++', 2022, 2, 380, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 120000, N'Giáo trình nhập môn lập trình dành cho sinh viên năm nhất', NULL, 'NXB01'),
('TL011', '9786046721055', N'Cơ sở dữ liệu quan hệ và SQL Server', 2023, 1, 410, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 135000, N'Thiết kế lược đồ CSDL, chuẩn hóa và lập trình T-SQL', NULL, 'NXB02'),
('TL012', NULL, N'Xây dựng hệ thống phát hiện buồn ngủ tài xế theo thời gian thực bằng mạng nơ-ron tích chập 2D', 2026, 1, 98, N'Tiếng Việt', N'luận văn', N'đang phục vụ', NULL, N'Luận văn tốt nghiệp ngành Khoa học Máy tính', NULL, NULL),
('TL013', '9786046798811', N'Giáo trình Mạng máy tính nâng cao (Bản điện tử)', 2024, 1, 350, N'Tiếng Việt', N'e-book', N'đang phục vụ', 0, N'Tài liệu điện tử về định tuyến, chuyển mạch và bảo mật mạng', 'https://libms.hcmut.edu.vn/ebooks/mang-may-tinh-nang-cao.pdf', 'NXB02'),

-- Nhánh Khoa học Cơ bản & Toán cao cấp (TL014 - TL020)
('TL014', '9786040215406', N'Toán học cao cấp - Tập 1: Đại số và Hình học giải tích', 2021, 12, 400, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 95000, N'Giáo trình đại cương dành cho sinh viên các trường đại học kỹ thuật', NULL, 'NXB06'),
('TL015', '9786040215413', N'Toán học cao cấp - Tập 2: Phép tính giải tích một biến số', 2021, 12, 416, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 98000, N'Giới hạn, đạo hàm, vi phân và tích phân hàm một biến', NULL, 'NXB06'),
('TL016', '9786047369126', N'Giáo trình Giải tích 1', 2020, 3, 360, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 115000, N'Giáo trình giải tích hàm một biến tại Đại học Bách Khoa', NULL, 'NXB01'),
('TL017', '9786047369133', N'Giáo trình Giải tích 2', 2020, 3, 340, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 110000, N'Giải tích hàm nhiều biến, tích phân bội và giải tích vectơ', NULL, 'NXB01'),
('TL018', '9780321982384', N'Linear Algebra and Its Applications (5th Edition)', 2016, 5, 576, N'Tiếng Anh', N'sách in', N'đang phục vụ', 780000, N'Giáo trình đại số tuyến tính và ứng dụng trong khoa học dữ liệu', NULL, 'NXB03'),
('TL019', NULL, N'Ứng dụng phương pháp phần tử hữu hạn giải bài toán truyền nhiệt phi tuyến', 2025, 1, 112, N'Tiếng Việt', N'luận văn', N'đang phục vụ', NULL, N'Luận văn thạc sĩ chuyên ngành Toán ứng dụng', NULL, NULL),
('TL020', '9786046755012', N'Sổ tay công thức Toán cao cấp (Bản điện tử)', 2023, 2, 180, N'Tiếng Việt', N'e-book', N'đang phục vụ', 0, N'Tổng hợp công thức đạo hàm, tích phân và chuỗi số', 'https://libms.hcmut.edu.vn/ebooks/so-tay-toan-cao-cap.pdf', 'NXB02'),

-- Nhánh Văn học Việt Nam & Tiểu thuyết (TL021 - TL028)
('TL021', '9786041142015', N'Mắt biếc', 2019, 45, 300, N'Tiếng Việt', N'sách in', N'đang phục vụ', 110000, N'Truyện dài nổi tiếng của nhà văn Nguyễn Nhật Ánh', NULL, 'NXB04'),
('TL022', '9786041158924', N'Cho tôi xin một vé đi tuổi thơ', 2020, 60, 208, N'Tiếng Việt', N'sách in', N'đang phục vụ', 85000, N'Tác phẩm đoạt giải thưởng Văn học ASEAN', NULL, 'NXB04'),
('TL023', '9786042241106', N'Dế Mèn phiêu lưu ký', 2021, 30, 168, N'Tiếng Việt', N'sách in', N'đang phục vụ', 75000, N'Tác phẩm văn học thiếu nhi kinh điển của nhà văn Tô Hoài', NULL, 'NXB05'),
('TL024', '9786041098763', N'Chí Phèo - Tuyển tập truyện ngắn Nam Cao', 2018, 15, 256, N'Tiếng Việt', N'sách in', N'đang phục vụ', 90000, N'Tuyển tập các truyện ngắn hiện thực phê phán tiêu biểu của Nam Cao', NULL, 'NXB04'),
('TL025', '9786041112346', N'Số đỏ', 2019, 20, 240, N'Tiếng Việt', N'sách in', N'đang phục vụ', 88000, N'Tiểu thuyết trào phúng nổi tiếng của Vũ Trọng Phụng', NULL, 'NXB04'),
('TL026', '9786041187658', N'Rừng Na Uy (Norwegian Wood)', 2021, 18, 520, N'Tiếng Việt', N'sách in', N'đang phục vụ', 165000, N'Tiểu thuyết nổi tiếng của nhà văn Nhật Bản Haruki Murakami', NULL, 'NXB04'),
('TL027', '9786041201149', N'Kafka bên bờ biển', 2022, 10, 610, N'Tiếng Việt', N'sách in', N'đang phục vụ', 185000, N'Tiểu thuyết hiện thực huyền ảo của Haruki Murakami', NULL, 'NXB04'),
('TL028', '9786042299015', N'Tuyển tập truyện ngắn Việt Nam 1930-1945 (Bản điện tử)', 2023, 1, 320, N'Tiếng Việt', N'e-book', N'đang phục vụ', 0, N'Bản điện tử phục vụ tra cứu văn học Việt Nam hiện đại', 'https://libms.hcmut.edu.vn/ebooks/truyen-ngan-1930-1945.pdf', 'NXB05'),

-- Nhánh Kinh tế, Quản trị & Marketing (TL029 - TL035)
('TL029', '9780134492513', N'Principles of Marketing (17th Edition)', 2018, 17, 736, N'Tiếng Anh', N'giáo trình', N'đang phục vụ', 890000, N'Giáo trình nguyên lý Marketing hiện đại của Philip Kotler và Gary Armstrong', NULL, 'NXB03'),
('TL030', '9786041167896', N'Nguyên lý tiếp thị (Bản dịch tiếng Việt)', 2021, 5, 680, N'Tiếng Việt', N'sách in', N'đang phục vụ', 290000, N'Bản dịch tiếng Việt từ giáo trình Principles of Marketing', NULL, 'NXB04'),
('TL031', '9786041134560', N'Quản trị của tương lai', 2019, 4, 390, N'Tiếng Việt', N'sách in', N'đang phục vụ', 175000, N'Tác phẩm kinh điển về tư duy quản trị hiện đại của Peter Drucker', NULL, 'NXB04'),
('TL032', '9786047374458', N'Giáo trình Quản trị học đại cương', 2022, 2, 310, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 115000, N'Các chức năng hoạch định, tổ chức, lãnh đạo và kiểm soát trong doanh nghiệp', NULL, 'NXB01'),
('TL033', '9786047388905', N'Kinh tế vi mô và ứng dụng trong doanh nghiệp', 2023, 1, 345, N'Tiếng Việt', N'giáo trình', N'đang phục vụ', 125000, N'Phân tích cung cầu, hành vi người tiêu dùng và cấu trúc thị trường', NULL, 'NXB01'),
('TL034', NULL, N'Chiến lược Marketing số cho doanh nghiệp thương mại điện tử vừa và nhỏ tại TP.HCM', 2026, 1, 105, N'Tiếng Việt', N'luận văn', N'đang phục vụ', NULL, N'Luận văn thạc sĩ ngành Quản trị kinh doanh', NULL, NULL),
('TL035', '9786041055110', N'Cẩm nang Quản trị kinh doanh cũ (Ngừng lưu hành)', 2005, 1, 210, N'Tiếng Việt', N'sách in', N'ngừng phục vụ', 65000, N'Ấn bản cũ đã ngừng phục vụ tại thư viện', NULL, 'NXB04');
GO

-- =====================================================================
-- 5. CÁC BẢNG LIÊN KẾT TÀI LIỆU (VIET, THUOC, TAI_LIEU_TU_KHOA)
-- * VIET: Phủ đủ 4 vai trò (tác giả chính, đồng tác giả, chủ biên, dịch giả)
--         và đảm bảo duy nhất cặp (ma_tai_lieu, thu_tu_tac_gia)
-- * THUOC: Mỗi tài liệu gắn từ 1-2 thể loại, phủ đủ TLO01 - TLO12
-- * TAI_LIEU_TU_KHOA: Từ khóa tìm kiếm tiếng Việt và tiếng Anh phục vụ FR06
-- =====================================================================
INSERT INTO VIET (ma_tac_gia, ma_tai_lieu, vai_tro, thu_tu_tac_gia) VALUES
-- Nhóm nền tảng (TL001 - TL005)
('TG004', 'TL001', N'tác giả chính', 1),
('TG001', 'TL002', N'chủ biên', 1),
('TG002', 'TL003', N'tác giả chính', 1),
('TG005', 'TL004', N'tác giả chính', 1),
('TG001', 'TL005', N'tác giả chính', 1),
-- Nhánh CNTT & Lập trình (TL006 - TL013)
('TG003', 'TL006', N'tác giả chính', 1),
('TG006', 'TL006', N'đồng tác giả', 2),
('TG007', 'TL007', N'tác giả chính', 1),
('TG008', 'TL008', N'tác giả chính', 1),
('TG009', 'TL009', N'tác giả chính', 1),
('TG010', 'TL010', N'chủ biên', 1),
('TG001', 'TL010', N'đồng tác giả', 2),
('TG001', 'TL011', N'tác giả chính', 1),
('TG010', 'TL011', N'đồng tác giả', 2),
('TG002', 'TL012', N'tác giả chính', 1),
('TG010', 'TL013', N'chủ biên', 1),
-- Nhánh Khoa học Cơ bản & Toán cao cấp (TL014 - TL020)
('TG011', 'TL014', N'chủ biên', 1),
('TG011', 'TL015', N'chủ biên', 1),
('TG012', 'TL016', N'tác giả chính', 1),
('TG014', 'TL016', N'đồng tác giả', 2),
('TG012', 'TL017', N'tác giả chính', 1),
('TG013', 'TL018', N'tác giả chính', 1),
('TG014', 'TL019', N'tác giả chính', 1),
('TG014', 'TL020', N'tác giả chính', 1),
-- Nhánh Văn học Việt Nam & Tiểu thuyết (TL021 - TL028)
('TG015', 'TL021', N'tác giả chính', 1),
('TG015', 'TL022', N'tác giả chính', 1),
('TG018', 'TL023', N'tác giả chính', 1),
('TG016', 'TL024', N'tác giả chính', 1),
('TG017', 'TL025', N'tác giả chính', 1),
('TG019', 'TL026', N'tác giả chính', 1),
('TG020', 'TL026', N'dịch giả', 2),
('TG019', 'TL027', N'tác giả chính', 1),
('TG020', 'TL027', N'dịch giả', 2),
('TG016', 'TL028', N'tác giả chính', 1),
('TG017', 'TL028', N'đồng tác giả', 2),
-- Nhánh Kinh tế, Quản trị & Marketing (TL029 - TL035)
('TG021', 'TL029', N'tác giả chính', 1),
('TG022', 'TL029', N'đồng tác giả', 2),
('TG021', 'TL030', N'tác giả chính', 1),
('TG022', 'TL030', N'đồng tác giả', 2),
('TG025', 'TL030', N'dịch giả', 3),
('TG023', 'TL031', N'tác giả chính', 1),
('TG025', 'TL031', N'dịch giả', 2),
('TG024', 'TL032', N'chủ biên', 1),
('TG024', 'TL033', N'tác giả chính', 1),
('TG025', 'TL034', N'tác giả chính', 1),
('TG023', 'TL035', N'tác giả chính', 1);

INSERT INTO THUOC (ma_tai_lieu, ma_the_loai) VALUES
-- Nhóm nền tảng
('TL001', 'TLO04'),
('TL002', 'TLO03'),
('TL003', 'TLO01'),
('TL004', 'TLO06'),
('TL005', 'TLO01'),
-- Nhánh CNTT & Lập trình
('TL006', 'TLO02'),
('TL007', 'TLO03'),
('TL008', 'TLO02'),
('TL008', 'TLO03'),
('TL009', 'TLO03'),
('TL010', 'TLO03'),
('TL011', 'TLO02'),
('TL012', 'TLO02'),
('TL013', 'TLO02'),
-- Nhánh Khoa học Cơ bản & Toán cao cấp
('TL014', 'TLO05'),
('TL015', 'TLO06'),
('TL016', 'TLO06'),
('TL017', 'TLO06'),
('TL018', 'TLO05'),
('TL019', 'TLO04'),
('TL019', 'TLO05'),
('TL020', 'TLO05'),
-- Nhánh Văn học Việt Nam & Tiểu thuyết
('TL021', 'TLO08'),
('TL021', 'TLO09'),
('TL022', 'TLO08'),
('TL023', 'TLO08'),
('TL024', 'TLO08'),
('TL025', 'TLO09'),
('TL026', 'TLO07'),
('TL026', 'TLO09'),
('TL027', 'TLO09'),
('TL028', 'TLO08'),
-- Nhánh Kinh tế, Quản trị & Marketing
('TL029', 'TLO12'),
('TL030', 'TLO12'),
('TL031', 'TLO11'),
('TL032', 'TLO11'),
('TL033', 'TLO10'),
('TL034', 'TLO12'),
('TL035', 'TLO11');

INSERT INTO TAI_LIEU_TU_KHOA (ma_tai_lieu, tu_khoa) VALUES
('TL001', N'Chemistry'),
('TL001', N'Biology'),
('TL002', N'Fundamental programming'),
('TL003', N'Protein thịt hến'),
('TL004', N'Calculus'),
('TL006', N'Database'),
('TL006', N'Cơ sở dữ liệu'),
('TL007', N'Clean Code'),
('TL007', N'Công nghệ phần mềm'),
('TL008', N'Algorithms'),
('TL008', N'Giải thuật'),
('TL009', N'Lập trình thi đấu'),
('TL010', N'Lập trình C++'),
('TL011', N'SQL Server'),
('TL011', N'Cơ sở dữ liệu quan hệ'),
('TL012', N'Deep Learning'),
('TL012', N'Thị giác máy tính'),
('TL013', N'Mạng máy tính'),
('TL014', N'Đại số tuyến tính'),
('TL015', N'Giải tích một biến'),
('TL016', N'Giải tích 1'),
('TL017', N'Giải tích 2'),
('TL018', N'Linear Algebra'),
('TL019', N'Phần tử hữu hạn'),
('TL020', N'Toán cao cấp'),
('TL021', N'Văn học Việt Nam'),
('TL021', N'Truyện dài'),
('TL022', N'Tuổi thơ'),
('TL023', N'Văn học thiếu nhi'),
('TL024', N'Truyện ngắn hiện thực'),
('TL025', N'Tiểu thuyết trào phúng'),
('TL026', N'Văn học Nhật Bản'),
('TL027', N'Tiểu thuyết'),
('TL028', N'Văn học 1930-1945'),
('TL029', N'Marketing'),
('TL030', N'Tiếp thị'),
('TL031', N'Quản trị hiện đại'),
('TL032', N'Quản trị học'),
('TL033', N'Kinh tế vi mô'),
('TL034', N'Digital Marketing'),
('TL034', N'Thương mại điện tử');
GO


-- =====================================================================
-- 6. KHU VỰC (KV01 - KV06)
-- * Phủ đủ 4 loại khu vực: 'mượn về', 'đọc tại chỗ', 'tham khảo', 'luận văn'
-- * KV01 - KV04: Khu vực nền tảng cho các chuyên ngành khoa học - kỹ thuật
-- * KV05 - KV06: Mở rộng không gian lưu trữ cho mảng Văn học, Kinh tế & Ngoại văn
-- =====================================================================
INSERT INTO KHU_VUC (ma_khu_vuc, ten_khu_vuc, tang, suc_chua, loai_khu_vuc) VALUES
('KV01', N'Kho mượn về Khoa học & Kỹ thuật', 1, 5000, N'mượn về'),
('KV02', N'Phòng đọc tự học tầng 2', 2, 200, N'đọc tại chỗ'),
('KV03', N'Phòng tài liệu chuyên ngành', 3, 100, N'tham khảo'),
('KV04', N'Kho Lưu chiểu & Luận văn', 4, 500, N'luận văn'),
('KV05', N'Kho mượn về Văn học & Kinh tế', 2, 4000, N'mượn về'),
('KV06', N'Phòng tham khảo Giáo trình Ngoại văn', 3, 300, N'tham khảo');
GO

-- =====================================================================
-- 7. NHÀ CUNG CẤP & PHIẾU NHẬP (NCC01 - NCC05, PN001 - PN008)
-- * NHA_CUNG_CAP: Phủ 2 trạng thái ('đang hợp tác', 'ngừng hợp tác')
-- * PHIEU_NHAP  : Phủ 3 hình thức nhập:
--                 - 'mua' (bắt buộc có ma_ncc: PN001, PN004, PN005, PN006, PN007)
--                 - 'nộp lưu chiểu' (ma_ncc = NULL: PN002, PN008)
--                 - 'biếu tặng' (ma_ncc = NULL: PN003)
-- * Lưu ý: Không nhập e-book (TL004, TL013, TL020, TL028) vào CHI_TIET_PHIEU_NHAP (BR26).
-- =====================================================================
INSERT INTO NHA_CUNG_CAP (ma_ncc, ten_ncc, ma_so_thue, nguoi_lien_he, email, so_nha, duong, phuong_xa, tinh_thanh, trang_thai_hop_tac) VALUES
('NCC01', N'Nhà sách Fahasa', '0304201111', N'Nguyễn Văn An', 'contact@fahasa.com', '387', N'Hai Bà Trưng', N'Phường 8, Quận 3', N'Thành phố Hồ Chí Minh', N'đang hợp tác'),
('NCC02', N'Công ty Sách Phương Nam', '0304202222', N'Lê Thị Bình', 'info@pnc.com.vn', '12', N'Lê Duẩn', N'Bến Nghé, Quận 1', N'Thành phố Hồ Chí Minh', N'ngừng hợp tác'),
('NCC03', N'Công ty Phát hành Sách Ngoại văn Xunhasaba', '0100108888', N'Trần Quốc Cường', 'sales@xunhasaba.com.vn', '32', N'Hai Bà Trưng', N'Tràng Tiền, Hoàn Kiếm', N'Hà Nội', N'đang hợp tác'),
('NCC04', N'Trung tâm Sách Giáo dục & Đại học Miền Nam', '0305129999', N'Phạm Minh Dũng', 'kinhdoanh@sachgiaoduc.vn', '240', N'Trần Bình Trọng', N'Phường 4, Quận 5', N'Thành phố Hồ Chí Minh', N'đang hợp tác'),
('NCC05', N'Công ty Văn hóa Trí Việt (First News)', '0301447777', N'Võ Thanh Hằng', 'support@firstnews.com.vn', '11H', N'Nguyễn Thị Minh Khai', N'Bến Nghé, Quận 1', N'Thành phố Hồ Chí Minh', N'ngừng hợp tác');

INSERT INTO NCC_SDT (ma_ncc, so_dien_thoai) VALUES
('NCC01', '1900636467'),
('NCC02', '1900123456'),
('NCC03', '02438252860'),
('NCC04', '02838353120'),
('NCC05', '02838227979');

INSERT INTO PHIEU_NHAP (ma_phieu_nhap, ngay_nhap, hinh_thuc_nhap, ghi_chu, ma_ncc, ma_nv_lap) VALUES
('PN001', '2026-10-01', N'mua', N'Nhập đợt 1 - Tài liệu nền tảng', 'NCC01', 'ND001'),
('PN002', '2026-10-15', N'nộp lưu chiểu', N'Sinh viên nộp luận văn đợt 1', NULL, 'ND001'),
('PN003', '2026-10-20', N'biếu tặng', N'Đối tác trao tặng sách chuyên ngành CNTT', NULL, 'ND001'),
('PN004', '2026-10-25', N'mua', N'Nhập bổ sung giáo trình & sách CNTT', 'NCC03', 'ND001'),
('PN005', '2026-10-28', N'mua', N'Nhập số lượng lớn giáo trình Toán cao cấp & Giải tích', 'NCC04', 'ND001'),
('PN006', '2026-11-02', N'mua', N'Nhập bổ sung sách Văn học & Tiểu thuyết', 'NCC01', 'ND001'),
('PN007', '2026-11-05', N'mua', N'Nhập bổ sung tài liệu Kinh tế, Quản trị & Marketing', 'NCC03', 'ND001'),
('PN008', '2026-11-08', N'nộp lưu chiểu', N'Nộp lưu chiểu luận văn tốt nghiệp & thạc sĩ năm 2025-2026', NULL, 'ND001');

INSERT INTO CHI_TIET_PHIEU_NHAP (ma_phieu_nhap, stt, so_luong, don_gia, ma_tai_lieu) VALUES
-- PN001: Nhập nền tảng
('PN001', 1, 5, 800000, 'TL001'),
('PN001', 2, 2, 155000, 'TL002'),
-- PN002: Nộp lưu chiểu luận văn TL003
('PN002', 1, 1, 0, 'TL003'),
-- PN003: Biếu tặng sách Clean Code (TL007)
('PN003', 1, 4, 0, 'TL007'),
-- PN004: Nhập lô sách CNTT & Lập trình
('PN004', 1, 5, 950000, 'TL006'),
('PN004', 2, 4, 1100000, 'TL008'),
('PN004', 3, 5, 145000, 'TL009'),
('PN004', 4, 6, 120000, 'TL010'),
('PN004', 5, 5, 135000, 'TL011'),
-- PN005: Nhập lô giáo trình Toán & Khoa học cơ bản
('PN005', 1, 5, 95000, 'TL014'),
('PN005', 2, 5, 98000, 'TL015'),
('PN005', 3, 5, 115000, 'TL016'),
('PN005', 4, 5, 110000, 'TL017'),
('PN005', 5, 3, 780000, 'TL018'),
-- PN006: Nhập lô sách Văn học Việt Nam & Tiểu thuyết
('PN006', 1, 5, 110000, 'TL021'),
('PN006', 2, 4, 85000, 'TL022'),
('PN006', 3, 4, 75000, 'TL023'),
('PN006', 4, 3, 90000, 'TL024'),
('PN006', 5, 3, 88000, 'TL025'),
('PN006', 6, 4, 165000, 'TL026'),
('PN006', 7, 4, 185000, 'TL027'),
-- PN007: Nhập lô sách Kinh tế, Quản trị & Marketing
('PN007', 1, 4, 890000, 'TL029'),
('PN007', 2, 5, 290000, 'TL030'),
('PN007', 3, 4, 175000, 'TL031'),
('PN007', 4, 5, 115000, 'TL032'),
('PN007', 5, 5, 125000, 'TL033'),
('PN007', 6, 1, 65000, 'TL035'),
-- PN008: Nộp lưu chiểu các luận văn mới (TL012, TL019, TL034)
('PN008', 1, 2, 0, 'TL012'),
('PN008', 2, 2, 0, 'TL019'),
('PN008', 3, 2, 0, 'TL034');
GO

-- =====================================================================
-- 8. BẢN SAO (BAN_SAO)
-- * Phủ đủ 6 trạng thái: 'sẵn sàng', 'đang mượn', 'đang giữ chỗ',
--                       'hư hỏng', 'mất', 'thanh lý'
-- * Tuân thủ chặt chẽ các quy tắc nghiệp vụ:
--   - BR23: Tổng số bản sao tạo ra khớp đúng so_luong trên CHI_TIET_PHIEU_NHAP
--   - BR26: Tuyệt đối KHÔNG tạo bản sao vật lý cho e-book (TL004, TL013, TL020, TL028)
--   - BR32: Bản sao luận văn (TL003, TL012, TL019, TL034) chỉ xếp ở khu 'luận văn' (KV04)
-- =====================================================================

-- 8a. Nhóm nền tảng (TL001 - TL003, TL005)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL001 (5 bản từ PN001-1): Phủ đủ 5 trạng thái lưu thông
('TL001', 1, N'sẵn sàng',     '2026-10-01', 800000, N'Kệ A1',   'KV01', 'PN001', 1),
('TL001', 2, N'đang mượn',    '2026-10-01', 800000, N'Kệ A1',   'KV01', 'PN001', 1),
('TL001', 3, N'đang giữ chỗ', '2026-10-01', 800000, N'Kệ A1',   'KV01', 'PN001', 1),
('TL001', 4, N'hư hỏng',      '2026-10-01', 800000, N'Kệ A1',   'KV01', 'PN001', 1),
('TL001', 5, N'mất',          '2026-10-01', 800000, N'Kệ A1',   'KV01', 'PN001', 1),
-- TL002 (2 bản từ PN001-2): 1 bản thanh lý, 1 bản sẵn sàng
('TL002', 1, N'thanh lý',     '2026-10-01', 155000, N'Kệ B2',   'KV03', 'PN001', 2),
('TL002', 2, N'sẵn sàng',     '2026-10-01', 155000, N'Kệ B1',   'KV01', 'PN001', 2),
-- TL003 (1 bản luận văn từ PN002-1): Bắt buộc xếp ở KV04 (loai_khu_vuc = N'luận văn')
('TL003', 1, N'sẵn sàng',     '2026-10-15',      0, N'Kệ LV01', 'KV04', 'PN002', 1);

-- 8b. Nhánh Công nghệ thông tin & Lập trình (TL006 - TL012)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL006 (5 bản từ PN004-1)
('TL006', 1, N'sẵn sàng',  '2026-10-25',  950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 2, N'sẵn sàng',  '2026-10-25',  950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 3, N'sẵn sàng',  '2026-10-25',  950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 4, N'đang mượn', '2026-10-25',  950000, N'Kệ CN01', 'KV01', 'PN004', 1),
('TL006', 5, N'sẵn sàng',  '2026-10-25',  950000, N'Kệ NV01', 'KV06', 'PN004', 1),
-- TL007 (4 bản biếu tặng từ PN003-1)
('TL007', 1, N'sẵn sàng',  '2026-10-20',       0, N'Kệ CN02', 'KV01', 'PN003', 1),
('TL007', 2, N'sẵn sàng',  '2026-10-20',       0, N'Kệ CN02', 'KV01', 'PN003', 1),
('TL007', 3, N'sẵn sàng',  '2026-10-20',       0, N'Kệ CN02', 'KV01', 'PN003', 1),
('TL007', 4, N'sẵn sàng',  '2026-10-20',       0, N'Kệ NV01', 'KV06', 'PN003', 1),
-- TL008 (4 bản từ PN004-2)
('TL008', 1, N'sẵn sàng',  '2026-10-25', 1100000, N'Kệ CN03', 'KV01', 'PN004', 2),
('TL008', 2, N'sẵn sàng',  '2026-10-25', 1100000, N'Kệ CN03', 'KV01', 'PN004', 2),
('TL008', 3, N'sẵn sàng',  '2026-10-25', 1100000, N'Kệ CN03', 'KV01', 'PN004', 2),
('TL008', 4, N'sẵn sàng',  '2026-10-25', 1100000, N'Kệ NV02', 'KV06', 'PN004', 2),
-- TL009 (5 bản từ PN004-3)
('TL009', 1, N'sẵn sàng',  '2026-10-25',  145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 2, N'sẵn sàng',  '2026-10-25',  145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 3, N'sẵn sàng',  '2026-10-25',  145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 4, N'sẵn sàng',  '2026-10-25',  145000, N'Kệ CN04', 'KV01', 'PN004', 3),
('TL009', 5, N'hư hỏng',   '2026-10-25',  145000, N'Kệ CN04', 'KV01', 'PN004', 3),
-- TL010 (6 bản từ PN004-4)
('TL010', 1, N'sẵn sàng',  '2026-10-25',  120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 2, N'sẵn sàng',  '2026-10-25',  120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 3, N'sẵn sàng',  '2026-10-25',  120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 4, N'sẵn sàng',  '2026-10-25',  120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 5, N'sẵn sàng',  '2026-10-25',  120000, N'Kệ CN05', 'KV01', 'PN004', 4),
('TL010', 6, N'sẵn sàng',  '2026-10-25',  120000, N'Kệ ĐT01', 'KV02', 'PN004', 4),
-- TL011 (5 bản từ PN004-5)
('TL011', 1, N'sẵn sàng',  '2026-10-25',  135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 2, N'sẵn sàng',  '2026-10-25',  135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 3, N'sẵn sàng',  '2026-10-25',  135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 4, N'sẵn sàng',  '2026-10-25',  135000, N'Kệ CN06', 'KV01', 'PN004', 5),
('TL011', 5, N'sẵn sàng',  '2026-10-25',  135000, N'Kệ TK01', 'KV03', 'PN004', 5),
-- TL012 (2 bản luận văn từ PN008-1 -> KV04)
('TL012', 1, N'sẵn sàng',  '2026-11-08',       0, N'Kệ LV02', 'KV04', 'PN008', 1),
('TL012', 2, N'sẵn sàng',  '2026-11-08',       0, N'Kệ LV02', 'KV04', 'PN008', 1);

-- 8c. Nhánh Khoa học Cơ bản & Toán cao cấp (TL014 - TL019)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL014 (5 bản từ PN005-1)
('TL014', 1, N'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 2, N'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 3, N'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 4, N'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
('TL014', 5, N'sẵn sàng', '2026-10-28', 95000, N'Kệ TH01', 'KV01', 'PN005', 1),
-- TL015 (5 bản từ PN005-2)
('TL015', 1, N'sẵn sàng',  '2026-10-28',   98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 2, N'sẵn sàng',  '2026-10-28',   98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 3, N'sẵn sàng',  '2026-10-28',   98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 4, N'sẵn sàng',  '2026-10-28',   98000, N'Kệ TH02', 'KV01', 'PN005', 2),
('TL015', 5, N'sẵn sàng',  '2026-10-28',   98000, N'Kệ TH02', 'KV01', 'PN005', 2),
-- TL016 (5 bản từ PN005-3)
('TL016', 1, N'sẵn sàng',  '2026-10-28',  115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 2, N'sẵn sàng',  '2026-10-28',  115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 3, N'sẵn sàng',  '2026-10-28',  115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 4, N'sẵn sàng',  '2026-10-28',  115000, N'Kệ TH03', 'KV01', 'PN005', 3),
('TL016', 5, N'sẵn sàng',  '2026-10-28',  115000, N'Kệ TH03', 'KV01', 'PN005', 3),
-- TL017 (5 bản từ PN005-4)
('TL017', 1, N'sẵn sàng',  '2026-10-28',  110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 2, N'sẵn sàng',  '2026-10-28',  110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 3, N'sẵn sàng',  '2026-10-28',  110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 4, N'sẵn sàng',  '2026-10-28',  110000, N'Kệ TH04', 'KV01', 'PN005', 4),
('TL017', 5, N'sẵn sàng',  '2026-10-28',  110000, N'Kệ TH04', 'KV01', 'PN005', 4),
-- TL018 (3 bản từ PN005-5)
('TL018', 1, N'sẵn sàng',  '2026-10-28',  780000, N'Kệ TH05', 'KV01', 'PN005', 5),
('TL018', 2, N'sẵn sàng',  '2026-10-28',  780000, N'Kệ TH05', 'KV01', 'PN005', 5),
('TL018', 3, N'sẵn sàng',  '2026-10-28',  780000, N'Kệ NV03', 'KV06', 'PN005', 5),
-- TL019 (2 bản luận văn từ PN008-2 -> KV04)
('TL019', 1, N'sẵn sàng',  '2026-11-08',       0, N'Kệ LV03', 'KV04', 'PN008', 2),
('TL019', 2, N'sẵn sàng',  '2026-11-08',       0, N'Kệ LV03', 'KV04', 'PN008', 2);

-- 8d. Nhánh Văn học Việt Nam & Tiểu thuyết (TL021 - TL027 -> KV05)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL021 (5 bản từ PN006-1)
('TL021', 1, N'sẵn sàng',  '2026-11-02',  110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 2, N'sẵn sàng',  '2026-11-02',  110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 3, N'sẵn sàng',  '2026-11-02',  110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 4, N'sẵn sàng',  '2026-11-02',  110000, N'Kệ VH01', 'KV05', 'PN006', 1),
('TL021', 5, N'đang mượn', '2026-11-02',  110000, N'Kệ VH01', 'KV05', 'PN006', 1),
-- TL022 (4 bản từ PN006-2)
('TL022', 1, N'sẵn sàng',  '2026-11-02',   85000, N'Kệ VH02', 'KV05', 'PN006', 2),
('TL022', 2, N'sẵn sàng',  '2026-11-02',   85000, N'Kệ VH02', 'KV05', 'PN006', 2),
('TL022', 3, N'sẵn sàng',  '2026-11-02',   85000, N'Kệ VH02', 'KV05', 'PN006', 2),
('TL022', 4, N'sẵn sàng',  '2026-11-02',   85000, N'Kệ VH02', 'KV05', 'PN006', 2),
-- TL023 (4 bản từ PN006-3)
('TL023', 1, N'sẵn sàng',  '2026-11-02',   75000, N'Kệ VH03', 'KV05', 'PN006', 3),
('TL023', 2, N'sẵn sàng',  '2026-11-02',   75000, N'Kệ VH03', 'KV05', 'PN006', 3),
('TL023', 3, N'sẵn sàng',  '2026-11-02',   75000, N'Kệ VH03', 'KV05', 'PN006', 3),
('TL023', 4, N'sẵn sàng',  '2026-11-02',   75000, N'Kệ VH03', 'KV05', 'PN006', 3),
-- TL024 (3 bản từ PN006-4)
('TL024', 1, N'sẵn sàng',  '2026-11-02',   90000, N'Kệ VH04', 'KV05', 'PN006', 4),
('TL024', 2, N'sẵn sàng',  '2026-11-02',   90000, N'Kệ VH04', 'KV05', 'PN006', 4),
('TL024', 3, N'sẵn sàng',  '2026-11-02',   90000, N'Kệ VH04', 'KV05', 'PN006', 4),
-- TL025 (3 bản từ PN006-5)
('TL025', 1, N'sẵn sàng',  '2026-11-02',   88000, N'Kệ VH05', 'KV05', 'PN006', 5),
('TL025', 2, N'sẵn sàng',  '2026-11-02',   88000, N'Kệ VH05', 'KV05', 'PN006', 5),
('TL025', 3, N'sẵn sàng',  '2026-11-02',   88000, N'Kệ VH05', 'KV05', 'PN006', 5),
-- TL026 (4 bản từ PN006-6)
('TL026', 1, N'sẵn sàng',  '2026-11-02',  165000, N'Kệ VH06', 'KV05', 'PN006', 6),
('TL026', 2, N'sẵn sàng',  '2026-11-02',  165000, N'Kệ VH06', 'KV05', 'PN006', 6),
('TL026', 3, N'sẵn sàng',  '2026-11-02',  165000, N'Kệ VH06', 'KV05', 'PN006', 6),
('TL026', 4, N'sẵn sàng',  '2026-11-02',  165000, N'Kệ VH06', 'KV05', 'PN006', 6),
-- TL027 (4 bản từ PN006-7)
('TL027', 1, N'sẵn sàng',  '2026-11-02',  185000, N'Kệ VH07', 'KV05', 'PN006', 7),
('TL027', 2, N'sẵn sàng',  '2026-11-02',  185000, N'Kệ VH07', 'KV05', 'PN006', 7),
('TL027', 3, N'sẵn sàng',  '2026-11-02',  185000, N'Kệ VH07', 'KV05', 'PN006', 7),
('TL027', 4, N'sẵn sàng',  '2026-11-02',  185000, N'Kệ VH07', 'KV05', 'PN006', 7);

-- 8e. Nhánh Kinh tế, Quản trị & Marketing (TL029 - TL035)
INSERT INTO BAN_SAO (ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang, ngay_nhap, gia_mua, vi_tri_ke, ma_khu_vuc, ma_phieu_nhap_nguon, stt_nhap_nguon) VALUES
-- TL029 (4 bản từ PN007-1)
('TL029', 1, N'sẵn sàng',  '2026-11-05',  890000, N'Kệ KT01', 'KV05', 'PN007', 1),
('TL029', 2, N'sẵn sàng',  '2026-11-05',  890000, N'Kệ KT01', 'KV05', 'PN007', 1),
('TL029', 3, N'sẵn sàng',  '2026-11-05',  890000, N'Kệ KT01', 'KV05', 'PN007', 1),
('TL029', 4, N'sẵn sàng',  '2026-11-05',  890000, N'Kệ NV04', 'KV06', 'PN007', 1),
-- TL030 (5 bản từ PN007-2)
('TL030', 1, N'sẵn sàng',  '2026-11-05',  290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 2, N'sẵn sàng',  '2026-11-05',  290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 3, N'sẵn sàng',  '2026-11-05',  290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 4, N'sẵn sàng',  '2026-11-05',  290000, N'Kệ KT02', 'KV05', 'PN007', 2),
('TL030', 5, N'sẵn sàng',  '2026-11-05',  290000, N'Kệ KT02', 'KV05', 'PN007', 2),
-- TL031 (4 bản từ PN007-3)
('TL031', 1, N'sẵn sàng',  '2026-11-05',  175000, N'Kệ KT03', 'KV05', 'PN007', 3),
('TL031', 2, N'sẵn sàng',  '2026-11-05',  175000, N'Kệ KT03', 'KV05', 'PN007', 3),
('TL031', 3, N'sẵn sàng',  '2026-11-05',  175000, N'Kệ KT03', 'KV05', 'PN007', 3),
('TL031', 4, N'sẵn sàng',  '2026-11-05',  175000, N'Kệ KT03', 'KV05', 'PN007', 3),
-- TL032 (5 bản từ PN007-4)
('TL032', 1, N'sẵn sàng',  '2026-11-05',  115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 2, N'sẵn sàng',  '2026-11-05',  115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 3, N'sẵn sàng',  '2026-11-05',  115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 4, N'sẵn sàng',  '2026-11-05',  115000, N'Kệ KT04', 'KV05', 'PN007', 4),
('TL032', 5, N'sẵn sàng',  '2026-11-05',  115000, N'Kệ KT04', 'KV05', 'PN007', 4),
-- TL033 (5 bản từ PN007-5)
('TL033', 1, N'sẵn sàng',  '2026-11-05',  125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 2, N'sẵn sàng',  '2026-11-05',  125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 3, N'sẵn sàng',  '2026-11-05',  125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 4, N'sẵn sàng',  '2026-11-05',  125000, N'Kệ KT05', 'KV05', 'PN007', 5),
('TL033', 5, N'sẵn sàng',  '2026-11-05',  125000, N'Kệ KT05', 'KV05', 'PN007', 5),
-- TL034 (2 bản luận văn từ PN008-3 -> KV04)
('TL034', 1, N'sẵn sàng',  '2026-11-08',       0, N'Kệ LV04', 'KV04', 'PN008', 3),
('TL034', 2, N'sẵn sàng',  '2026-11-08',       0, N'Kệ LV04', 'KV04', 'PN008', 3),
-- TL035 (1 bản sách ngừng phục vụ từ PN007-6 -> trạng thái 'thanh lý')
('TL035', 1, N'thanh lý',  '2026-11-05',   65000, N'Kệ TK02', 'KV03', 'PN007', 6);
GO

