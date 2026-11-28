USE libms;
GO
CREATE OR ALTER FUNCTION dbo.fn_tong_no_phat(@dg varchar(10)) RETURNS decimal(18,0) AS
BEGIN
 RETURN (SELECT COALESCE(SUM(p.so_tien),0) FROM PHIEU_PHAT p JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon
 WHERE m.ma_doc_gia=@dg AND p.trang_thai='chua_thu');
END
GO
CREATE OR ALTER FUNCTION dbo.fn_thu_tu_hang_doi(@dt varchar(10)) RETURNS int AS
BEGIN
 RETURN (SELECT NULLIF(COUNT(*),0) FROM DAT_TRUOC d JOIN DAT_TRUOC x ON x.ma_dat_truoc=@dt AND d.ma_tai_lieu=x.ma_tai_lieu
 WHERE d.trang_thai='dang_cho' AND x.trang_thai='dang_cho' AND (d.ngay_dat<x.ngay_dat OR (d.ngay_dat=x.ngay_dat AND d.ma_dat_truoc<=x.ma_dat_truoc)));
END
GO
CREATE OR ALTER FUNCTION dbo.fn_diem_danh_gia_tb(@tl varchar(10)) RETURNS decimal(3,2) AS
BEGIN
 RETURN (SELECT AVG(CAST(so_sao AS decimal(3,2))) FROM DANH_GIA WHERE ma_tai_lieu=@tl AND trang_thai_hien_thi='hien');
END
GO
