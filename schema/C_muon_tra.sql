USE libms;
GO

-- PHIEU_MUON
CREATE TABLE PHIEU_MUON (
    ma_phieu_muon   VARCHAR(10)    NOT NULL,
    ngay_muon       DATE           NOT NULL,
    ghi_chu         VARCHAR(255)   NULL,
    ma_doc_gia      VARCHAR(10)    NOT NULL,
    ma_nv_xu_ly     VARCHAR(10)    NOT NULL,

    CONSTRAINT pk_phieu_muon PRIMARY KEY (ma_phieu_muon)
);
GO

-- CHI_TIET_PHIEU_MUON
CREATE TABLE CHI_TIET_PHIEU_MUON (
    ma_phieu_muon        VARCHAR(10)   NOT NULL,
    stt                  SMALLINT      NOT NULL,
    han_tra              DATE          NOT NULL,
    ngay_tra_thuc_te     DATE          NULL,
    so_lan_gia_han       SMALLINT      NOT NULL
        CONSTRAINT df_ctpm_so_lan_gia_han DEFAULT 0,
    tinh_trang_khi_tra   VARCHAR(20)   NULL,
    ma_tai_lieu          VARCHAR(10)   NOT NULL,
    so_thu_tu_ban_sao    SMALLINT      NOT NULL,
    ma_nv_nhan_tra       VARCHAR(10)   NULL,

    CONSTRAINT pk_chi_tiet_phieu_muon PRIMARY KEY (ma_phieu_muon, stt),
    CONSTRAINT uq_ctpm_ban_sao UNIQUE (ma_phieu_muon, ma_tai_lieu, so_thu_tu_ban_sao)
);
GO
