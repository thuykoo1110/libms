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
JOIN  (SELECT ma_nguoi_dung, 'sinh viên' AS loai_doc_gia, khoa AS ten_don_vi FROM SINH_VIEN
  UNION ALL
  SELECT ma_nguoi_dung, 'giảng viên' AS loai_doc_gia, bo_mon AS ten_don_vi FROM GIANG_VIEN
  UNION ALL
  SELECT ma_nguoi_dung, 'nhân viên khác' AS loai_doc_gia, don_vi_cong_tac AS ten_don_vi FROM NHAN_VIEN_KHAC) AS dt
    ON dt.ma_nguoi_dung = pm.ma_doc_gia
WHERE  pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY dt.loai_doc_gia, ISNULL(dt.ten_don_vi, 'chua_khai_bao')
HAVING COUNT(*) >= 1
ORDER BY dt.loai_doc_gia, so_luot_muon DESC, don_vi;
GO

DECLARE @pham_vi VARCHAR(20) = NULL;   -- ví dụ 'sinh viên'

SELECT ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta
FROM   THAM_SO_HE_THONG
WHERE  @pham_vi IS NULL OR pham_vi_ap_dung = @pham_vi
ORDER BY ma_tham_so, pham_vi_ap_dung;
GO
