
-- LIBMS - DEMO TONG HOP PHAN CONG CUA LE QUOC LINH
--  Pham vi:
--    2.1  : demo sp_them_tham_so, sp_cap_nhat_tham_so, sp_xoa_tham_so
--    2.3b : sp_het_han_giu_cho
--    3.2.2: M05 - cac truy van doi chieu du lieu cho demo giao dien
--    4.5  : sp_phan_cong

USE libms;
GO

/* 00. KIEM TRA CAC DOI TUONG VA DU LIEU CAN THIET */
SELECT DB_NAME() AS database_dang_chon;
SELECT x.ten,
       CASE WHEN OBJECT_ID('dbo.' + x.ten) IS NULL THEN N'THIẾU' ELSE N'ĐÃ CÓ' END AS trang_thai
FROM (VALUES
 ('sp_them_tham_so'),('sp_cap_nhat_tham_so'),('sp_xoa_tham_so'),
 ('sp_het_han_giu_cho'),('sp_phan_cong'),('sp_lap_phieu_muon'),
 ('sp_ghi_nhan_tra'),('sp_gia_han'),('sp_bao_mat_hu_hong'),('sp_tim_lai_ban_sao')
) x(ten);

SELECT nv.ma_nguoi_dung, nv.chuc_vu, nv.trang_thai_lam_viec, nd.trang_thai_tai_khoan
FROM dbo.NHAN_VIEN nv
JOIN dbo.NGUOI_DUNG nd ON nd.ma_nguoi_dung = nv.ma_nguoi_dung
WHERE nv.ma_nguoi_dung IN ('ND001','ND003','ND010')
ORDER BY nv.ma_nguoi_dung;
GO

/*=====================================================================
  01. MUC 2.1.1 - INSERT: dbo.sp_them_tham_so
  ND001: quan tri vien hop le; ND003: khong phai quan tri vien.
=====================================================================*/
-- Du lieu nen: tham so co san va cap khoa da ton tai.
SELECT * FROM dbo.THAM_SO_HE_THONG
WHERE (ma_tham_so='SO_CUON_TOI_DA' AND pham_vi_ap_dung=N'sinh viên')
   OR (ma_tham_so='TY_LE_PHAT_MAT' AND pham_vi_ap_dung=N'tất cả');

-- 1.1 BR21: nguoi thuc hien khong co quyen quan tri.
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'DEMO_LINH_INSERT', N'tất cả', '10', 'ND003';
END TRY BEGIN CATCH
    SELECT N'INSERT - BR21' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 1.2 Ma tham so rong.
BEGIN TRY
    EXEC dbo.sp_them_tham_so '', N'tất cả', '10', 'ND001';
END TRY BEGIN CATCH
    SELECT N'INSERT - ma tham so rong' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 1.3 Pham vi khong nam trong danh muc cho phep.
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'DEMO_LINH_INSERT', 'pham vi sai', '10', 'ND001';
END TRY BEGIN CATCH
    SELECT N'INSERT - pham vi sai' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 1.4 Gia tri rong.
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'DEMO_LINH_INSERT', N'tất cả', '', 'ND001';
END TRY BEGIN CATCH
    SELECT N'INSERT - gia tri rong' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 1.5 TY_LE_PHAT_MAT nho hon 100% (BR16/BR28).
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'TY_LE_PHAT_MAT', N'tất cả', '50', 'ND001';
END TRY BEGIN CATCH
    SELECT N'INSERT - ty le phat mat < 100' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 1.6 Cap ma + pham vi da ton tai.
BEGIN TRY
    EXEC dbo.sp_them_tham_so 'SO_CUON_TOI_DA', N'sinh viên', '10', 'ND001';
END TRY BEGIN CATCH
    SELECT N'INSERT - trung khoa' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 1.7 Thanh cong: them tham so tam trong transaction, xem ket qua roi rollback.
BEGIN TRANSACTION;
DELETE FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='DEMO_LINH_INSERT' AND pham_vi_ap_dung=N'tất cả';
SELECT N'TRUOC INSERT' AS moc_kiem_tra, * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='DEMO_LINH_INSERT' AND pham_vi_ap_dung=N'tất cả';
EXEC dbo.sp_them_tham_so
    @ma_tham_so='DEMO_LINH_INSERT', @pham_vi_ap_dung=N'tất cả',
    @gia_tri='10', @ma_nv_thuc_hien='ND001',
    @don_vi=N'đơn vị', @mo_ta=N'Tham so demo INSERT cua Linh';
SELECT N'SAU INSERT' AS moc_kiem_tra, * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='DEMO_LINH_INSERT' AND pham_vi_ap_dung=N'tất cả';
ROLLBACK TRANSACTION;
GO

/*=====================================================================
  01B. MUC 2.1.2 - UPDATE: dbo.sp_cap_nhat_tham_so
=====================================================================*/
SELECT * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='SO_CUON_TOI_DA' AND pham_vi_ap_dung=N'sinh viên';
-- 2.1 BR21: ND003 khong phai quan tri vien.
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'SO_CUON_TOI_DA', N'sinh viên', '6', 'ND003';
END TRY BEGIN CATCH
    SELECT N'UPDATE - BR21' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 2.2 Gia tri khong phai so.
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'SO_CUON_TOI_DA', N'sinh viên', 'abc', 'ND001';
END TRY BEGIN CATCH
    SELECT N'UPDATE - gia tri khong hop le' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 2.3 Ma tham so khong ton tai (gia tri va pham vi hop le de toi buoc kiem tra ton tai).
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'DEMO_KHONG_TON_TAI', N'tất cả', '10', 'ND001';
END TRY BEGIN CATCH
    SELECT N'UPDATE - khong tim thay tham so' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 2.4 Pham vi khong hop le.
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'SO_CUON_TOI_DA', 'pham vi sai', '10', 'ND001';
END TRY BEGIN CATCH
    SELECT N'UPDATE - pham vi sai' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 2.5 TY_LE_PHAT_MAT nho hon 100%.
BEGIN TRY
    EXEC dbo.sp_cap_nhat_tham_so 'TY_LE_PHAT_MAT', N'tất cả', '50', 'ND001';
END TRY BEGIN CATCH
    SELECT N'UPDATE - ty le phat mat < 100' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 2.6 Thanh cong: cap nhat gia tri tam, doi chieu gia tri cu/moi, rollback.
BEGIN TRANSACTION;
SELECT N'TRUOC UPDATE' AS moc_kiem_tra, * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='SO_CUON_TOI_DA' AND pham_vi_ap_dung=N'sinh viên';
EXEC dbo.sp_cap_nhat_tham_so
    @ma_tham_so='SO_CUON_TOI_DA', @pham_vi_ap_dung=N'sinh viên',
    @gia_tri='6', @ma_nv_thuc_hien='ND001';
SELECT N'SAU UPDATE' AS moc_kiem_tra, * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='SO_CUON_TOI_DA' AND pham_vi_ap_dung=N'sinh viên';
ROLLBACK TRANSACTION;
GO

/*=====================================================================
  01C. MUC 2.1.3 - DELETE: dbo.sp_xoa_tham_so
=====================================================================*/
-- 3.1 BR21: khong co quyen quan tri.
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so 'DEMO_LINH_XOA', N'tất cả', 'ND003';
END TRY BEGIN CATCH
    SELECT N'DELETE - BR21' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 3.2 Thieu ma tham so.
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so '', N'tất cả', 'ND001';
END TRY BEGIN CATCH
    SELECT N'DELETE - ma rong' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 3.3 Thieu pham vi.
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so 'DEMO_LINH_XOA', '', 'ND001';
END TRY BEGIN CATCH
    SELECT N'DELETE - pham vi rong' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 3.4 Tham so khong ton tai.
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so 'DEMO_KHONG_TON_TAI', N'tất cả', 'ND001';
END TRY BEGIN CATCH
    SELECT N'DELETE - khong tim thay' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 3.5 Khong duoc xoa tham so bat buoc (BR33).
BEGIN TRY
    EXEC dbo.sp_xoa_tham_so 'SO_CUON_TOI_DA', N'sinh viên', 'ND001';
END TRY BEGIN CATCH
    SELECT N'DELETE - BR33 tham so bat buoc' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 3.6 Thanh cong: tao tham so thu nghiem trong cung transaction, xoa, doi chieu, rollback.
BEGIN TRANSACTION;
EXEC dbo.sp_them_tham_so
    @ma_tham_so='DEMO_LINH_XOA', @pham_vi_ap_dung=N'tất cả',
    @gia_tri='10', @ma_nv_thuc_hien='ND001';
SELECT N'TRUOC DELETE' AS moc_kiem_tra, * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='DEMO_LINH_XOA' AND pham_vi_ap_dung=N'tất cả';
EXEC dbo.sp_xoa_tham_so 'DEMO_LINH_XOA', N'tất cả', 'ND001';
SELECT N'SAU DELETE - ket qua mong doi: 0 dong' AS moc_kiem_tra, * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='DEMO_LINH_XOA' AND pham_vi_ap_dung=N'tất cả';
ROLLBACK TRANSACTION;
GO

/*=====================================================================
  02. MUC 2.3.b - THU TUC 2: sp_het_han_giu_cho
  Du lieu mau trong bao cao: DT001, DT002, DT003, DT004, DT008, DT009, DT010;
  cac ban sao dang giu cho: TL001/3 va TL024/3.
=====================================================================*/
SELECT ma_dat_truoc, ma_doc_gia, ma_tai_lieu, ngay_dat, trang_thai,
       han_nhan, ma_tai_lieu_giu_cho, so_thu_tu_giu_cho
FROM dbo.DAT_TRUOC
WHERE ma_dat_truoc IN ('DT001','DT002','DT003','DT004','DT008','DT009','DT010')
ORDER BY ma_tai_lieu, ma_dat_truoc;
SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang
FROM dbo.BAN_SAO
WHERE (ma_tai_lieu='TL001' AND so_thu_tu_ban_sao=3)
   OR (ma_tai_lieu='TL024' AND so_thu_tu_ban_sao=3);
GO
-- 2.1 Truong hop loi: @ngay_xet NULL (BR14).
BEGIN TRY
    EXEC dbo.sp_het_han_giu_cho @ngay_xet=NULL;
END TRY BEGIN CATCH
    SELECT N'HET HAN GIU CHO - BR14' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 2.2 Thanh cong: ngay xet tuong lai de cac yeu cau dang san sang nhan da qua han.
-- Bao cao minh hoa ngay 2026-12-05; neu ngay han nhan cua du lieu mau thay doi,
-- hay xem SELECT phia tren va chon ngay xet lon hon han_nhan.
BEGIN TRANSACTION;

-- Kiểm tra các yêu cầu đang sẵn sàng nhận
SELECT *
FROM dbo.DAT_TRUOC
WHERE trang_thai = N'sẵn sàng nhận';

-- Tính ngày xét trước khi gọi stored procedure
DECLARE @ngay_xet_demo DATETIME = DATEADD(DAY, 4, GETDATE());

-- Thực hiện xét hết hạn
EXEC dbo.sp_het_han_giu_cho
    @ngay_xet = @ngay_xet_demo;

-- Kiểm tra các yêu cầu sau khi xử lý
SELECT *
FROM dbo.DAT_TRUOC
WHERE trang_thai IN (N'hết hạn', N'sẵn sàng nhận');

-- Hoàn tác toàn bộ thay đổi của demo
ROLLBACK TRANSACTION;
GO

/*=====================================================================
  03. PHAN 3.2.2 - M05 QUAY MUON TRA
  Day la cac cau SELECT de mo ta/doi chieu du lieu tren giao dien M05.
  Thao tac muon/tra/gia han/bao mat/tim lai thuc hien tren WEB M05.
=====================================================================*/
-- 3.1 Danh sach phieu muon cua doc gia mau ND012.
SELECT ma_phieu_muon, ngay_muon, ma_doc_gia, ma_nv_xu_ly
FROM dbo.PHIEU_MUON
WHERE ma_doc_gia='ND012'
ORDER BY ngay_muon DESC, ma_phieu_muon;
-- 3.2 Chi tiet muon: tinh trang, han tra, so lan gia han, ngay tra.
SELECT pm.ma_doc_gia, ct.ma_phieu_muon, ct.stt, ct.ma_tai_lieu,
       tl.tieu_de, ct.so_thu_tu_ban_sao, ct.han_tra, ct.ngay_tra_thuc_te,
       ct.so_lan_gia_han, ct.tinh_trang_khi_tra
FROM dbo.CHI_TIET_PHIEU_MUON ct
JOIN dbo.PHIEU_MUON pm ON pm.ma_phieu_muon=ct.ma_phieu_muon
JOIN dbo.TAI_LIEU tl ON tl.ma_tai_lieu=ct.ma_tai_lieu
WHERE pm.ma_doc_gia='ND012'
ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon, ct.stt;
-- 3.3 Hang doi dat truoc cho tai lieu TL001.
SELECT ma_dat_truoc, ma_doc_gia, ngay_dat, trang_thai, han_nhan
FROM dbo.DAT_TRUOC
WHERE ma_tai_lieu='TL001'
ORDER BY ngay_dat, ma_dat_truoc;
-- 3.4 Danh sach dong muon chua tra/quá han de loc tren M05.
SELECT pm.ma_doc_gia, ct.ma_phieu_muon, ct.stt, ct.ma_tai_lieu,
       tl.tieu_de, ct.so_thu_tu_ban_sao, ct.han_tra,
       dbo.fn_so_ngay_qua_han(ct.ma_phieu_muon, ct.stt) AS so_ngay_qua_han,
       CASE WHEN ct.ngay_tra_thuc_te IS NOT NULL THEN N'đã kết thúc'
            WHEN ct.han_tra < CAST(GETDATE() AS DATE) THEN N'quá hạn'
            ELSE N'đang mượn' END AS trang_thai_dong
FROM dbo.CHI_TIET_PHIEU_MUON ct
JOIN dbo.PHIEU_MUON pm ON pm.ma_phieu_muon=ct.ma_phieu_muon
JOIN dbo.TAI_LIEU tl ON tl.ma_tai_lieu=ct.ma_tai_lieu
WHERE ct.ngay_tra_thuc_te IS NULL
ORDER BY ct.han_tra, pm.ma_doc_gia;
-- 3.5 Cac thu tuc duoc M05 goi (de doi chieu trong Object Explorer).
SELECT p.name AS thu_tuc_M05
FROM sys.procedures p
WHERE p.name IN ('sp_lap_phieu_muon','sp_ghi_nhan_tra','sp_gia_han',
                 'sp_bao_mat_hu_hong','sp_tim_lai_ban_sao','sp_het_han_giu_cho')
ORDER BY p.name;
GO

/*=====================================================================
  04. PHAN THEM 4.5 - sp_phan_cong
  ND001: quan tri vien; ND003: can bo thu vien; ND010: nhan vien nghi viec.
=====================================================================*/
-- 4.1 Xem du lieu nen va tham so gioi han khu vuc moi ca.
SELECT ma_nguoi_dung, chuc_vu, trang_thai_lam_viec
FROM dbo.NHAN_VIEN WHERE ma_nguoi_dung IN ('ND001','ND003','ND010');
SELECT TOP (10) ma_ca, ten_ca, ngay_truc FROM dbo.CA_TRUC ORDER BY ngay_truc, ma_ca;
SELECT ma_khu_vuc, ten_khu_vuc FROM dbo.KHU_VUC ORDER BY ma_khu_vuc;
SELECT ma_nv, ma_ca, ma_khu_vuc, ghi_chu FROM dbo.PHAN_CONG ORDER BY ma_ca, ma_nv;
SELECT * FROM dbo.THAM_SO_HE_THONG
WHERE ma_tham_so='SO_KHU_VUC_TOI_DA_MOI_CA';
GO
-- 4.2 BR21: nguoi thuc hien ND003 khong phai quan tri vien.
BEGIN TRY
    DECLARE @kv_loi_1 VARCHAR(10);
    SELECT TOP (1) @kv_loi_1=ma_khu_vuc FROM dbo.KHU_VUC ORDER BY ma_khu_vuc;
    EXEC dbo.sp_phan_cong @nguoi_thuc_hien='ND003', @ma_nv='ND005',
         @ma_ca='CA0001', @ma_khu_vuc=@kv_loi_1, @ghi_chu='Demo BR21';
END TRY BEGIN CATCH
    SELECT N'PHAN CONG - BR21' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 4.3 Khong tim thay nhan vien.
BEGIN TRY
    DECLARE @ca_2 VARCHAR(10), @kv_2 VARCHAR(10);
    SELECT TOP (1) @ca_2=ma_ca FROM dbo.CA_TRUC ORDER BY ma_ca;
    SELECT TOP (1) @kv_2=ma_khu_vuc FROM dbo.KHU_VUC ORDER BY ma_khu_vuc;
    EXEC dbo.sp_phan_cong 'ND001','NV_KHONG_CO',@ca_2,@kv_2,'Demo nhan vien khong ton tai';
END TRY BEGIN CATCH
    SELECT N'PHAN CONG - nhan vien khong ton tai' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 4.4 Khong tim thay ca truc.
BEGIN TRY
    DECLARE @nv_4 VARCHAR(10), @kv_4 VARCHAR(10);
    SELECT TOP (1) @nv_4=ma_nguoi_dung FROM dbo.NHAN_VIEN WHERE ma_nguoi_dung NOT IN ('ND001') ORDER BY ma_nguoi_dung;
    SELECT TOP (1) @kv_4=ma_khu_vuc FROM dbo.KHU_VUC ORDER BY ma_khu_vuc;
    EXEC dbo.sp_phan_cong 'ND001',@nv_4,'CA_KHONG_CO',@kv_4,'Demo ca khong ton tai';
END TRY BEGIN CATCH
    SELECT N'PHAN CONG - ca khong ton tai' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 4.5 Khong tim thay khu vuc.
BEGIN TRY
    DECLARE @nv_5 VARCHAR(10), @ca_5 VARCHAR(10);
    SELECT TOP (1) @nv_5=ma_nguoi_dung FROM dbo.NHAN_VIEN WHERE ma_nguoi_dung NOT IN ('ND001') ORDER BY ma_nguoi_dung;
    SELECT TOP (1) @ca_5=ma_ca FROM dbo.CA_TRUC ORDER BY ma_ca;
    EXEC dbo.sp_phan_cong 'ND001',@nv_5,@ca_5,'KV_KHONG_CO','Demo khu vuc khong ton tai';
END TRY BEGIN CATCH
    SELECT N'PHAN CONG - khu vuc khong ton tai' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 4.6 Phan cong trung bo ba (nhan vien-ca-khu vuc da co).
BEGIN TRY
    DECLARE @nv_6 VARCHAR(10), @ca_6 VARCHAR(10), @kv_6 VARCHAR(10);
    SELECT TOP (1) @nv_6=ma_nv, @ca_6=ma_ca, @kv_6=ma_khu_vuc FROM dbo.PHAN_CONG ORDER BY ma_ca,ma_nv,ma_khu_vuc;
    EXEC dbo.sp_phan_cong 'ND001',@nv_6,@ca_6,@kv_6,'Demo phan cong trung';
END TRY BEGIN CATCH
    SELECT N'PHAN CONG - trung bo ba' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 4.7 Trigger chan nhan vien da nghi viec (ND010 neu van con trong du lieu).
BEGIN TRY
    DECLARE @ca_7 VARCHAR(10), @kv_7 VARCHAR(10);
    SELECT TOP (1) @ca_7=ma_ca FROM dbo.CA_TRUC ORDER BY ma_ca;
    SELECT TOP (1) @kv_7=ma_khu_vuc FROM dbo.KHU_VUC ORDER BY ma_khu_vuc;
    EXEC dbo.sp_phan_cong 'ND001','ND010',@ca_7,@kv_7,'Demo nhan vien nghi viec';
END TRY BEGIN CATCH
    SELECT N'PHAN CONG - nhan vien nghi viec' AS ca_kiem_thu, ERROR_NUMBER() AS ma_loi, ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
-- 4.8 Thanh cong: tu chon nhan vien dang lam, ca va khu vuc chua duoc phan cong.
-- Neu khong tim duoc bo du lieu phu hop, SELECT se tra ve rong va can chon bo khac.
BEGIN TRANSACTION;
DECLARE @nv_ok VARCHAR(10), @ca_ok VARCHAR(10), @kv_ok VARCHAR(10);
SELECT TOP (1) @nv_ok=nv.ma_nguoi_dung
FROM dbo.NHAN_VIEN nv
WHERE nv.trang_thai_lam_viec=N'đang làm'
  AND nv.chuc_vu<>N'quản trị viên'
ORDER BY nv.ma_nguoi_dung;
SELECT TOP (1) @ca_ok=ct.ma_ca
FROM dbo.CA_TRUC ct ORDER BY ct.ngay_truc,ct.ma_ca;
SELECT TOP (1) @kv_ok=kv.ma_khu_vuc
FROM dbo.KHU_VUC kv
WHERE NOT EXISTS (SELECT 1 FROM dbo.PHAN_CONG pc
                  WHERE pc.ma_nv=@nv_ok AND pc.ma_ca=@ca_ok AND pc.ma_khu_vuc=kv.ma_khu_vuc)
ORDER BY kv.ma_khu_vuc;
SELECT @nv_ok AS nhan_vien_demo, @ca_ok AS ca_demo, @kv_ok AS khu_vuc_demo;
IF @nv_ok IS NOT NULL AND @ca_ok IS NOT NULL AND @kv_ok IS NOT NULL
BEGIN
    EXEC dbo.sp_phan_cong @nguoi_thuc_hien='ND001', @ma_nv=@nv_ok,
         @ma_ca=@ca_ok, @ma_khu_vuc=@kv_ok, @ghi_chu='Demo phan cong cua Linh';
    SELECT N'SAU PHAN CONG' AS moc_kiem_tra, pc.*
    FROM dbo.PHAN_CONG pc
    WHERE pc.ma_nv=@nv_ok AND pc.ma_ca=@ca_ok AND pc.ma_khu_vuc=@kv_ok;
END
ELSE
    SELECT N'Khong tim duoc bo nhan vien-ca-khu vuc phu hop; chon du lieu khac.' AS ghi_chu;
ROLLBACK TRANSACTION;
GO

/* KET THUC DEMO - cac transaction thanh cong da ROLLBACK. */
/* demo trường hợp lỗi phần 4 bản cũ
-- BR21: Người thực hiện không phải quản trị viên
BEGIN TRY
    DECLARE @kv_loi VARCHAR(10);

    SELECT TOP (1) @kv_loi = ma_khu_vuc
    FROM dbo.KHU_VUC
    ORDER BY ma_khu_vuc;

    EXEC dbo.sp_phan_cong
        @nguoi_thuc_hien = 'ND003',
        @ma_nv = 'ND005',
        @ma_ca = 'CA0001',
        @ma_khu_vuc = @kv_loi,
        @ghi_chu = 'Demo BR21';
END TRY
BEGIN CATCH
    SELECT
        ERROR_NUMBER() AS ma_loi,
        ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO



-- BR20: Không phân công nhân viên đã nghỉ việc
BEGIN TRY
    DECLARE @kv_nghi_viec VARCHAR(10);

    SELECT TOP (1) @kv_nghi_viec = ma_khu_vuc
    FROM dbo.KHU_VUC
    ORDER BY ma_khu_vuc;

    EXEC dbo.sp_phan_cong
        @nguoi_thuc_hien = 'ND001',
        @ma_nv = 'ND010',
        @ma_ca = 'CA0001',
        @ma_khu_vuc = @kv_nghi_viec,
        @ghi_chu = 'Demo nhan vien nghi viec';
END TRY
BEGIN CATCH
    SELECT
        ERROR_NUMBER() AS ma_loi,
        ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO


-- BR20: Không cho phép trùng bộ ba nhân viên - ca - khu vực
DECLARE @nv_trung VARCHAR(10);
DECLARE @ca_trung VARCHAR(10);
DECLARE @kv_trung VARCHAR(10);

SELECT TOP (1)
    @nv_trung = ma_nv,
    @ca_trung = ma_ca,
    @kv_trung = ma_khu_vuc
FROM dbo.PHAN_CONG
ORDER BY ma_nv, ma_ca, ma_khu_vuc;

BEGIN TRY
    EXEC dbo.sp_phan_cong
        @nguoi_thuc_hien = 'ND001',
        @ma_nv = @nv_trung,
        @ma_ca = @ca_trung,
        @ma_khu_vuc = @kv_trung,
        @ghi_chu = 'Demo phan cong trung';
END TRY
BEGIN CATCH
    SELECT
        ERROR_NUMBER() AS ma_loi,
        ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO

-- BR20: Không cho phép phân công vượt quá 2 khu vực trong một ca
DECLARE @nv_max VARCHAR(10);
DECLARE @ca_max VARCHAR(10);
DECLARE @kv1 VARCHAR(10);
DECLARE @kv2 VARCHAR(10);
DECLARE @kv3 VARCHAR(10);

-- Chọn nhân viên đang làm và ca chưa có phân công
SELECT TOP (1)
    @nv_max = nv.ma_nguoi_dung,
    @ca_max = ct.ma_ca
FROM dbo.NHAN_VIEN nv
CROSS JOIN dbo.CA_TRUC ct
WHERE nv.trang_thai_lam_viec = N'đang làm'
  AND nv.chuc_vu = N'cán bộ thư viện'
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.PHAN_CONG pc
      WHERE pc.ma_nv = nv.ma_nguoi_dung
        AND pc.ma_ca = ct.ma_ca
  )
ORDER BY ct.ngay_truc DESC, nv.ma_nguoi_dung;

-- Chọn 3 khu vực khác nhau
;WITH DS_KHU_VUC AS
(
    SELECT
        ma_khu_vuc,
        ROW_NUMBER() OVER (ORDER BY ma_khu_vuc) AS stt
    FROM dbo.KHU_VUC
)
SELECT
    @kv1 = MAX(CASE WHEN stt = 1 THEN ma_khu_vuc END),
    @kv2 = MAX(CASE WHEN stt = 2 THEN ma_khu_vuc END),
    @kv3 = MAX(CASE WHEN stt = 3 THEN ma_khu_vuc END)
FROM DS_KHU_VUC;

-- Kiểm tra dữ liệu được chọn
SELECT
    @nv_max AS ma_nhan_vien,
    @ca_max AS ma_ca,
    @kv1 AS khu_vuc_1,
    @kv2 AS khu_vuc_2,
    @kv3 AS khu_vuc_3;

IF @nv_max IS NULL OR @kv1 IS NULL
   OR @kv2 IS NULL OR @kv3 IS NULL
BEGIN
    THROW 50099, N'Không đủ dữ liệu để thực hiện demo vượt giới hạn.', 1;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Phân công khu vực thứ nhất
    EXEC dbo.sp_phan_cong
        @nguoi_thuc_hien = 'ND001',
        @ma_nv = @nv_max,
        @ma_ca = @ca_max,
        @ma_khu_vuc = @kv1,
        @ghi_chu = 'Demo gioi han khu vuc 1';

    -- Phân công khu vực thứ hai
    EXEC dbo.sp_phan_cong
        @nguoi_thuc_hien = 'ND001',
        @ma_nv = @nv_max,
        @ma_ca = @ca_max,
        @ma_khu_vuc = @kv2,
        @ghi_chu = 'Demo gioi han khu vuc 2';

    -- Thử phân công khu vực thứ ba
    BEGIN TRY
        EXEC dbo.sp_phan_cong
            @nguoi_thuc_hien = 'ND001',
            @ma_nv = @nv_max,
            @ma_ca = @ca_max,
            @ma_khu_vuc = @kv3,
            @ghi_chu = 'Demo vuot gioi han';
    END TRY
    BEGIN CATCH
        SELECT
            ERROR_NUMBER() AS ma_loi,
            ERROR_MESSAGE() AS noi_dung_loi;
    END CATCH;

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS ma_loi,
        ERROR_MESSAGE() AS noi_dung_loi;
END CATCH;
GO
*/



/* demo trường hợp thành công
-- DEMO THANH CONG sp_phan_cong

DECLARE @nv_demo VARCHAR(10);
DECLARE @ca_demo VARCHAR(10);
DECLARE @kv_demo VARCHAR(10);

-- Chọn nhân viên đang làm và ca chưa đạt giới hạn
SELECT TOP (1)
    @nv_demo = nv.ma_nguoi_dung,
    @ca_demo = ct.ma_ca
FROM dbo.NHAN_VIEN nv
CROSS JOIN dbo.CA_TRUC ct
WHERE nv.trang_thai_lam_viec = N'đang làm'
  AND nv.chuc_vu = N'cán bộ thư viện'
  AND (
      SELECT COUNT(*)
      FROM dbo.PHAN_CONG pc
      WHERE pc.ma_nv = nv.ma_nguoi_dung
        AND pc.ma_ca = ct.ma_ca
  ) < 2
ORDER BY ct.ngay_truc DESC, nv.ma_nguoi_dung;

-- Chọn khu vực chưa được phân công cho nhân viên trong ca
SELECT TOP (1)
    @kv_demo = kv.ma_khu_vuc
FROM dbo.KHU_VUC kv
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.PHAN_CONG pc
    WHERE pc.ma_nv = @nv_demo
      AND pc.ma_ca = @ca_demo
      AND pc.ma_khu_vuc = kv.ma_khu_vuc
)
ORDER BY kv.ma_khu_vuc;

-- Kiểm tra dữ liệu được chọn
SELECT
    @nv_demo AS ma_nhan_vien,
    @ca_demo AS ma_ca,
    @kv_demo AS ma_khu_vuc;

IF @nv_demo IS NULL OR @ca_demo IS NULL OR @kv_demo IS NULL
BEGIN
    THROW 50099, N'Không tìm được dữ liệu phù hợp để demo phân công.', 1;
END;

BEGIN TRANSACTION;

-- Dữ liệu trước khi phân công
SELECT *
FROM dbo.PHAN_CONG
WHERE ma_nv = @nv_demo
  AND ma_ca = @ca_demo;

-- Thực hiện phân công
EXEC dbo.sp_phan_cong
    @nguoi_thuc_hien = 'ND001',
    @ma_nv = @nv_demo,
    @ma_ca = @ca_demo,
    @ma_khu_vuc = @kv_demo,
    @ghi_chu = 'Demo phan cong ca truc thanh cong';

-- Dữ liệu sau khi phân công
SELECT
    pc.ma_nv,
    nv.ma_nhan_vien,
    ct.ten_ca,
    ct.ngay_truc,
    pc.ma_khu_vuc,
    kv.ten_khu_vuc,
    pc.ghi_chu
FROM dbo.PHAN_CONG pc
JOIN dbo.NHAN_VIEN nv
    ON nv.ma_nguoi_dung = pc.ma_nv
JOIN dbo.CA_TRUC ct
    ON ct.ma_ca = pc.ma_ca
JOIN dbo.KHU_VUC kv
    ON kv.ma_khu_vuc = pc.ma_khu_vuc
WHERE pc.ma_nv = @nv_demo
  AND pc.ma_ca = @ca_demo
ORDER BY pc.ma_khu_vuc;

ROLLBACK TRANSACTION;
GO
*/