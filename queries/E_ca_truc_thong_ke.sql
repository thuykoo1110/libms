-- =====================================================================
-- LibMS | queries/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thông báo, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Truy vấn cho từng FR, mỗi truy vấn ghi FR, đầu vào, đầu ra.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [ ] Truy vấn cho FR29–FR30, thống kê FR31–FR36 (GROUP BY, HAVING, window function)

USE libms;
GO

-- =====================================================================
-- FR29 | M09 | Xem lịch trực theo khoảng ngày (lưới Tuần x Ca)
-- =====================================================================
DECLARE @tu_ngay date = '2026-11-23', @den_ngay date = '2026-11-29';

SELECT ct.ngay_truc, ct.ten_ca, ct.gio_bat_dau, ct.gio_ket_thuc,
       kv.ten_khu_vuc,
       CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS nhan_vien,
       pc.ghi_chu
FROM CA_TRUC ct
LEFT JOIN PHAN_CONG pc  ON pc.ma_ca = ct.ma_ca
LEFT JOIN KHU_VUC kv    ON kv.ma_khu_vuc = pc.ma_khu_vuc
LEFT JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pc.ma_nv
WHERE ct.ngay_truc BETWEEN @tu_ngay AND @den_ngay
ORDER BY ct.ngay_truc, ct.gio_bat_dau, kv.ma_khu_vuc;
GO

-- =====================================================================
-- FR30 | M09 | Cán bộ thư viện xem lịch trực cá nhân
-- =====================================================================
DECLARE @ma_nv varchar(10) = 'ND002', @tu_ngay date = '2026-11-23';

SELECT ct.ngay_truc, ct.ten_ca, ct.gio_bat_dau, ct.gio_ket_thuc,
       kv.ten_khu_vuc, kv.loai_khu_vuc, pc.ghi_chu
FROM PHAN_CONG pc
JOIN CA_TRUC ct ON ct.ma_ca = pc.ma_ca
JOIN KHU_VUC kv ON kv.ma_khu_vuc = pc.ma_khu_vuc
WHERE pc.ma_nv = @ma_nv
  AND ct.ngay_truc >= @tu_ngay
ORDER BY ct.ngay_truc, ct.gio_bat_dau, kv.ma_khu_vuc;
GO

-- =====================================================================
-- Q5 | FR31 | M10 Bảng điều khiển báo cáo
-- =====================================================================
DECLARE @tu_ngay date = '2026-01-01', @den_ngay date = '2026-12-31';

SELECT tlo.ma_the_loai,
       tlo.ten_the_loai,
       tl.ma_tai_lieu,
       tl.tieu_de,
       COUNT(*) AS so_luot_muon
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN THUOC th      ON th.ma_tai_lieu = ct.ma_tai_lieu
JOIN THE_LOAI tlo  ON tlo.ma_the_loai = th.ma_the_loai
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY tlo.ma_the_loai, tlo.ten_the_loai, tl.ma_tai_lieu, tl.tieu_de
HAVING COUNT(*) = (
    SELECT MAX(d.so_luot)
    FROM (
        SELECT th2.ma_the_loai, ct2.ma_tai_lieu, COUNT(*) AS so_luot
        FROM CHI_TIET_PHIEU_MUON ct2
        JOIN PHIEU_MUON pm2 ON pm2.ma_phieu_muon = ct2.ma_phieu_muon
        JOIN THUOC th2      ON th2.ma_tai_lieu = ct2.ma_tai_lieu
        WHERE pm2.ngay_muon BETWEEN @tu_ngay AND @den_ngay
        GROUP BY th2.ma_the_loai, ct2.ma_tai_lieu
    ) AS d
    WHERE d.ma_the_loai = tlo.ma_the_loai
)
ORDER BY so_luot_muon DESC, tlo.ma_the_loai, tl.ma_tai_lieu;
GO

-- =====================================================================
-- FR32 | M10 | Danh sách độc giả đang có sách quá hạn
-- =====================================================================
DECLARE @hom_nay  date = CAST(GETDATE() AS date);
DECLARE @muc_phat decimal(18,0) = (SELECT TRY_CONVERT(decimal(18,0), gia_tri)
                                   FROM THAM_SO_HE_THONG
                                   WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN' AND pham_vi_ap_dung = 'tất cả');

SELECT pm.ma_doc_gia,
       CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten,
       COUNT(*) AS so_cuon_qua_han,
       MAX(DATEDIFF(day, ct.han_tra, @hom_nay)) AS so_ngay_tre_nhieu_nhat,
       SUM(CASE WHEN DATEDIFF(day, ct.han_tra, @hom_nay) * @muc_phat < tl.gia_bia
                THEN DATEDIFF(day, ct.han_tra, @hom_nay) * @muc_phat
                ELSE tl.gia_bia END) AS phat_tam_tinh
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pm.ma_doc_gia
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE ct.ngay_tra_thuc_te IS NULL
  AND ct.han_tra < @hom_nay
GROUP BY pm.ma_doc_gia, nd.ho, nd.ten_dem, nd.ten
ORDER BY phat_tam_tinh DESC, pm.ma_doc_gia;
GO
