
SET NOEXEC ON;
GO


-- ######################################################################
-- ##### NGUỒN: index/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO


-- ---------------------------------------------------------------------
-- 1. idx_nhan_vien_quan_ly  (khóa ngoại QUAN_LY, BR22) tìm cấp dưới trực tiếp của một người quản lý
-- ---------------------------------------------------------------------
CREATE NONCLUSTERED INDEX idx_nhan_vien_quan_ly
ON NHAN_VIEN (ma_nguoi_quan_ly);
GO

-- ---------------------------------------------------------------------
-- 2. idx_the_thu_vien_trang_thai_het_han 
-- ---------------------------------------------------------------------
CREATE NONCLUSTERED INDEX idx_the_thu_vien_trang_thai_het_han
ON THE_THU_VIEN (trang_thai, ngay_het_han)
INCLUDE (ma_doc_gia);
GO

-- ---------------------------------------------------------------------
-- 3. idx_nguoi_dung_ten_ho  
-- ---------------------------------------------------------------------
CREATE NONCLUSTERED INDEX idx_nguoi_dung_ten_ho
ON NGUOI_DUNG (ten, ho);
GO
GO

-- ######################################################################
-- ##### NGUỒN: index/B_tai_lieu.sql
-- ######################################################################

USE libms;
GO

CREATE INDEX idx_ban_sao_tinh_trang_ma_khu_vuc
ON BAN_SAO (tinh_trang, ma_khu_vuc);
GO
GO

-- ######################################################################
-- ##### NGUỒN: index/C_muon_tra.sql
-- ######################################################################

USE libms;
GO

-- 1. Phục vụ FR09 (tra cứu lịch sử mượn của độc giả theo thứ tự mới nhất)
--    và BR06/BR10 (tìm các phiếu mượn của một độc giả).
--    Thứ tự cột: ma_doc_gia lọc đẳng thức trước, ngay_muon DESC sắp xếp sẵn.
CREATE INDEX idx_phieu_muon_doc_gia_ngay
    ON PHIEU_MUON (ma_doc_gia, ngay_muon DESC)
    INCLUDE (ma_nv_xu_ly, ghi_chu);
GO

-- 2. Phục vụ BR09 & trigger/truy vấn tìm bản sao đang mượn hoặc lịch sử của bản sao (BR19).
--    Thứ tự cột: (ma_tai_lieu, so_thu_tu_ban_sao) khớp khóa chính BAN_SAO,
--    ngay_tra_thuc_te giúp lọc nhanh dòng chưa trả (IS NULL) hoặc đã trả.
CREATE INDEX idx_ctpm_ban_sao_ngay_tra
    ON CHI_TIET_PHIEU_MUON (ma_tai_lieu, so_thu_tu_ban_sao, ngay_tra_thuc_te);
GO

-- 3. Filtered Unique Index phục vụ BR09 ở tầng chỉ mục:
--    mỗi bản sao tại một thời điểm chỉ có tối đa 1 dòng chưa trả.
CREATE UNIQUE INDEX uq_ctpm_ban_sao_dang_muon
    ON CHI_TIET_PHIEU_MUON (ma_tai_lieu, so_thu_tu_ban_sao)
    WHERE ngay_tra_thuc_te IS NULL;
GO

-- 4. Filtered Index phục vụ BR10, FR14, FR32 và fn_phat_tam_tinh:
--    chỉ đánh chỉ mục trên tập nhỏ các dòng chưa trả, sắp theo han_tra
--    để quét nhanh các dòng quá hạn (han_tra < GETDATE()).
CREATE INDEX idx_ctpm_chua_tra_han_tra
    ON CHI_TIET_PHIEU_MUON (han_tra)
    INCLUDE (ma_phieu_muon, ma_tai_lieu, so_thu_tu_ban_sao, ngay_tra_thuc_te)
    WHERE ngay_tra_thuc_te IS NULL;
GO
GO

-- ######################################################################
-- ##### NGUỒN: index/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO
-- FR17 / BR12: lọc hàng đợi theo tài liệu, trạng thái;
-- sắp xếp theo ngày đặt, dùng mã đặt trước để phân định khi trùng ngày.
CREATE INDEX idx_dat_truoc_hang_doi
ON DAT_TRUOC (ma_tai_lieu, trang_thai, ngay_dat, ma_dat_truoc);
GO
GO

-- ######################################################################
-- ##### NGUỒN: index/E_ca_truc_thong_ke.sql
-- ######################################################################

-- =====================================================================
-- LibMS | index/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: CREATE INDEX, mỗi index ghi rõ phục vụ truy vấn nào.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Chỉ mục cho các truy vấn hay dùng của mảng, ghi lý do chọn cột và thứ tự cột

USE libms;
GO

CREATE INDEX ix_ca_truc_ngay_truc
    ON CA_TRUC (ngay_truc);
GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
