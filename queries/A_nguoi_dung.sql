USE libms;
GO
-- =====================================================================
-- Q1. FR36, màn hình M10 (báo cáo): THỐNG KÊ LƯỢT MƯỢN THEO ĐỐI TƯỢNG ĐỘC GIẢ
--     VÀ KHOA / BỘ MÔN / ĐƠN VỊ CÔNG TÁC
-- =====================================================================
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT dt.loai_doc_gia,
  ISNULL(dt.ten_don_vi, 'chua_khai_bao')  AS don_vi,
  COUNT(*)                            AS so_luot_muon,
  COUNT(DISTINCT pm.ma_phieu_muon)    AS so_phieu_muon,
  COUNT(DISTINCT pm.ma_doc_gia)       AS so_doc_gia_muon,
  MIN(pm.ngay_muon)                   AS lan_muon_dau,
  MAX(pm.ngay_muon)                   AS lan_muon_cuoi
FROM   PHIEU_MUON AS pm
JOIN   CHI_TIET_PHIEU_MUON AS ct ON ct.ma_phieu_muon = pm.ma_phieu_muon
JOIN  (SELECT ma_nguoi_dung, 'sinh_vien' AS loai_doc_gia, khoa AS ten_don_vi FROM SINH_VIEN
  UNION ALL
  SELECT ma_nguoi_dung, 'giang_vien' AS loai_doc_gia, bo_mon AS ten_don_vi FROM GIANG_VIEN
  UNION ALL
  SELECT ma_nguoi_dung, 'nhan_vien_khac' AS loai_doc_gia, don_vi_cong_tac AS ten_don_vi FROM NHAN_VIEN_KHAC) AS dt
    ON dt.ma_nguoi_dung = pm.ma_doc_gia
WHERE  pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY dt.loai_doc_gia, ISNULL(dt.ten_don_vi, 'chua_khai_bao')
HAVING COUNT(*) >= 1
ORDER BY dt.loai_doc_gia, so_luot_muon DESC, don_vi;
GO

-- Kết quả mong đợi với seed/A_nguoi_dung.sql + seed/C_muon_tra.sql
--   (7 phiếu PM001-PM007, mỗi phiếu 1 dòng chi tiết, ngày mượn 2026-03-01 đến 2026-05-01,
--    ND011-ND017 đều là sinh viên); khoảng ngày 2026-01-01 .. 2026-12-31:
--   loai_doc_gia | don_vi                          | so_luot | so_phieu | so_doc_gia
--   sinh_vien    | Khoa học và Kỹ thuật Máy tính   |   2     |   2      |   2        (ND011, ND017)
--   sinh_vien    | Công nghệ Vật liệu              |   1     |   1      |   1
--   sinh_vien    | Cơ khí                          |   1     |   1      |   1
--   sinh_vien    | Điện - Điện tử                  |   1     |   1      |   1
--   sinh_vien    | Kỹ thuật Hóa học                |   1     |   1      |   1
--   sinh_vien    | chua_khai_bao                   |   1     |   1      |   1        (ND015, khoa NULL)
--   Không có dòng giang_vien, nhan_vien_khac vì trong seed chưa có phiếu mượn của họ.
--   Tổng so_luot_muon = 7. Các dòng cùng 1 lượt có thể đứng thứ tự khác tùy collation.
--   Ca lọc ngày: đặt @tu_ngay = '2026-04-01', @den_ngay = '2026-04-30' thì chỉ còn các phiếu
--   mượn trong tháng 4 (PM002, PM003, PM007).
--   (Kết quả dựa trên seed trên GitHub; nếu seed C của nhóm đổi thì số cũng đổi.)

-- =====================================================================
-- LIỆT KÊ THAM SỐ HỆ THỐNG
-- =====================================================================
DECLARE @pham_vi VARCHAR(20) = NULL;   -- ví dụ 'sinh_vien'

SELECT ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta
FROM   THAM_SO_HE_THONG
WHERE  @pham_vi IS NULL OR pham_vi_ap_dung = @pham_vi
ORDER BY ma_tham_so, pham_vi_ap_dung;
GO
