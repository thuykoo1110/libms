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
