USE libms;
GO

-- QUERY 1: Tìm tài liệu theo tiêu đề, tác giả, từ khóa hoặc ISBN
DECLARE @tu_khoa NVARCHAR(100) = N'lập trình';

SELECT DISTINCT
    tl.ma_tai_lieu, tl.isbn, tl.tieu_de, tl.nam_xuat_ban,
    tl.lan_tai_ban, tl.so_trang, tl.ngon_ngu, tl.loai_tai_lieu,
    tl.trang_thai_phuc_vu, tl.gia_bia, tl.duong_dan_dien_tu, tl.ma_nxb
FROM TAI_LIEU tl
LEFT JOIN VIET v ON tl.ma_tai_lieu = v.ma_tai_lieu
LEFT JOIN TAC_GIA tg ON v.ma_tac_gia = tg.ma_tac_gia
LEFT JOIN TAI_LIEU_TU_KHOA tk ON tl.ma_tai_lieu = tk.ma_tai_lieu
WHERE
    @tu_khoa IS NULL
    OR tl.tieu_de COLLATE Vietnamese_CI_AI
        LIKE N'%' + @tu_khoa + N'%'
    OR CONCAT_WS(N' ', NULLIF(tg.ho, N''),
                      NULLIF(tg.ten_dem, N''),
                      NULLIF(tg.ten, N''))
        COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tk.tu_khoa COLLATE Vietnamese_CI_AI
        LIKE N'%' + @tu_khoa + N'%'
    OR tl.isbn COLLATE Vietnamese_CI_AI
        LIKE N'%' + @tu_khoa + N'%'
ORDER BY tl.nam_xuat_ban DESC, tl.tieu_de ASC;
GO


-- QUERY 2: Xem lịch sử mượn của một độc giả
DECLARE @ma_doc_gia VARCHAR(10) = 'ND012';

SELECT
    pm.ma_phieu_muon,
    ct.stt,
    pm.ngay_muon,
    ct.ma_tai_lieu,
    tl.tieu_de,
    ct.so_thu_tu_ban_sao,
    ct.han_tra,
    ct.ngay_tra_thuc_te,
    ct.so_lan_gia_han,
    ct.tinh_trang_khi_tra,
    dbo.fn_so_ngay_qua_han(ct.ma_phieu_muon, ct.stt) AS so_ngay_qua_han,
    CASE
        WHEN ct.ngay_tra_thuc_te IS NOT NULL THEN 'đã kết thúc'
        WHEN ct.han_tra < CAST(GETDATE() AS DATE) THEN 'quá hạn'
        ELSE 'đang mượn'
    END AS trang_thai_dong
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ma_doc_gia = @ma_doc_gia
ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon DESC, ct.stt ASC;
GO


-- QUERY 3: Tổng tiền nhập theo nhà cung cấp và tháng
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT
    ncc.ma_ncc,
    ncc.ten_ncc,
    YEAR(pn.ngay_nhap) AS nam,
    MONTH(pn.ngay_nhap) AS thang,
    COUNT(DISTINCT pn.ma_phieu_nhap) AS so_phieu_nhap,
    SUM(ct.so_luong) AS tong_so_cuon,
    SUM(ct.so_luong * ct.don_gia) AS tong_tien_nhap
FROM NHA_CUNG_CAP AS ncc
JOIN PHIEU_NHAP AS pn ON pn.ma_ncc = ncc.ma_ncc
JOIN CHI_TIET_PHIEU_NHAP AS ct
    ON ct.ma_phieu_nhap = pn.ma_phieu_nhap
WHERE pn.hinh_thuc_nhap = 'mua'
  AND pn.ngay_nhap BETWEEN @tu_ngay AND @den_ngay
GROUP BY ncc.ma_ncc, ncc.ten_ncc,
         YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap)
ORDER BY nam, thang, tong_tien_nhap DESC;
GO


-- QUERY 4: Tiền phạt theo tháng và loại, tách đã thu/chưa thu
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT
    YEAR(ngay_lap) AS nam,
    MONTH(ngay_lap) AS thang,
    loai_phat,
    COUNT(*) AS so_phieu,
    SUM(so_tien) AS tong_tien_phat,
    SUM(CASE WHEN trang_thai = 'đã thu'
             THEN so_tien ELSE 0 END) AS da_thu,
    SUM(CASE WHEN trang_thai = 'chưa thu'
             THEN so_tien ELSE 0 END) AS chua_thu
FROM PHIEU_PHAT
WHERE trang_thai <> 'đã hủy'
  AND ngay_lap BETWEEN @tu_ngay AND @den_ngay
GROUP BY YEAR(ngay_lap), MONTH(ngay_lap), loai_phat
ORDER BY nam, thang, loai_phat;
GO


-- QUERY 5: Tài liệu được mượn nhiều nhất trong từng thể loại
-- Giữ tất cả tài liệu đồng hạng cao nhất
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT
    tlo.ma_the_loai,
    tlo.ten_the_loai,
    tl.ma_tai_lieu,
    tl.tieu_de,
    COUNT(*) AS so_luot_muon
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN THUOC th ON th.ma_tai_lieu = ct.ma_tai_lieu
JOIN THE_LOAI tlo ON tlo.ma_the_loai = th.ma_the_loai
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY tlo.ma_the_loai, tlo.ten_the_loai,
         tl.ma_tai_lieu, tl.tieu_de
HAVING COUNT(*) = (
    SELECT MAX(d.so_luot)
    FROM (
        SELECT
            th2.ma_the_loai,
            ct2.ma_tai_lieu,
            COUNT(*) AS so_luot
        FROM CHI_TIET_PHIEU_MUON ct2
        JOIN PHIEU_MUON pm2
            ON pm2.ma_phieu_muon = ct2.ma_phieu_muon
        JOIN THUOC th2 ON th2.ma_tai_lieu = ct2.ma_tai_lieu
        WHERE pm2.ngay_muon BETWEEN @tu_ngay AND @den_ngay
        GROUP BY th2.ma_the_loai, ct2.ma_tai_lieu
    ) AS d
    WHERE d.ma_the_loai = tlo.ma_the_loai
)
ORDER BY so_luot_muon DESC, tlo.ma_the_loai, tl.ma_tai_lieu;
GO