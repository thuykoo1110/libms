-- =====================================================================
-- LibMS | seed/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: Dữ liệu mẫu cho PHIEU_MUON và CHI_TIET_PHIEU_MUON (PM001–PM007).
-- Phủ đủ: đang mượn còn hạn, đang quá hạn, đã trả đúng hạn, trả trễ,
--          trả hư hỏng, báo mất, đã gia hạn 2 lần.
-- =====================================================================

USE libms;
GO

-- 1. Dữ liệu mẫu cho bảng PHIEU_MUON (Khoảng mã: PM001 - PM007)
-- Tham chiếu ma_doc_gia từ DOC_GIA (ND011 - ND017) và ma_nv_xu_ly từ NHAN_VIEN (ND003 - ND005)
INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly) VALUES
('PM001', '2026-11-20', 'Mượn giáo trình - Đang mượn còn hạn', 'ND011', 'ND003'),
('PM002', '2026-10-01', 'Mượn sách in - Đang quá hạn', 'ND012', 'ND003'),
('PM003', '2026-04-10', 'Mượn sách in - Đã trả đúng hạn', 'ND013', 'ND004'),
('PM004', '2026-03-15', 'Mượn giáo trình - Trả trễ hạn', 'ND014', 'ND004'),
('PM005', '2026-03-20', 'Mượn sách in - Trả bị hư hỏng', 'ND015', 'ND005'),
('PM006', '2026-03-01', 'Mượn sách in - Báo mất sách', 'ND016', 'ND005'),
('PM007', '2026-04-05', 'Mượn sách in - Đã gia hạn tối đa 2 lần và đã trả', 'ND017', 'ND003');

-- 2. Dữ liệu mẫu cho bảng CHI_TIET_PHIEU_MUON
-- Tham chiếu (ma_tai_lieu, so_thu_tu_ban_sao) tồn tại trong seed/B_tai_lieu.sql
-- và ma_nv_nhan_tra từ NHAN_VIEN (ND003 - ND005) cho các dòng đã trả.
-- Ghi chú (khớp BAN_SAO của mảng B):
--   TL001 #1 'sẵn sàng' (PM007 đã trả), TL001 #2 'đang mượn' (PM002; trước đó PM003 đã trả),
--   TL001 #4 'hư hỏng' (PM005), TL001 #5 'mất' (PM006),
--   TL002 #2 'đang mượn' (PM001; trước đó PM004 nhận theo yêu cầu đặt trước DT005).
--   Một bản sao không có hai dòng mượn chồng thời gian.
INSERT INTO CHI_TIET_PHIEU_MUON (
    ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
    so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
) VALUES
-- Ca 1: Đang mượn còn hạn (14 ngày theo quy định sinh viên)
('PM001', 1, '2026-12-04', NULL, 0, NULL, 'TL002', 2, NULL),

-- Ca 2: Đang quá hạn (bản sao TL001 #2 đang ở trạng thái dang_muon bên mảng B)
('PM002', 1, '2026-10-15', NULL, 0, NULL, 'TL001', 2, NULL),

-- Ca 3: Đã trả đúng hạn (TL001 #2, không trùng thời gian với PM007 trên TL001 #1)
('PM003', 1, '2026-04-24', '2026-04-20', 0, 'bình thường', 'TL001', 2, 'ND004'),

-- Ca 4: Trả trễ hạn 7 ngày (nhận bản TL002 #2 đang giữ chỗ cho DT005)
('PM004', 1, '2026-03-29', '2026-04-05', 0, 'bình thường', 'TL002', 2, 'ND004'),

-- Ca 5: Trả bị hư hỏng (khớp trạng thái hu_hong của TL001 #4 bên mảng B)
('PM005', 1, '2026-04-03', '2026-04-02', 0, 'hư hỏng', 'TL001', 4, 'ND005'),

-- Ca 6: Báo mất sách (khớp trạng thái mat của TL001 #5 bên mảng B)
('PM006', 1, '2026-03-15', '2026-03-14', 0, 'mất', 'TL001', 5, 'ND005'),

-- Ca 7: Đã gia hạn tối đa 2 lần (14 + 14 + 14 = 42 ngày từ 2026-04-05 -> 2026-05-17)
('PM007', 1, '2026-05-17', '2026-05-15', 2, 'bình thường', 'TL001', 1, 'ND003');

-- 3. KIỂM TRA DỮ LIỆU SAU KHI NẠP
SELECT 'PHIEU_MUON' AS bang, COUNT(*) AS so_dong, 7 AS mong_doi FROM PHIEU_MUON
UNION ALL
SELECT 'CHI_TIET_PHIEU_MUON', COUNT(*), 7 FROM CHI_TIET_PHIEU_MUON;
GO
