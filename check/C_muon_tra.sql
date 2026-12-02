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
