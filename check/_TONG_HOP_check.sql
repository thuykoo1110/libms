SET NOEXEC ON;
GO



-- ######################################################################
-- ##### NGUỒN: check/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO

-- NGUOI_DUNG
ALTER TABLE NGUOI_DUNG
    ADD CONSTRAINT chk_nguoi_dung_gioi_tinh
    CHECK (gioi_tinh IN ('nam', 'nữ'));

ALTER TABLE NGUOI_DUNG
    ADD CONSTRAINT chk_nguoi_dung_trang_thai_tai_khoan
    CHECK (trang_thai_tai_khoan IN ('hoạt động', 'khóa'));

ALTER TABLE NGUOI_DUNG
    ADD CONSTRAINT chk_nguoi_dung_ngay_sinh   -- BR02
    CHECK (ngay_sinh < CAST(GETDATE() AS DATE));

-- NGUOI_DUNG_SDT
ALTER TABLE NGUOI_DUNG_SDT
    ADD CONSTRAINT chk_nguoi_dung_sdt_dinh_dang
    CHECK (
        (
            so_dien_thoai NOT LIKE '%[^0-9]%'
            AND LEN(so_dien_thoai) BETWEEN 8 AND 15
        )
        OR
        (
            so_dien_thoai LIKE '+%'   -- ví dụ: +84...
            AND SUBSTRING(so_dien_thoai, 2, 16) NOT LIKE '%[^0-9]%'
            AND LEN(so_dien_thoai) BETWEEN 9 AND 16
        )
    );

-- DIA_CHI_LIEN_HE
ALTER TABLE DIA_CHI_LIEN_HE
    ADD CONSTRAINT chk_dia_chi_lien_he_local
    CHECK (loai_dia_chi IN ('thường trú', 'tạm trú'));

-- GIANG_VIEN
ALTER TABLE GIANG_VIEN
    ADD CONSTRAINT chk_giang_vien_hoc_vi
    CHECK (hoc_vi IN ('cử nhân', 'kỹ sư', 'thạc sĩ', 'tiến sĩ'));

-- NHAN_VIEN
ALTER TABLE NHAN_VIEN
    ADD CONSTRAINT chk_nhan_vien_chuc_vu
    CHECK (chuc_vu IN ('cán bộ thư viện', 'quản trị viên'));

ALTER TABLE NHAN_VIEN
    ADD CONSTRAINT chk_nhan_vien_trang_thai_lam_viec
    CHECK (trang_thai_lam_viec IN ('đang làm', 'nghỉ việc'));

ALTER TABLE NHAN_VIEN
    ADD CONSTRAINT chk_nhan_vien_luong_khong_am
    CHECK (luong_co_ban >= 0);

ALTER TABLE NHAN_VIEN
    ADD CONSTRAINT chk_nhan_vien_khong_tu_quan_ly   -- BR22
    CHECK (ma_nguoi_quan_ly <> ma_nguoi_dung);

-- THE_THU_VIEN
ALTER TABLE THE_THU_VIEN
    ADD CONSTRAINT chk_the_thu_vien_trang_thai
    CHECK (trang_thai IN ('hoạt động', 'khóa', 'báo mất'));

ALTER TABLE THE_THU_VIEN
    ADD CONSTRAINT chk_the_thu_vien_het_han_sau_cap   -- BR03
    CHECK (ngay_cap < ngay_het_han);

-- THAM_SO_HE_THONG
ALTER TABLE THAM_SO_HE_THONG
    ADD CONSTRAINT chk_tham_so_pham_vi
    CHECK (pham_vi_ap_dung IN ('sinh viên', 'giảng viên', 'nhân viên khác',
        'ca sáng', 'ca chiều', 'ca tối', 'tất cả'));

ALTER TABLE THAM_SO_HE_THONG
    ADD CONSTRAINT chk_tham_so_dinh_dang
    CHECK (
        (
            LEN(gia_tri) > 0
            AND gia_tri NOT LIKE '%[^0-9.]%'
            AND gia_tri NOT LIKE '%.%.%'
            AND gia_tri NOT LIKE '.%'
            AND gia_tri NOT LIKE '%.'
        )
        OR gia_tri LIKE '[0-9][0-9]:[0-9][0-9]'
        OR gia_tri LIKE '[0-9][0-9]:[0-9][0-9]:[0-9][0-9]'
    );

ALTER TABLE THAM_SO_HE_THONG
    ADD CONSTRAINT chk_tham_so_ty_le_phat_mat
    CHECK (  
        ma_tham_so <> 'TY_LE_PHAT_MAT'
        OR ISNULL(TRY_CAST(gia_tri AS DECIMAL(12, 2)), 0) >= 100
    );

GO
GO

-- ######################################################################
-- ##### NGUỒN: check/B_tai_lieu.sql
-- ######################################################################

USE libms;
GO

-- TAI_LIEU
ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_nam_xb
    CHECK (nam_xuat_ban IS NULL OR (nam_xuat_ban >= 1000 AND nam_xuat_ban <= YEAR(GETDATE())));

ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_lan_tai_ban
    CHECK (lan_tai_ban >= 1);

ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_so_trang
    CHECK (so_trang >= 1);

ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_loai
    CHECK (loai_tai_lieu IN ('sách in', 'giáo trình', 'luận văn', 'e-book'));

ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_trang_thai
    CHECK (trang_thai_phuc_vu IN ('đang phục vụ', 'ngừng phục vụ'));

ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_gia_bia
    CHECK (gia_bia >= 0);

-- e-book bắt buộc có đường dẫn điện tử
ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_ebook_url
    CHECK (loai_tai_lieu <> 'e-book' OR duong_dan_dien_tu IS NOT NULL);

ALTER TABLE TAI_LIEU
    ADD CONSTRAINT chk_tai_lieu_nxb
    CHECK (loai_tai_lieu = 'luận văn' OR ma_nxb IS NOT NULL);

-- VIET
ALTER TABLE VIET
    ADD CONSTRAINT chk_viet_vai_tro
    CHECK (vai_tro IN ('tác giả chính', 'đồng tác giả', 'chủ biên', 'dịch giả'));

ALTER TABLE VIET
    ADD CONSTRAINT chk_viet_thu_tu
    CHECK (thu_tu_tac_gia >= 1);

-- THE_LOAI
ALTER TABLE THE_LOAI
    ADD CONSTRAINT chk_the_loai_cha
    CHECK (ma_the_loai_cha <> ma_the_loai);

-- KHU_VUC
ALTER TABLE KHU_VUC
    ADD CONSTRAINT chk_khu_vuc_suc_chua
    CHECK (suc_chua >= 0);

ALTER TABLE KHU_VUC
    ADD CONSTRAINT chk_khu_vuc_loai
    CHECK (loai_khu_vuc IN ('đọc tại chỗ', 'mượn về', 'tham khảo', 'luận văn'));

-- BAN_SAO
ALTER TABLE BAN_SAO
    ADD CONSTRAINT chk_ban_sao_stt
    CHECK (so_thu_tu_ban_sao >= 1);

ALTER TABLE BAN_SAO
    ADD CONSTRAINT chk_ban_sao_tinh_trang
    CHECK (tinh_trang IN ('sẵn sàng', 'đang mượn', 'đang giữ chỗ', 'hư hỏng', 'mất', 'thanh lý'));

ALTER TABLE BAN_SAO
    ADD CONSTRAINT chk_ban_sao_gia_mua
    CHECK (gia_mua >= 0);

ALTER TABLE BAN_SAO
    ADD CONSTRAINT chk_ban_sao_stt_nguon
    CHECK (stt_nhap_nguon >= 1);

ALTER TABLE BAN_SAO
    ADD CONSTRAINT chk_ban_sao_nguon
    CHECK ((ma_phieu_nhap_nguon IS NULL AND stt_nhap_nguon IS NULL)
        OR (ma_phieu_nhap_nguon IS NOT NULL AND stt_nhap_nguon IS NOT NULL));

-- NHA_CUNG_CAP
ALTER TABLE NHA_CUNG_CAP
    ADD CONSTRAINT chk_ncc_trang_thai
    CHECK (trang_thai_hop_tac IN ('đang hợp tác', 'ngừng hợp tác'));

-- PHIEU_NHAP
ALTER TABLE PHIEU_NHAP
    ADD CONSTRAINT chk_phieu_nhap_hinh_thuc
    CHECK (hinh_thuc_nhap IN ('mua', 'biếu tặng', 'nộp lưu chiểu'));

ALTER TABLE PHIEU_NHAP
    ADD CONSTRAINT chk_phieu_nhap_ncc
    CHECK ((hinh_thuc_nhap = 'mua' AND ma_ncc IS NOT NULL)
    OR (hinh_thuc_nhap <> 'mua' AND ma_ncc IS NULL));

-- CHI_TIET_PHIEU_NHAP
ALTER TABLE CHI_TIET_PHIEU_NHAP
    ADD CONSTRAINT chk_ctpn_stt
    CHECK (stt >= 1);

ALTER TABLE CHI_TIET_PHIEU_NHAP
    ADD CONSTRAINT chk_ctpn_so_luong
    CHECK (so_luong > 0);

ALTER TABLE CHI_TIET_PHIEU_NHAP
    ADD CONSTRAINT chk_ctpn_don_gia
    CHECK (don_gia >= 0);

GO
GO

-- ######################################################################
-- ##### NGUỒN: check/C_muon_tra.sql
-- ######################################################################

USE libms;
GO

-- PHIEU_MUON
ALTER TABLE PHIEU_MUON
    ADD CONSTRAINT chk_phieu_muon_nv_khac_doc_gia   -- BR34: nhân viên không lập phiếu mượn cho chính mình
    CHECK (ma_nv_xu_ly <> ma_doc_gia);

-- CHI_TIET_PHIEU_MUON
ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT chk_ctpm_stt
    CHECK (stt >= 1);

ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT chk_ctpm_so_thu_tu_ban_sao
    CHECK (so_thu_tu_ban_sao >= 1);

ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT chk_ctpm_so_lan_gia_han
    CHECK (so_lan_gia_han >= 0);

ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT chk_ctpm_tinh_trang_khi_tra
    CHECK (tinh_trang_khi_tra IN ('bình thường', 'hư hỏng', 'mất') OR tinh_trang_khi_tra IS NULL);

ALTER TABLE CHI_TIET_PHIEU_MUON
    ADD CONSTRAINT chk_ctpm_bo_ba_tra_sach
    CHECK (
        (ngay_tra_thuc_te IS NULL AND ma_nv_nhan_tra IS NULL AND tinh_trang_khi_tra IS NULL)
        OR
        (ngay_tra_thuc_te IS NOT NULL AND ma_nv_nhan_tra IS NOT NULL AND tinh_trang_khi_tra IS NOT NULL)
    );

GO
GO

-- ######################################################################
-- ##### NGUỒN: check/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO

-- DAT_TRUOC
ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_state
    CHECK (trang_thai IN ('đang chờ', 'sẵn sàng nhận', 'đã nhận', 'đã hủy', 'hết hạn'));

ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_date
    CHECK (han_nhan IS NULL OR han_nhan >= ngay_dat);

ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_pair
    CHECK ((ma_tai_lieu_giu_cho IS NULL AND so_thu_tu_giu_cho IS NULL)
        OR (ma_tai_lieu_giu_cho IS NOT NULL AND so_thu_tu_giu_cho IS NOT NULL));

ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_title
    CHECK (ma_tai_lieu_giu_cho IS NULL OR ma_tai_lieu_giu_cho = ma_tai_lieu);

ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_stt
    CHECK (so_thu_tu_giu_cho IS NULL OR so_thu_tu_giu_cho >= 1);

ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_ready
    CHECK (trang_thai <> 'sẵn sàng nhận' OR
        (han_nhan IS NOT NULL AND ma_tai_lieu_giu_cho IS NOT NULL AND so_thu_tu_giu_cho IS NOT NULL));

ALTER TABLE DAT_TRUOC
    ADD CONSTRAINT chk_d_dt_wait
    CHECK (trang_thai <> 'đang chờ' OR
        (han_nhan IS NULL AND ma_tai_lieu_giu_cho IS NULL AND so_thu_tu_giu_cho IS NULL));

-- PHIEU_PHAT
ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_type
    CHECK (loai_phat IN ('quá hạn', 'hư hỏng', 'mất'));

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_money
    CHECK (so_tien >= 0);

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_stt
    CHECK (stt_chi_tiet >= 1);

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_state
    CHECK (trang_thai IN ('chưa thu', 'đã thu', 'đã hủy'));

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_method
    CHECK (phuong_thuc_thu IS NULL OR phuong_thuc_thu IN ('tiền mặt', 'chuyển khoản'));

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_date
    CHECK (ngay_thu IS NULL OR ngay_thu >= ngay_lap);

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_payment
    CHECK (
        (trang_thai = 'đã thu' AND ngay_thu IS NOT NULL AND phuong_thuc_thu IS NOT NULL
            AND ma_nv_thu IS NOT NULL)
        OR (trang_thai IN ('chưa thu', 'đã hủy') AND ngay_thu IS NULL AND phuong_thuc_thu IS NULL
            AND ma_nv_thu IS NULL));

ALTER TABLE PHIEU_PHAT
    ADD CONSTRAINT chk_d_pp_cancel
    CHECK (
        (trang_thai = 'đã hủy' AND ly_do_huy IS NOT NULL AND LEN(TRIM(ly_do_huy)) > 0)
        OR (trang_thai <> 'đã hủy' AND ly_do_huy IS NULL));

-- DANH_GIA
ALTER TABLE DANH_GIA
    ADD CONSTRAINT chk_d_dg_star
    CHECK (so_sao BETWEEN 1 AND 5);

ALTER TABLE DANH_GIA
    ADD CONSTRAINT chk_d_dg_state
    CHECK (trang_thai_hien_thi IN ('hiện', 'ẩn'));

GO
GO

-- ######################################################################
-- ##### NGUỒN: check/E_ca_truc_thong_ke.sql
-- ######################################################################

USE libms;
GO

-- CA_TRUC
ALTER TABLE CA_TRUC
    ADD CONSTRAINT chk_ca_truc_ten_ca
    CHECK (ten_ca IN ('sáng', 'chiều', 'tối'));

ALTER TABLE CA_TRUC
    ADD CONSTRAINT chk_ca_truc_gio
    CHECK (gio_ket_thuc > gio_bat_dau);

GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
