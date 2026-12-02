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
