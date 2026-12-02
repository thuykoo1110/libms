USE libms;
GO

-- PHIEU_MUON
--    Khoảng mã: PM001 - PM036
--    Tham chiếu ma_doc_gia từ DOC_GIA (ND011 - ND054) và ma_nv_xu_ly từ NHAN_VIEN (ND003 - ND007)
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly) VALUES
('PM001', '2026-11-20', 'Mượn giáo trình - Đang mượn còn hạn', 'ND011', 'ND003'),
('PM002', '2026-10-01', 'Mượn sách in - Đang quá hạn', 'ND012', 'ND003'),
('PM003', '2026-04-10', 'Mượn sách in - Đã trả đúng hạn', 'ND013', 'ND004'),
('PM004', '2026-03-15', 'Mượn giáo trình - Trả trễ hạn', 'ND014', 'ND004'),
('PM005', '2026-03-20', 'Mượn sách in - Trả bị hư hỏng', 'ND015', 'ND005'),
('PM006', '2026-03-01', 'Mượn sách in - Báo mất sách', 'ND016', 'ND005'),
('PM007', '2026-04-05', 'Mượn sách in - Đã gia hạn tối đa 2 lần và đã trả', 'ND017', 'ND003'),
-- Lịch sử mượn trả (PM008 - PM026)
('PM008', '2026-10-26', 'Mượn giáo trình CSDL và giải thuật - Trả đúng hạn', 'ND019', 'ND003'),
('PM009', '2026-10-28', 'Mượn giáo trình lập trình - Trả đúng hạn', 'ND020', 'ND005'),
('PM010', '2026-11-02', 'Mượn 3 giáo trình Toán - Trả đúng hạn', 'ND021', 'ND006'),
('PM011', '2026-11-03', 'Mượn tiểu thuyết - Trả đúng hạn', 'ND023', 'ND007'),
('PM012', '2026-11-04', 'Mượn 2 tác phẩm văn học - Trả đúng hạn', 'ND024', 'ND003'),
('PM013', '2026-11-05', 'Giảng viên mượn tài liệu giảng dạy - Gia hạn 1 lần rồi trả', 'ND042', 'ND005'),
('PM014', '2026-11-06', 'Mượn giáo trình Marketing - Trả sớm', 'ND025', 'ND006'),
('PM015', '2026-11-07', 'Mượn sách Marketing bản dịch - Trả đúng hạn', 'ND026', 'ND007'),
('PM016', '2026-11-08', 'Mượn 2 sách Kinh tế - Quản trị - Trả đúng hạn', 'ND027', 'ND003'),
('PM017', '2026-11-09', 'Mượn giáo trình Kinh tế vi mô - Trả trễ 2 ngày', 'ND028', 'ND005'),
('PM018', '2026-11-09', 'Giảng viên mượn 2 giáo trình lập trình - Trả đúng hạn', 'ND043', 'ND006'),
('PM019', '2026-11-10', 'Mượn tiểu thuyết Nhật Bản - Trả trễ 2 ngày', 'ND029', 'ND007'),
('PM020', '2026-11-10', 'Mượn tiểu thuyết Murakami - Trả trễ 6 ngày', 'ND031', 'ND003'),
('PM021', '2026-11-12', 'Mượn giáo trình Giải thuật - Trả bị hư hỏng', 'ND032', 'ND005'),
('PM022', '2026-11-13', 'Mượn giáo trình Giải tích 2 - Trả đúng hạn', 'ND034', 'ND006'),
('PM023', '2026-11-14', 'Giảng viên nhận bản sao đã đặt trước (DT014)', 'ND044', 'ND007'),
('PM024', '2026-11-16', 'Mượn giáo trình Toán cao cấp - Trả đúng hạn', 'ND035', 'ND003'),
('PM025', '2026-11-04', 'Mượn giáo trình Đại số tuyến tính - Trả đúng hạn', 'ND020', 'ND007'),
('PM026', '2026-11-04', 'Mượn giáo trình Đại số tuyến tính - Trả đúng hạn', 'ND021', 'ND003'),
-- Đang mượn còn hạn (PM027 - PM034)
('PM027', '2026-11-24', 'Mượn Chí Phèo - Đang mượn còn hạn', 'ND036', 'ND005'),
('PM028', '2026-11-25', 'Mượn Chí Phèo - Đang mượn còn hạn', 'ND037', 'ND006'),
('PM029', '2026-11-26', 'Mượn Số đỏ và Đại số tuyến tính - Đang mượn còn hạn', 'ND038', 'ND007'),
('PM030', '2026-11-27', 'Mượn Số đỏ - Đang mượn còn hạn', 'ND039', 'ND003'),
('PM031', '2026-11-29', 'Mượn Số đỏ và Đại số tuyến tính - Đang mượn còn hạn', 'ND040', 'ND005'),
('PM032', '2026-11-20', 'Nhân viên khác mượn 4 tiểu thuyết - Đang mượn còn hạn', 'ND054', 'ND006'),
('PM033', '2026-11-22', 'Giảng viên mượn 6 tài liệu giảng dạy - Đang mượn còn hạn', 'ND049', 'ND007'),
('PM034', '2026-11-18', 'Giảng viên mượn Quản trị của tương lai - Đã gia hạn 1 lần', 'ND050', 'ND003'),
-- Đang mượn quá hạn (PM035 - PM036)
('PM035', '2026-10-30', 'Giảng viên mượn Clean Code - Đang quá hạn', 'ND045', 'ND005'),
('PM036', '2026-10-26', 'Nhân viên khác mượn giáo trình lập trình - Đang quá hạn', 'ND052', 'ND006');

-- CHI_TIET_PHIEU_MUON
--    Tham chiếu (ma_tai_lieu, so_thu_tu_ban_sao) tồn tại trong seed/B_tai_lieu.sql
--    và ma_nv_nhan_tra từ NHAN_VIEN (ND003 - ND007) cho các dòng đã trả.
--    Ghi chú (khớp BAN_SAO của mảng B):
--      TL001 #1 'sẵn sàng' (PM007 đã trả), TL001 #2 'đang mượn' (PM002; trước đó PM003 đã trả),
--      TL001 #4 'hư hỏng' (PM005), TL001 #5 'mất' (PM006),
--      TL002 #2 'đang mượn' (PM001; trước đó PM004 nhận theo yêu cầu đặt trước DT005).
--      Một bản sao không có hai dòng mượn chồng thời gian.
INSERT INTO CHI_TIET_PHIEU_MUON (ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te, so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra) VALUES
-- Ca 1: Đang mượn còn hạn (14 ngày theo quy định sinh viên)
('PM001', 1, '2026-12-04', NULL, 0, NULL, 'TL002', 2, NULL),
-- Ca 2: Đang quá hạn (bản sao TL001 #2 đang ở trạng thái 'đang mượn' bên mảng B)
('PM002', 1, '2026-10-15', NULL, 0, NULL, 'TL001', 2, NULL),
-- Ca 3: Đã trả đúng hạn (TL001 #2, không trùng thời gian với PM007 trên TL001 #1)
('PM003', 1, '2026-04-24', '2026-04-20', 0, 'bình thường', 'TL001', 2, 'ND004'),
-- Ca 4: Trả trễ hạn 7 ngày (nhận bản TL002 #2 đang giữ chỗ cho DT005)
('PM004', 1, '2026-03-29', '2026-04-05', 0, 'bình thường', 'TL002', 2, 'ND004'),
-- Ca 5: Trả bị hư hỏng (khớp trạng thái 'hư hỏng' của TL001 #4 bên mảng B)
('PM005', 1, '2026-04-03', '2026-04-02', 0, 'hư hỏng', 'TL001', 4, 'ND005'),
-- Ca 6: Báo mất sách (khớp trạng thái 'mất' của TL001 #5 bên mảng B)
('PM006', 1, '2026-03-15', '2026-03-14', 0, 'mất', 'TL001', 5, 'ND005'),
-- Ca 7: Đã gia hạn tối đa 2 lần (14 + 14 + 14 = 42 ngày từ 2026-04-05 -> 2026-05-17)
('PM007', 1, '2026-05-17', '2026-05-15', 2, 'bình thường', 'TL001', 1, 'ND003'),
-- Lịch sử mượn trả (PM008 - PM026)
('PM008', 1, '2026-11-09', '2026-11-05', 0, 'bình thường', 'TL006', 1, 'ND005'),
('PM008', 2, '2026-11-09', '2026-11-08', 0, 'bình thường', 'TL008', 1, 'ND005'),
('PM009', 1, '2026-11-11', '2026-11-10', 0, 'bình thường', 'TL010', 1, 'ND006'),
('PM010', 1, '2026-11-16', '2026-11-12', 0, 'bình thường', 'TL014', 1, 'ND007'),
('PM010', 2, '2026-11-16', '2026-11-12', 0, 'bình thường', 'TL015', 1, 'ND007'),
('PM010', 3, '2026-11-16', '2026-11-14', 0, 'bình thường', 'TL016', 1, 'ND007'),
('PM011', 1, '2026-11-17', '2026-11-16', 0, 'bình thường', 'TL021', 1, 'ND003'),
('PM012', 1, '2026-11-18', '2026-11-17', 0, 'bình thường', 'TL022', 1, 'ND005'),
('PM012', 2, '2026-11-18', '2026-11-17', 0, 'bình thường', 'TL023', 1, 'ND005'),
('PM013', 1, '2027-01-04', '2026-11-30', 1, 'bình thường', 'TL006', 2, 'ND003'),
('PM013', 2, '2027-01-04', '2026-11-30', 1, 'bình thường', 'TL008', 2, 'ND003'),
('PM014', 1, '2026-11-20', '2026-11-09', 0, 'bình thường', 'TL029', 1, 'ND007'),
('PM015', 1, '2026-11-21', '2026-11-20', 0, 'bình thường', 'TL030', 1, 'ND003'),
('PM016', 1, '2026-11-22', '2026-11-21', 0, 'bình thường', 'TL031', 1, 'ND005'),
('PM016', 2, '2026-11-22', '2026-11-21', 0, 'bình thường', 'TL032', 1, 'ND005'),
('PM017', 1, '2026-11-23', '2026-11-25', 0, 'bình thường', 'TL033', 1, 'ND006'),
('PM018', 1, '2026-12-09', '2026-11-25', 0, 'bình thường', 'TL011', 1, 'ND007'),
('PM018', 2, '2026-12-09', '2026-11-25', 0, 'bình thường', 'TL010', 2, 'ND007'),
('PM019', 1, '2026-11-24', '2026-11-26', 0, 'bình thường', 'TL026', 1, 'ND003'),
('PM020', 1, '2026-11-24', '2026-11-30', 0, 'bình thường', 'TL027', 1, 'ND005'),
('PM021', 1, '2026-11-26', '2026-11-20', 0, 'hư hỏng', 'TL009', 1, 'ND006'),
('PM022', 1, '2026-11-27', '2026-11-27', 0, 'bình thường', 'TL017', 1, 'ND007'),
('PM023', 1, '2026-12-14', '2026-11-28', 0, 'bình thường', 'TL018', 1, 'ND005'),
('PM024', 1, '2026-11-30', '2026-11-29', 0, 'bình thường', 'TL014', 2, 'ND006'),
('PM025', 1, '2026-11-18', '2026-11-13', 0, 'bình thường', 'TL018', 1, 'ND003'),
('PM026', 1, '2026-11-18', '2026-11-13', 0, 'bình thường', 'TL018', 2, 'ND003'),
-- Đang mượn còn hạn (PM027 - PM034)
('PM027', 1, '2026-12-08', NULL, 0, NULL, 'TL024', 1, NULL),
('PM028', 1, '2026-12-09', NULL, 0, NULL, 'TL024', 2, NULL),
('PM029', 1, '2026-12-10', NULL, 0, NULL, 'TL025', 1, NULL),
('PM029', 2, '2026-12-10', NULL, 0, NULL, 'TL018', 2, NULL),
('PM030', 1, '2026-12-11', NULL, 0, NULL, 'TL025', 2, NULL),
('PM031', 1, '2026-12-13', NULL, 0, NULL, 'TL025', 3, NULL),
('PM031', 2, '2026-12-13', NULL, 0, NULL, 'TL018', 1, NULL),
('PM032', 1, '2026-12-20', NULL, 0, NULL, 'TL021', 2, NULL),
('PM032', 2, '2026-12-20', NULL, 0, NULL, 'TL022', 2, NULL),
('PM032', 3, '2026-12-20', NULL, 0, NULL, 'TL023', 2, NULL),
('PM032', 4, '2026-12-20', NULL, 0, NULL, 'TL026', 2, NULL),
('PM033', 1, '2026-12-22', NULL, 0, NULL, 'TL014', 3, NULL),
('PM033', 2, '2026-12-22', NULL, 0, NULL, 'TL015', 2, NULL),
('PM033', 3, '2026-12-22', NULL, 0, NULL, 'TL016', 2, NULL),
('PM033', 4, '2026-12-22', NULL, 0, NULL, 'TL017', 2, NULL),
('PM033', 5, '2026-12-22', NULL, 0, NULL, 'TL029', 2, NULL),
('PM033', 6, '2026-12-22', NULL, 0, NULL, 'TL030', 2, NULL),
('PM034', 1, '2027-01-17', NULL, 1, NULL, 'TL031', 2, NULL),
-- Đang mượn quá hạn (PM035 - PM036)
('PM035', 1, '2026-11-29', NULL, 0, NULL, 'TL007', 1, NULL),
('PM036', 1, '2026-11-25', NULL, 0, NULL, 'TL010', 3, NULL);

-- KIỂM TRA SAU KHI CHÈN
SELECT 'PHIEU_MUON' AS bang, COUNT(*) AS so_dong, 36 AS mong_doi FROM PHIEU_MUON
UNION ALL SELECT 'CHI_TIET_PHIEU_MUON', COUNT(*), 53 FROM CHI_TIET_PHIEU_MUON;
GO
