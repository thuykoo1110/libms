USE libms;
GO
-- FR33/M10. Nhóm theo tháng lập, loại phạt. Tách khoản đã thu và khoản còn nợ.
SELECT DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1) AS thang, loai_phat,
       COUNT(*) AS so_phieu, SUM(so_tien) AS tong_phat,
       SUM(CASE WHEN trang_thai='đã thu' THEN so_tien ELSE 0 END) AS da_thu,
       SUM(CASE WHEN trang_thai='chưa thu' THEN so_tien ELSE 0 END) AS chua_thu
FROM PHIEU_PHAT WHERE trang_thai<>'đã hủy'
GROUP BY DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1), loai_phat
ORDER BY thang, loai_phat;
GO

-- ND015: nợ/phạt và chi tiết phiếu. ND018: yêu cầu đang giữ chỗ.
DECLARE @ma_doc_gia varchar(10)='ND015';
SELECT dbo.fn_tong_no_phat(@ma_doc_gia) AS no_phat_chua_thu,
 dbo.fn_phat_tam_tinh(@ma_doc_gia) AS phat_tam_tinh;
SELECT d.ma_dat_truoc,t.tieu_de,d.ngay_dat,d.trang_thai,d.han_nhan,
 dbo.fn_thu_tu_hang_doi(d.ma_dat_truoc) AS thu_tu_hang_doi
FROM DAT_TRUOC d JOIN TAI_LIEU t ON t.ma_tai_lieu=d.ma_tai_lieu
WHERE d.ma_doc_gia='ND018' ORDER BY d.ngay_dat DESC,d.ma_dat_truoc DESC;
SELECT pp.*,pm.ma_doc_gia,ct.ma_tai_lieu,ct.so_thu_tu_ban_sao,t.tieu_de
FROM PHIEU_PHAT pp JOIN PHIEU_MUON pm ON pm.ma_phieu_muon=pp.ma_phieu_muon
JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon=pp.ma_phieu_muon AND ct.stt=pp.stt_chi_tiet
JOIN TAI_LIEU t ON t.ma_tai_lieu=ct.ma_tai_lieu
WHERE pm.ma_doc_gia=@ma_doc_gia ORDER BY pp.ngay_lap DESC,pp.ma_phieu_phat DESC;
GO
