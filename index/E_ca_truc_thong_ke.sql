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