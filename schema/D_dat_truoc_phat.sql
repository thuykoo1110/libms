USE libms;
GO
-- DAT_TRUOC
CREATE TABLE DAT_TRUOC (
    ma_dat_truoc          VARCHAR(10)   PRIMARY KEY,
    ngay_dat              DATETIME      NOT NULL,
    trang_thai            VARCHAR(20)   NOT NULL DEFAULT 'đang chờ',
    han_nhan              DATETIME      NULL,
    ma_doc_gia            VARCHAR(10)   NOT NULL,
    ma_tai_lieu           VARCHAR(10)   NOT NULL,
    ma_tai_lieu_giu_cho   VARCHAR(10)   NULL,
    so_thu_tu_giu_cho     SMALLINT      NULL
);

-- PHIEU_PHAT
CREATE TABLE PHIEU_PHAT (
    ma_phieu_phat     VARCHAR(10)     PRIMARY KEY,
    loai_phat         VARCHAR(20)     NOT NULL,
    so_tien           DECIMAL(12,0)   NOT NULL,
    ngay_lap          DATE            NOT NULL,
    trang_thai        VARCHAR(20)     NOT NULL DEFAULT 'chưa thu',
    ngay_thu          DATE            NULL,
    phuong_thuc_thu   VARCHAR(20)     NULL,
    ma_phieu_muon     VARCHAR(10)     NOT NULL,
    stt_chi_tiet      SMALLINT        NOT NULL,
    ma_nv_thu         VARCHAR(10)     NULL,
    ly_do_huy         VARCHAR(255)    NULL,   -- S2: có trong phân công, chưa có ở từ điển gốc

    CONSTRAINT uq_d_pp_type UNIQUE (ma_phieu_muon, stt_chi_tiet, loai_phat)
);

-- DANH_GIA
CREATE TABLE DANH_GIA (
    ma_doc_gia            VARCHAR(10)    NOT NULL,
    ma_tai_lieu           VARCHAR(10)    NOT NULL,
    so_sao                TINYINT        NOT NULL,
    binh_luan             VARCHAR(MAX)   NULL,
    ngay_danh_gia         DATE           NOT NULL,
    trang_thai_hien_thi   VARCHAR(20)    NOT NULL DEFAULT 'hiện',

    PRIMARY KEY (ma_doc_gia, ma_tai_lieu)
);

-- uq_d_dt_active
CREATE UNIQUE INDEX uq_d_dt_active
    ON DAT_TRUOC (ma_doc_gia, ma_tai_lieu)
    WHERE trang_thai IN ('đang chờ', 'sẵn sàng nhận');

-- uq_d_dt_copy
CREATE UNIQUE INDEX uq_d_dt_copy
    ON DAT_TRUOC (ma_tai_lieu_giu_cho, so_thu_tu_giu_cho)
    WHERE trang_thai = 'sẵn sàng nhận';
GO
