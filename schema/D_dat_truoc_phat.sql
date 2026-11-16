USE libms;
GO
SET ANSI_NULLS ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET CONCAT_NULL_YIELDS_NULL ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON; SET NUMERIC_ROUNDABORT OFF;
CREATE TABLE DAT_TRUOC (
 ma_dat_truoc VARCHAR(10) PRIMARY KEY,
 ngay_dat DATETIME NOT NULL,
 trang_thai VARCHAR(20) NOT NULL DEFAULT 'dang_cho',
 han_nhan DATETIME NULL,
 ma_doc_gia VARCHAR(10) NOT NULL,
 ma_tai_lieu VARCHAR(10) NOT NULL,
 ma_tai_lieu_giu_cho VARCHAR(10) NULL,
 so_thu_tu_giu_cho SMALLINT NULL,

 CONSTRAINT chk_d_dt_state CHECK(trang_thai IN ('dang_cho','san_sang_nhan','da_nhan','da_huy','het_han')),
 CONSTRAINT chk_d_dt_date CHECK(han_nhan IS NULL OR han_nhan>=ngay_dat),
 CONSTRAINT chk_d_dt_pair CHECK((ma_tai_lieu_giu_cho IS NULL AND so_thu_tu_giu_cho IS NULL)
  OR (ma_tai_lieu_giu_cho IS NOT NULL AND so_thu_tu_giu_cho IS NOT NULL)),
 CONSTRAINT chk_d_dt_title CHECK(ma_tai_lieu_giu_cho IS NULL OR ma_tai_lieu_giu_cho=ma_tai_lieu),
 CONSTRAINT chk_d_dt_stt CHECK(so_thu_tu_giu_cho IS NULL OR so_thu_tu_giu_cho>=1),
 CONSTRAINT chk_d_dt_ready CHECK(trang_thai<>'san_sang_nhan' OR
  (han_nhan IS NOT NULL AND ma_tai_lieu_giu_cho IS NOT NULL AND so_thu_tu_giu_cho IS NOT NULL)),
 CONSTRAINT chk_d_dt_wait CHECK(trang_thai<>'dang_cho' OR
  (han_nhan IS NULL AND ma_tai_lieu_giu_cho IS NULL AND so_thu_tu_giu_cho IS NULL))
);
CREATE TABLE PHIEU_PHAT (
 ma_phieu_phat VARCHAR(10) PRIMARY KEY,
 loai_phat VARCHAR(20) NOT NULL,
 so_tien DECIMAL(12,0) NOT NULL,
 ngay_lap DATE NOT NULL,
 trang_thai VARCHAR(20) NOT NULL DEFAULT 'chua_thu',
 ngay_thu DATE NULL,
 phuong_thuc_thu VARCHAR(20) NULL,
 ma_phieu_muon VARCHAR(10) NOT NULL,
 stt_chi_tiet SMALLINT NOT NULL,
 ma_nv_thu VARCHAR(10) NULL,
 ly_do_huy VARCHAR(255) NULL, -- S2: có trong phân công, chưa có ở từ điển gốc
 CONSTRAINT uq_d_pp_type UNIQUE(ma_phieu_muon,stt_chi_tiet,loai_phat),
 CONSTRAINT chk_d_pp_type CHECK(loai_phat IN ('qua_han','hu_hong','mat')),
 CONSTRAINT chk_d_pp_money CHECK(so_tien>=0),
 CONSTRAINT chk_d_pp_stt CHECK(stt_chi_tiet>=1),
 CONSTRAINT chk_d_pp_state CHECK(trang_thai IN ('chua_thu','da_thu','da_huy')),
 CONSTRAINT chk_d_pp_method CHECK(phuong_thuc_thu IS NULL OR phuong_thuc_thu IN ('tien_mat','chuyen_khoan')),
 CONSTRAINT chk_d_pp_date CHECK(ngay_thu IS NULL OR ngay_thu>=ngay_lap),
 CONSTRAINT chk_d_pp_payment CHECK(
  (trang_thai='da_thu' AND ngay_thu IS NOT NULL AND phuong_thuc_thu IS NOT NULL AND ma_nv_thu IS NOT NULL)
  OR (trang_thai IN ('chua_thu','da_huy') AND ngay_thu IS NULL AND phuong_thuc_thu IS NULL AND ma_nv_thu IS NULL)),
 CONSTRAINT chk_d_pp_cancel CHECK(
  (trang_thai='da_huy' AND ly_do_huy IS NOT NULL AND LEN(TRIM(ly_do_huy))>0)
  OR (trang_thai<>'da_huy' AND ly_do_huy IS NULL))
);
CREATE TABLE DANH_GIA (
 ma_doc_gia VARCHAR(10) NOT NULL,
 ma_tai_lieu VARCHAR(10) NOT NULL,
 so_sao TINYINT NOT NULL,
 binh_luan VARCHAR(MAX) NULL,
 ngay_danh_gia DATE NOT NULL,
 trang_thai_hien_thi VARCHAR(20) NOT NULL DEFAULT 'hien',
 PRIMARY KEY(ma_doc_gia,ma_tai_lieu),
 CONSTRAINT chk_d_dg_star CHECK(so_sao BETWEEN 1 AND 5),
 CONSTRAINT chk_d_dg_state CHECK(trang_thai_hien_thi IN ('hien','an'))
);

CREATE UNIQUE INDEX uq_d_dt_active ON DAT_TRUOC(ma_doc_gia,ma_tai_lieu) WHERE trang_thai IN ('dang_cho','san_sang_nhan');
CREATE UNIQUE INDEX uq_d_dt_copy ON DAT_TRUOC(ma_tai_lieu_giu_cho,so_thu_tu_giu_cho) WHERE trang_thai='san_sang_nhan';
GO
