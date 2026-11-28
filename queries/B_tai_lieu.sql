-- =====================================================================
-- LibMS | queries/B_tai_lieu.sql
-- Mảng B: Tài liệu, bản sao, nhập kho
-- Người phụ trách: Châu Mạnh Phát
-- Nội dung: Truy vấn cho từng FR, mỗi truy vấn ghi FR, đầu vào, đầu ra.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Truy vấn cho FR06–FR08 (lọc thể loại gồm cả con cháu: truy vấn đệ quy), FR23–FR28, FR34–FR35


USE libms;
GO
-- =====================================================================
-- Truy vấn 1 (Hàng 1.2.a - FR06 / Màn hình M02):
--   - Chức năng: Tìm kiếm tài liệu theo tiêu đề, tác giả, từ khóa hoặc ISBN.
--   - Đầu vào  : @tu_khoa NVARCHAR(100) - chuỗi từ khóa người dùng nhập.
--   - Đầu ra   : Danh sách tài liệu khớp điều kiện (ma_tai_lieu, isbn, tieu_de,
--                nam_xuat_ban, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, duong_dan_dien_tu).
-- =====================================================================
DECLARE @tu_khoa NVARCHAR(100) = N'lập trình';

SELECT DISTINCT
    tl.ma_tai_lieu,
    tl.isbn,
    tl.tieu_de,
    tl.nam_xuat_ban,
    tl.lan_tai_ban,
    tl.so_trang,
    tl.ngon_ngu,
    tl.loai_tai_lieu,
    tl.trang_thai_phuc_vu,
    tl.gia_bia,
    tl.duong_dan_dien_tu,
    tl.ma_nxb
FROM TAI_LIEU tl
    LEFT JOIN VIET v ON tl.ma_tai_lieu = v.ma_tai_lieu
    LEFT JOIN TAC_GIA tg ON v.ma_tac_gia = tg.ma_tac_gia
    LEFT JOIN TAI_LIEU_TU_KHOA tk ON tl.ma_tai_lieu = tk.ma_tai_lieu
WHERE
    @tu_khoa IS NULL
    OR tl.tieu_de COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR CONCAT_WS(N' ', NULLIF(tg.ho, N''), NULLIF(tg.ten_dem, N''), NULLIF(tg.ten, N''))
        COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tk.tu_khoa COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tl.isbn COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
ORDER BY
    tl.nam_xuat_ban DESC,
    tl.tieu_de ASC
;
GO