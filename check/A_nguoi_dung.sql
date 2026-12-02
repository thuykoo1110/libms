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
    CHECK (   -- BR16, BR28
        ma_tham_so <> 'TY_LE_PHAT_MAT'
        OR ISNULL(TRY_CAST(gia_tri AS DECIMAL(12, 2)), 0) >= 100
    );

GO
