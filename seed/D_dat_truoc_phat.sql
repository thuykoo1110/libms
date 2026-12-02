USE libms;
GO

-- Seed D phụ thuộc seed B (BAN_SAO) và seed C (PHIEU_MUON, CHI_TIET_PHIEU_MUON), chạy sau hai file đó.
-- Chạy trong 1 transaction: có lỗi thì rollback toàn bộ.
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRAN;

    DECLARE @luc DATETIME = GETDATE();

    -- Điều kiện cần từ seed B: bản TL001 số 3 phải đang 'đang giữ chỗ'
    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 3 AND tinh_trang = 'đang giữ chỗ')
        THROW 51001, N'Seed D cần bản TL001 số 3 đang giữ chỗ từ B.', 1;

    -- Điều kiện cần từ seed B: bản TL024 số 3 phải đang 'đang giữ chỗ' (DT008)
    IF NOT EXISTS (SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu = 'TL024' AND so_thu_tu_ban_sao = 3 AND tinh_trang = 'đang giữ chỗ')
        THROW 51002, N'Seed D cần bản TL024 số 3 đang giữ chỗ từ B.', 1;

    -- DAT_TRUOC
    INSERT INTO DAT_TRUOC (ma_dat_truoc, ngay_dat, trang_thai, han_nhan, ma_doc_gia, ma_tai_lieu, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho) VALUES
    ('DT001', DATEADD(day, -4, @luc), 'sẵn sàng nhận', DATEADD(day, 1, @luc), 'ND018', 'TL001', 'TL001', 3),
    ('DT002', DATEADD(day, -3, @luc), 'đang chờ', NULL, 'ND019', 'TL001', NULL, NULL),
    ('DT003', DATEADD(day, -2, @luc), 'đang chờ', NULL, 'ND020', 'TL001', NULL, NULL),
    ('DT004', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND021', 'TL001', NULL, NULL),
    ('DT005', '20260301', 'đã nhận', '20260315', 'ND014', 'TL002', 'TL002', 2),
    ('DT006', '20260301', 'đã hủy', NULL, 'ND017', 'TL001', NULL, NULL),
    ('DT007', '20260301', 'hết hạn', '20260305', 'ND013', 'TL001', 'TL001', 3),
    -- Đặt trước bổ sung: hàng đợi TL024, TL025, TL018 và lịch sử (đã nhận, hết hạn, đã hủy)
    ('DT008', DATEADD(day, -3, @luc), 'sẵn sàng nhận', DATEADD(day, 2, @luc), 'ND051', 'TL024', 'TL024', 3),
    ('DT009', DATEADD(day, -2, @luc), 'đang chờ', NULL, 'ND055', 'TL024', NULL, NULL),
    ('DT010', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND056', 'TL024', NULL, NULL),
    ('DT011', DATEADD(day, -2, @luc), 'đang chờ', NULL, 'ND057', 'TL025', NULL, NULL),
    ('DT012', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND058', 'TL025', NULL, NULL),
    ('DT013', DATEADD(day, -1, @luc), 'đang chờ', NULL, 'ND023', 'TL018', NULL, NULL),
    ('DT014', '20261108', 'đã nhận', '20261116', 'ND044', 'TL018', 'TL018', 1),
    ('DT015', '20261109', 'hết hạn', '20261116', 'ND034', 'TL018', 'TL018', 2),
    ('DT016', '20261109', 'đã hủy', NULL, 'ND023', 'TL018', NULL, NULL);

    -- PHIEU_PHAT
    INSERT INTO PHIEU_PHAT (ma_phieu_phat, ma_phieu_muon, stt_chi_tiet, loai_phat, so_tien, ngay_lap, trang_thai, ngay_thu, ma_nv_thu, phuong_thuc_thu, ly_do_huy) VALUES
    ('PP001', 'PM004', 1, 'quá hạn', 14000, '20260405', 'đã thu', '20260407', 'ND003', 'tiền mặt', NULL),
    ('PP002', 'PM005', 1, 'hư hỏng', 60000, '20260403', 'đã hủy', NULL, NULL, NULL, 'Điều chỉnh biên bản hư hỏng'),
    ('PP003', 'PM006', 1, 'mất', 1200000, '20260314', 'chưa thu', NULL, NULL, NULL, NULL),
    -- Phiếu phạt bổ sung (quá hạn đã thu, quá hạn chưa thu, hư hỏng chưa thu)
    ('PP004', 'PM017', 1, 'quá hạn', 4000, '20261125', 'đã thu', '20261125', 'ND005', 'chuyển khoản', NULL),
    ('PP005', 'PM019', 1, 'quá hạn', 4000, '20261126', 'đã thu', '20261127', 'ND003', 'tiền mặt', NULL),
    ('PP006', 'PM020', 1, 'quá hạn', 12000, '20261130', 'chưa thu', NULL, NULL, NULL, NULL),
    ('PP007', 'PM021', 1, 'hư hỏng', 30000, '20261120', 'chưa thu', NULL, NULL, NULL, NULL);

    -- DANH_GIA
    INSERT INTO DANH_GIA (ma_doc_gia, ma_tai_lieu, so_sao, binh_luan, ngay_danh_gia, trang_thai_hien_thi) VALUES
    ('ND014', 'TL002', 5, 'Ví dụ dễ hiểu.', '20260406', 'hiện'),
    ('ND015', 'TL001', 3, 'Sách cũ, vài trang bị nhòe chữ.', '20260404', 'ẩn'),
    -- Đánh giá bổ sung (mỗi độc giả chỉ đánh giá tài liệu đã mượn, BR18)
    ('ND019', 'TL006', 5, 'Giáo trình rất đầy đủ, ví dụ SQL dễ làm theo.', '20261106', 'hiện'),
    ('ND019', 'TL008', 4, 'Nội dung sâu, hơi khó cho người mới.', '20261109', 'hiện'),
    ('ND020', 'TL010', 4, 'Phù hợp sinh viên năm nhất.', '20261111', 'hiện'),
    ('ND021', 'TL014', 5, 'Trình bày rõ ràng, bài tập đa dạng.', '20261113', 'hiện'),
    ('ND021', 'TL015', 3, 'Tạm ổn, thiếu lời giải chi tiết.', '20261113', 'hiện'),
    ('ND021', 'TL016', 4, 'Giáo trình chuẩn của trường.', '20261115', 'hiện'),
    ('ND023', 'TL021', 5, 'Truyện hay, đọc một mạch hết.', '20261117', 'hiện'),
    ('ND024', 'TL022', 4, 'Nhẹ nhàng, nhiều hoài niệm.', '20261118', 'hiện'),
    ('ND024', 'TL023', 5, 'Sách thiếu nhi kinh điển.', '20261118', 'hiện'),
    ('ND042', 'TL006', 4, 'Dùng làm tài liệu giảng dạy rất tốt.', '20261201', 'hiện'),
    ('ND042', 'TL008', 5, 'Tài liệu tham khảo bắt buộc cho môn giải thuật.', '20261201', 'hiện'),
    ('ND025', 'TL029', 3, 'Nội dung hay nhưng bản tiếng Anh khó đọc.', '20261110', 'hiện'),
    ('ND026', 'TL030', 4, 'Bản dịch dễ hiểu.', '20261121', 'hiện'),
    ('ND027', 'TL031', 5, 'Tư duy quản trị rất đáng đọc.', '20261122', 'hiện'),
    ('ND027', 'TL032', 3, 'Nhiều lý thuyết, ít ví dụ.', '20261122', 'hiện'),
    ('ND028', 'TL033', 4, 'Ví dụ thực tế giúp hiểu cung cầu.', '20261126', 'hiện'),
    ('ND029', 'TL026', 2, 'Cốt truyện chậm, khó theo dõi.', '20261127', 'hiện'),
    ('ND031', 'TL027', 5, 'Hấp dẫn, nhiều tầng ý nghĩa.', '20261201', 'hiện'),
    ('ND032', 'TL009', 2, 'Sách bị rách nhiều trang.', '20261121', 'ẩn'),
    ('ND034', 'TL017', 4, 'Giải tích nhiều biến trình bày rõ.', '20261128', 'hiện'),
    ('ND044', 'TL018', 5, 'Rất phù hợp cho khoa học dữ liệu.', '20261129', 'hiện'),
    ('ND035', 'TL014', 4, 'Cô đọng, dễ ôn thi.', '20261130', 'hiện'),
    ('ND043', 'TL011', 5, 'Chuẩn hóa và T-SQL được giải thích tốt.', '20261126', 'hiện'),
    ('ND043', 'TL010', 4, 'Hợp làm giáo trình nhập môn.', '20261126', 'hiện');

    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO
