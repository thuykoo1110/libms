
SET NOEXEC ON;
GO

-- ######################################################################
-- ##### NGUỒN: schema/A_nguoi_dung.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: schema/B_tai_lieu.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: schema/C_muon_tra.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: schema/D_dat_truoc_phat.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: schema/E_ca_truc_thong_ke.sql
-- ######################################################################

USE libms;
GO

-- CA_TRUC
CREATE TABLE CA_TRUC (
    ma_ca          VARCHAR(10)   NOT NULL,
    ten_ca         VARCHAR(20)   NOT NULL,
    ngay_truc      DATE          NOT NULL,
    gio_bat_dau    TIME          NOT NULL,
    gio_ket_thuc   TIME          NOT NULL,

    CONSTRAINT pk_ca_truc PRIMARY KEY (ma_ca),
    -- BR01
    CONSTRAINT uq_ca_truc_ten_ca_ngay_truc UNIQUE (ten_ca, ngay_truc)
);
GO

-- PHAN_CONG
CREATE TABLE PHAN_CONG (
    ma_nv        VARCHAR(10)    NOT NULL,
    ma_ca        VARCHAR(10)    NOT NULL,
    ma_khu_vuc   VARCHAR(10)    NOT NULL,
    ghi_chu      VARCHAR(255)   NULL,

    CONSTRAINT pk_phan_cong PRIMARY KEY (ma_nv, ma_ca, ma_khu_vuc)
);
GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
