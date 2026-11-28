-- =====================================================================
-- LibMS | schema/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: CREATE TABLE cho PHIEU_MUON và CHI_TIET_PHIEU_MUON (SQL Server).
--
-- Quy tắc: chỉ người phụ trách sửa file này. Không khai báo khóa ngoại ở đây
-- (tách sang fk/C_muon_tra.sql). Giá trị liệt kê viết không dấu, gạch dưới.
-- =====================================================================

USE libms;
GO

-- 1. PHIEU_MUON
CREATE TABLE PHIEU_MUON (
    ma_phieu_muon   VARCHAR(10)     NOT NULL,
    ngay_muon       DATE            NOT NULL,
    ghi_chu         VARCHAR(255)    NULL,
    ma_doc_gia      VARCHAR(10)     NOT NULL,
    ma_nv_xu_ly     VARCHAR(10)     NOT NULL,

    CONSTRAINT pk_phieu_muon PRIMARY KEY (ma_phieu_muon),
    CONSTRAINT chk_phieu_muon_nv_khac_doc_gia   -- BR34: nhân viên không lập phiếu mượn cho chính mình
        CHECK (ma_nv_xu_ly <> ma_doc_gia)
);
GO

-- 2. CHI_TIET_PHIEU_MUON
CREATE TABLE CHI_TIET_PHIEU_MUON (
    ma_phieu_muon       VARCHAR(10)     NOT NULL,
    stt                 SMALLINT        NOT NULL,
    han_tra             DATE            NOT NULL,
    ngay_tra_thuc_te    DATE            NULL,
    so_lan_gia_han      SMALLINT        NOT NULL
        CONSTRAINT df_ctpm_so_lan_gia_han DEFAULT 0,
    tinh_trang_khi_tra  VARCHAR(20)     NULL,
    ma_tai_lieu         VARCHAR(10)     NOT NULL,
    so_thu_tu_ban_sao   SMALLINT        NOT NULL,
    ma_nv_nhan_tra      VARCHAR(10)     NULL,

    CONSTRAINT pk_chi_tiet_phieu_muon PRIMARY KEY (ma_phieu_muon, stt),
    CONSTRAINT uq_ctpm_ban_sao UNIQUE (ma_phieu_muon, ma_tai_lieu, so_thu_tu_ban_sao),
    CONSTRAINT chk_ctpm_stt CHECK (stt >= 1),
    CONSTRAINT chk_ctpm_so_thu_tu_ban_sao CHECK (so_thu_tu_ban_sao >= 1),
    CONSTRAINT chk_ctpm_so_lan_gia_han CHECK (so_lan_gia_han >= 0),
    CONSTRAINT chk_ctpm_tinh_trang_khi_tra
        CHECK (tinh_trang_khi_tra IN ('binh_thuong', 'hu_hong', 'mat') OR tinh_trang_khi_tra IS NULL),
    CONSTRAINT chk_ctpm_bo_ba_tra_sach CHECK (
        (ngay_tra_thuc_te IS NULL AND ma_nv_nhan_tra IS NULL AND tinh_trang_khi_tra IS NULL)
        OR
        (ngay_tra_thuc_te IS NOT NULL AND ma_nv_nhan_tra IS NOT NULL AND tinh_trang_khi_tra IS NOT NULL)
    )
);
GO
