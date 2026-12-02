USE libms;
GO

-- TAI_LIEU
CREATE TABLE TAI_LIEU (
    ma_tai_lieu          VARCHAR(10),
    isbn                 VARCHAR(13),
    tieu_de              NVARCHAR(255)   NOT NULL,
    nam_xuat_ban         SMALLINT,
    lan_tai_ban          SMALLINT,
    so_trang             SMALLINT,
    ngon_ngu             NVARCHAR(30),
    loai_tai_lieu        NVARCHAR(20)    NOT NULL,
    trang_thai_phuc_vu   NVARCHAR(20)    NOT NULL DEFAULT 'đang phục vụ',
    gia_bia              DECIMAL(12,0),
    tom_tat              NVARCHAR(MAX),
    duong_dan_dien_tu    NVARCHAR(500),
    ma_nxb               VARCHAR(10),

    CONSTRAINT pk_tai_lieu PRIMARY KEY (ma_tai_lieu)
);

-- uq_tai_lieu_isbn
-- BR01: ISBN không trùng. Luận văn và sách cũ không có ISBN (NULL) nên chỉ xét các dòng có ISBN;
-- UNIQUE thường của SQL Server chỉ cho phép đúng 1 giá trị NULL.
CREATE UNIQUE INDEX uq_tai_lieu_isbn
    ON TAI_LIEU (isbn)
    WHERE isbn IS NOT NULL;

-- TAI_LIEU_TU_KHOA
CREATE TABLE TAI_LIEU_TU_KHOA (
    ma_tai_lieu   VARCHAR(10),
    tu_khoa       NVARCHAR(100),

    CONSTRAINT pk_tai_lieu_tu_khoa PRIMARY KEY (ma_tai_lieu, tu_khoa)
);

-- TAC_GIA
CREATE TABLE TAC_GIA (
    ma_tac_gia   VARCHAR(10),
    ho           NVARCHAR(50),
    ten_dem      NVARCHAR(50),
    ten          NVARCHAR(50)    NOT NULL,
    quoc_tich    NVARCHAR(30),
    nam_sinh     SMALLINT,
    tieu_su      NVARCHAR(MAX),

    CONSTRAINT pk_tac_gia PRIMARY KEY (ma_tac_gia)
);

-- VIET
CREATE TABLE VIET (
    ma_tac_gia       VARCHAR(10),
    ma_tai_lieu      VARCHAR(10),
    vai_tro          NVARCHAR(20)   NOT NULL,
    thu_tu_tac_gia   SMALLINT       NOT NULL,

    CONSTRAINT pk_viet PRIMARY KEY (ma_tac_gia, ma_tai_lieu),
    CONSTRAINT uq_viet_thu_tu UNIQUE (ma_tai_lieu, thu_tu_tac_gia)
);

-- NHA_XUAT_BAN
CREATE TABLE NHA_XUAT_BAN (
    ma_nxb       VARCHAR(10),
    ten_nxb      NVARCHAR(150)   NOT NULL,
    email        VARCHAR(100),
    so_nha       NVARCHAR(20),
    duong        NVARCHAR(100),
    phuong_xa    NVARCHAR(100),
    tinh_thanh   NVARCHAR(50),

    CONSTRAINT pk_nha_xuat_ban PRIMARY KEY (ma_nxb)
);

-- NXB_SDT
CREATE TABLE NXB_SDT (
    ma_nxb          VARCHAR(10),
    so_dien_thoai   VARCHAR(16),

    CONSTRAINT pk_nxb_sdt PRIMARY KEY (ma_nxb, so_dien_thoai)
);

-- THE_LOAI
CREATE TABLE THE_LOAI (
    ma_the_loai       VARCHAR(10),
    ten_the_loai      NVARCHAR(150)   NOT NULL,
    mo_ta             NVARCHAR(255),
    ma_the_loai_cha   VARCHAR(10),

    CONSTRAINT pk_the_loai PRIMARY KEY (ma_the_loai)
);

-- THUOC
CREATE TABLE THUOC (
    ma_tai_lieu   VARCHAR(10),
    ma_the_loai   VARCHAR(10),

    CONSTRAINT pk_thuoc PRIMARY KEY (ma_tai_lieu, ma_the_loai)
);

-- KHU_VUC
CREATE TABLE KHU_VUC (
    ma_khu_vuc     VARCHAR(10),
    ten_khu_vuc    NVARCHAR(150)   NOT NULL,
    tang           TINYINT,
    suc_chua       SMALLINT,
    loai_khu_vuc   NVARCHAR(20)    NOT NULL,

    CONSTRAINT pk_khu_vuc PRIMARY KEY (ma_khu_vuc)
);

-- BAN_SAO
CREATE TABLE BAN_SAO (
    ma_tai_lieu           VARCHAR(10),
    so_thu_tu_ban_sao     SMALLINT,
    tinh_trang            NVARCHAR(20)    NOT NULL,
    ngay_nhap             DATE,
    gia_mua               DECIMAL(12,0),
    vi_tri_ke             NVARCHAR(30),
    ma_khu_vuc            VARCHAR(10)     NOT NULL,
    ma_phieu_nhap_nguon   VARCHAR(10),
    stt_nhap_nguon        SMALLINT,

    CONSTRAINT pk_ban_sao PRIMARY KEY (ma_tai_lieu, so_thu_tu_ban_sao)
);

-- NHA_CUNG_CAP
CREATE TABLE NHA_CUNG_CAP (
    ma_ncc               VARCHAR(10),
    ten_ncc              NVARCHAR(150)   NOT NULL,
    ma_so_thue           VARCHAR(14)     NOT NULL,
    nguoi_lien_he        NVARCHAR(150),
    email                VARCHAR(100),
    so_nha               NVARCHAR(20),
    duong                NVARCHAR(100),
    phuong_xa            NVARCHAR(100),
    tinh_thanh           NVARCHAR(50),
    trang_thai_hop_tac   NVARCHAR(20),

    CONSTRAINT pk_nha_cung_cap PRIMARY KEY (ma_ncc),
    CONSTRAINT uq_ncc_mst UNIQUE (ma_so_thue)
);

-- NCC_SDT
CREATE TABLE NCC_SDT (
    ma_ncc          VARCHAR(10),
    so_dien_thoai   VARCHAR(16),

    CONSTRAINT pk_ncc_sdt PRIMARY KEY (ma_ncc, so_dien_thoai)
);

-- PHIEU_NHAP
CREATE TABLE PHIEU_NHAP (
    ma_phieu_nhap    VARCHAR(10),
    ngay_nhap        DATE            NOT NULL,
    hinh_thuc_nhap   NVARCHAR(20)    NOT NULL DEFAULT 'mua',
    ghi_chu          NVARCHAR(255),
    ma_ncc           VARCHAR(10)     NULL,
    ma_nv_lap        VARCHAR(10)     NOT NULL,

    CONSTRAINT pk_phieu_nhap PRIMARY KEY (ma_phieu_nhap)
);

-- CHI_TIET_PHIEU_NHAP
CREATE TABLE CHI_TIET_PHIEU_NHAP (
    ma_phieu_nhap   VARCHAR(10),
    stt             SMALLINT,
    so_luong        SMALLINT        NOT NULL,
    don_gia         DECIMAL(12,0)   NOT NULL,
    ma_tai_lieu     VARCHAR(10)     NOT NULL,

    CONSTRAINT pk_ct_phieu_nhap PRIMARY KEY (ma_phieu_nhap, stt)
);

GO
