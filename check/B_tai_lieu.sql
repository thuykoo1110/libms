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
