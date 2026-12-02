USE libms;
GO

-- NGUOI_DUNG
CREATE TABLE NGUOI_DUNG (
    ma_nguoi_dung          VARCHAR(10)    NOT NULL,
    ho                     VARCHAR(50)    NOT NULL,
    ten_dem                VARCHAR(50)    NULL,
    ten                    VARCHAR(50)    NOT NULL,
    gioi_tinh              VARCHAR(20)    NULL,
    ngay_sinh              DATE           NULL,
    email                  VARCHAR(100)   NOT NULL,
    ten_dang_nhap          VARCHAR(50)    NOT NULL,
    mat_khau_ma_hoa        VARCHAR(255)   NOT NULL,
    trang_thai_tai_khoan   VARCHAR(20)    NOT NULL
        CONSTRAINT df_nguoi_dung_trang_thai DEFAULT 'hoạt động',

    CONSTRAINT pk_ma_nguoi_dung PRIMARY KEY (ma_nguoi_dung),
    CONSTRAINT uq_nguoi_dung_email UNIQUE (email),                   -- BR01
    CONSTRAINT uq_nguoi_dung_ten_dang_nhap UNIQUE (ten_dang_nhap)   -- BR01
);

-- NGUOI_DUNG_SDT
CREATE TABLE NGUOI_DUNG_SDT (
    ma_nguoi_dung   VARCHAR(10)   NOT NULL,   -- D_MA_ND
    so_dien_thoai   VARCHAR(16)   NOT NULL,   -- D_SDT

    CONSTRAINT pk_nguoi_dung_sdt PRIMARY KEY (ma_nguoi_dung, so_dien_thoai)
);

-- DIA_CHI_LIEN_HE
CREATE TABLE DIA_CHI_LIEN_HE (
    ma_nguoi_dung   VARCHAR(10)    NOT NULL,   -- D_MA_ND
    loai_dia_chi    VARCHAR(20)    NOT NULL,   -- D_TRANG_THAI (LOAI_DIA_CHI)
    so_nha          VARCHAR(20)    NOT NULL,   -- D_SO_NHA
    duong           VARCHAR(100)   NOT NULL,   -- D_DUONG
    phuong_xa       VARCHAR(100)   NOT NULL,   -- D_PHUONG_XA
    tinh_thanh      VARCHAR(50)    NOT NULL,   -- D_TINH_THANH

    CONSTRAINT pk_dia_chi_lien_he
        PRIMARY KEY (ma_nguoi_dung, loai_dia_chi, so_nha, duong, phuong_xa, tinh_thanh)
);

-- DOC_GIA
CREATE TABLE DOC_GIA (
    ma_nguoi_dung   VARCHAR(10)   NOT NULL,   -- D_MA_ND
    ngay_dang_ky    DATE          NOT NULL,   -- D_NGAY

    CONSTRAINT pk_doc_gia PRIMARY KEY (ma_nguoi_dung)
);

-- SINH_VIEN
CREATE TABLE SINH_VIEN (
    ma_nguoi_dung   VARCHAR(10)    NOT NULL,   -- D_MA_ND
    mssv            VARCHAR(20)    NOT NULL,   -- D_MA_NGHIEP_VU
    khoa            VARCHAR(150)   NULL,       -- D_TEN
    lop             VARCHAR(30)    NULL,       -- D_CHUOI_NGAN
    nien_khoa       VARCHAR(30)    NULL,       -- D_CHUOI_NGAN

    CONSTRAINT pk_sinh_vien PRIMARY KEY (ma_nguoi_dung),
    CONSTRAINT uq_sinh_vien_mssv UNIQUE (mssv)   -- BR01
);

-- GIANG_VIEN
CREATE TABLE GIANG_VIEN (
    ma_nguoi_dung   VARCHAR(10)    NOT NULL,   -- D_MA_ND
    ma_giang_vien   VARCHAR(20)    NOT NULL,   -- D_MA_NGHIEP_VU
    bo_mon          VARCHAR(150)   NULL,       -- D_TEN
    hoc_vi          VARCHAR(20)    NULL,       -- D_TRANG_THAI (HOC_VI)

    CONSTRAINT pk_giang_vien PRIMARY KEY (ma_nguoi_dung),
    CONSTRAINT uq_giang_vien_ma_giang_vien UNIQUE (ma_giang_vien)   -- BR01
);

-- NHAN_VIEN_KHAC
CREATE TABLE NHAN_VIEN_KHAC (
    ma_nguoi_dung       VARCHAR(10)    NOT NULL,   -- D_MA_ND
    ma_nhan_vien_khac   VARCHAR(20)    NOT NULL,   -- D_MA_NGHIEP_VU
    don_vi_cong_tac     VARCHAR(150)   NULL,       -- D_TEN

    CONSTRAINT pk_nhan_vien_khac PRIMARY KEY (ma_nguoi_dung),
    CONSTRAINT uq_nhan_vien_khac_ma_nhan_vien_khac UNIQUE (ma_nhan_vien_khac)   -- BR01
);

-- NHAN_VIEN
CREATE TABLE NHAN_VIEN (
    ma_nguoi_dung         VARCHAR(10)     NOT NULL,   -- D_MA_ND
    ma_nhan_vien          VARCHAR(20)     NOT NULL,   -- D_MA_NGHIEP_VU
    ngay_vao_lam          DATE            NOT NULL,   -- D_NGAY
    chuc_vu               VARCHAR(30)     NOT NULL,   -- D_TRANG_THAI (CHUC_VU)
    luong_co_ban          DECIMAL(12,0)   NULL,       -- D_TIEN
    trang_thai_lam_viec   VARCHAR(20)     NOT NULL    -- D_TRANG_THAI (TT_LAM_VIEC)
        CONSTRAINT df_nhan_vien_trang_thai DEFAULT 'đang làm',
    ma_nguoi_quan_ly      VARCHAR(10)     NULL,       -- D_MA_ND

    CONSTRAINT pk_nhan_vien PRIMARY KEY (ma_nguoi_dung),
    CONSTRAINT uq_nhan_vien_ma_nhan_vien UNIQUE (ma_nhan_vien)   -- BR01
);

-- THE_THU_VIEN
CREATE TABLE THE_THU_VIEN (
    so_the         VARCHAR(20)   NOT NULL,   -- D_MA_NGHIEP_VU
    ngay_cap       DATE          NOT NULL,   -- D_NGAY
    ngay_het_han   DATE          NOT NULL,   -- D_NGAY
    trang_thai     VARCHAR(20)   NOT NULL,   -- D_TRANG_THAI (TT_THE)
    ma_doc_gia     VARCHAR(10)   NOT NULL,   -- D_MA_ND

    CONSTRAINT pk_the_thu_vien PRIMARY KEY (so_the),
    CONSTRAINT uq_the_thu_vien_ma_doc_gia UNIQUE (ma_doc_gia)
);

-- THAM_SO_HE_THONG
CREATE TABLE THAM_SO_HE_THONG (
    ma_tham_so        VARCHAR(30)    NOT NULL,   -- D_MA_THAM_SO
    pham_vi_ap_dung   VARCHAR(20)    NOT NULL,   -- D_TRANG_THAI (PHAM_VI)
    gia_tri           VARCHAR(20)    NOT NULL,   -- D_GIA_TRI_TS
    don_vi            VARCHAR(30)    NULL,       -- D_CHUOI_NGAN
    mo_ta             VARCHAR(255)   NULL,       -- D_GHI_CHU

    CONSTRAINT pk_tham_so_he_thong PRIMARY KEY (ma_tham_so, pham_vi_ap_dung)
);
GO
