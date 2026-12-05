-- =====================================================================
-- LibMS | index/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: CREATE INDEX cho mảng C (SQL Server), nêu rõ FR/BR phục vụ
--           và lý do chọn cột, thứ tự cột.
-- =====================================================================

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
