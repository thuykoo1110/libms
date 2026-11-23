-- =====================================================================
-- LibMS | seed/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: INSERT dữ liệu mẫu, chỉ dùng mã trong khoảng của mảng mình.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Khoảng mã: ca trực CA0001–, thông báo TB0001–
--   [ ] Phủ đủ: 2 tuần ca trực (sáng, chiều, tối), có nhân viên trực 2 khu vực trong một ca.
USE libms;
GO

-- 1. CA_TRUC (CA0001 - CA0042)
INSERT INTO CA_TRUC (ma_ca, ten_ca, ngay_truc, gio_bat_dau, gio_ket_thuc) VALUES
('CA0001', 'sang', '2026-11-23', '07:00', '11:30'),
('CA0002', 'chieu', '2026-11-23', '12:30', '17:00'),
('CA0003', 'toi', '2026-11-23', '17:00', '21:00'),
('CA0004', 'sang', '2026-11-24', '07:00', '11:30'),
('CA0005', 'chieu', '2026-11-24', '12:30', '17:00'),
('CA0006', 'toi', '2026-11-24', '17:00', '21:00'),
('CA0007', 'sang', '2026-11-25', '07:00', '11:30'),
('CA0008', 'chieu', '2026-11-25', '12:30', '17:00'),
('CA0009', 'toi', '2026-11-25', '17:00', '21:00'),
('CA0010', 'sang', '2026-11-26', '07:00', '11:30'),
('CA0011', 'chieu', '2026-11-26', '12:30', '17:00'),
('CA0012', 'toi', '2026-11-26', '17:00', '21:00'),
('CA0013', 'sang', '2026-11-27', '07:00', '11:30'),
('CA0014', 'chieu', '2026-11-27', '12:30', '17:00'),
('CA0015', 'toi', '2026-11-27', '17:00', '21:00'),
('CA0016', 'sang', '2026-11-28', '07:00', '11:30'),
('CA0017', 'chieu', '2026-11-28', '12:30', '17:00'),
('CA0018', 'toi', '2026-11-28', '17:00', '21:00'),
('CA0019', 'sang', '2026-11-29', '07:00', '11:30'),
('CA0020', 'chieu', '2026-11-29', '12:30', '17:00'),
('CA0021', 'toi', '2026-11-29', '17:00', '21:00'),
('CA0022', 'sang', '2026-11-30', '07:00', '11:30'),
('CA0023', 'chieu', '2026-11-30', '12:30', '17:00'),
('CA0024', 'toi', '2026-11-30', '17:00', '21:00'),
('CA0025', 'sang', '2026-12-01', '07:00', '11:30'),
('CA0026', 'chieu', '2026-12-01', '12:30', '17:00'),
('CA0027', 'toi', '2026-12-01', '17:00', '21:00'),
('CA0028', 'sang', '2026-12-02', '07:00', '11:30'),
('CA0029', 'chieu', '2026-12-02', '12:30', '17:00'),
('CA0030', 'toi', '2026-12-02', '17:00', '21:00'),
('CA0031', 'sang', '2026-12-03', '07:00', '11:30'),
('CA0032', 'chieu', '2026-12-03', '12:30', '17:00'),
('CA0033', 'toi', '2026-12-03', '17:00', '21:00'),
('CA0034', 'sang', '2026-12-04', '07:00', '11:30'),
('CA0035', 'chieu', '2026-12-04', '12:30', '17:00'),
('CA0036', 'toi', '2026-12-04', '17:00', '21:00'),
('CA0037', 'sang', '2026-12-05', '07:00', '11:30'),
('CA0038', 'chieu', '2026-12-05', '12:30', '17:00'),
('CA0039', 'toi', '2026-12-05', '17:00', '21:00'),
('CA0040', 'sang', '2026-12-06', '07:00', '11:30'),
('CA0041', 'chieu', '2026-12-06', '12:30', '17:00'),
('CA0042', 'toi', '2026-12-06', '17:00', '21:00');
GO

-- 2. PHAN_CONG (86 dòng)
INSERT INTO PHAN_CONG (ma_nv, ma_ca, ma_khu_vuc, ghi_chu) VALUES
('ND002', 'CA0001', 'KV01', 'Truc quay muon tra'),
('ND003', 'CA0001', 'KV02', NULL),
('ND004', 'CA0001', 'KV03', NULL),
('ND005', 'CA0002', 'KV01', NULL),
('ND006', 'CA0002', 'KV02', NULL),
('ND007', 'CA0002', 'KV04', NULL),
('ND002', 'CA0003', 'KV01', NULL),
('ND003', 'CA0003', 'KV02', NULL),
('ND004', 'CA0004', 'KV01', NULL),
('ND005', 'CA0004', 'KV02', NULL),
('ND006', 'CA0004', 'KV03', NULL),
('ND007', 'CA0005', 'KV01', NULL),
('ND002', 'CA0005', 'KV02', NULL),
('ND003', 'CA0005', 'KV04', NULL),
('ND004', 'CA0006', 'KV01', NULL),
('ND004', 'CA0006', 'KV02', 'Kiem nhiem them khu doc tai cho'),
('ND006', 'CA0007', 'KV01', NULL),
('ND007', 'CA0007', 'KV02', NULL),
('ND002', 'CA0007', 'KV03', NULL),
('ND003', 'CA0008', 'KV01', NULL),
('ND004', 'CA0008', 'KV02', NULL),
('ND005', 'CA0008', 'KV04', NULL),
('ND006', 'CA0009', 'KV01', NULL),
('ND007', 'CA0009', 'KV02', NULL),
('ND002', 'CA0010', 'KV01', NULL),
('ND003', 'CA0010', 'KV02', NULL),
('ND004', 'CA0010', 'KV03', NULL),
('ND005', 'CA0011', 'KV01', NULL),
('ND006', 'CA0011', 'KV02', NULL),
('ND007', 'CA0011', 'KV04', NULL),
('ND002', 'CA0012', 'KV01', NULL),
('ND002', 'CA0012', 'KV02', NULL),
('ND004', 'CA0013', 'KV01', NULL),
('ND005', 'CA0013', 'KV02', NULL),
('ND006', 'CA0013', 'KV03', NULL),
('ND007', 'CA0014', 'KV01', NULL),
('ND002', 'CA0014', 'KV02', NULL),
('ND003', 'CA0014', 'KV04', NULL),
('ND004', 'CA0015', 'KV01', NULL),
('ND005', 'CA0015', 'KV02', NULL),
('ND006', 'CA0016', 'KV01', NULL),
('ND007', 'CA0016', 'KV02', NULL),
('ND003', 'CA0017', 'KV01', NULL),
('ND004', 'CA0022', 'KV01', NULL),
('ND005', 'CA0022', 'KV02', NULL),
('ND006', 'CA0022', 'KV03', NULL),
('ND007', 'CA0023', 'KV01', NULL),
('ND002', 'CA0023', 'KV02', NULL),
('ND003', 'CA0023', 'KV04', NULL),
('ND004', 'CA0024', 'KV01', NULL),
('ND005', 'CA0024', 'KV02', NULL),
('ND006', 'CA0025', 'KV01', NULL),
('ND007', 'CA0025', 'KV02', NULL),
('ND002', 'CA0025', 'KV03', NULL),
('ND003', 'CA0026', 'KV01', NULL),
('ND004', 'CA0026', 'KV02', NULL),
('ND005', 'CA0026', 'KV04', NULL),
('ND006', 'CA0027', 'KV01', NULL),
('ND006', 'CA0027', 'KV02', NULL),
('ND002', 'CA0028', 'KV01', NULL),
('ND003', 'CA0028', 'KV02', NULL),
('ND004', 'CA0028', 'KV03', NULL),
('ND005', 'CA0029', 'KV01', NULL),
('ND006', 'CA0029', 'KV02', NULL),
('ND007', 'CA0029', 'KV04', NULL),
('ND002', 'CA0030', 'KV01', NULL),
('ND003', 'CA0030', 'KV02', NULL),
('ND004', 'CA0031', 'KV01', NULL),
('ND005', 'CA0031', 'KV02', NULL),
('ND006', 'CA0031', 'KV03', NULL),
('ND007', 'CA0032', 'KV01', NULL),
('ND002', 'CA0032', 'KV02', NULL),
('ND003', 'CA0032', 'KV04', NULL),
('ND004', 'CA0033', 'KV01', NULL),
('ND004', 'CA0033', 'KV02', NULL),
('ND006', 'CA0034', 'KV01', NULL),
('ND007', 'CA0034', 'KV02', NULL),
('ND002', 'CA0034', 'KV03', NULL),
('ND003', 'CA0035', 'KV01', NULL),
('ND004', 'CA0035', 'KV02', NULL),
('ND005', 'CA0035', 'KV04', NULL),
('ND006', 'CA0036', 'KV01', NULL),
('ND007', 'CA0036', 'KV02', NULL),
('ND002', 'CA0037', 'KV01', NULL),
('ND003', 'CA0037', 'KV02', NULL),
('ND005', 'CA0038', 'KV01', NULL);
GO

-- 3. KIỂM TRA SAU KHI CHÈN
SELECT 'CA_TRUC' AS bang, COUNT(*) AS so_dong, 42 AS mong_doi FROM CA_TRUC
UNION ALL SELECT 'PHAN_CONG', COUNT(*), 86 FROM PHAN_CONG;

-- BR20: không (nhân viên, ca) nào trực quá 2 khu vực. Mong đợi: 0 dòng.
SELECT ma_nv, ma_ca, COUNT(*) AS so_khu_vuc
FROM PHAN_CONG
GROUP BY ma_nv, ma_ca
HAVING COUNT(*) > 2;

-- BR20: không xếp nhân viên đã nghỉ việc. Mong đợi: 0 dòng.
SELECT pc.ma_nv
FROM PHAN_CONG pc
JOIN NHAN_VIEN nv ON nv.ma_nguoi_dung = pc.ma_nv
WHERE nv.trang_thai_lam_viec = 'nghi_viec';
GO

