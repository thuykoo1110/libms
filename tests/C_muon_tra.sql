-- =====================================================================
-- LibMS | tests/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: Ca thử (đúng & bị chặn đúng mã BR) cho hàm, trigger, thủ tục mảng C (SQL Server).
-- =====================================================================

USE libms;
GO

PRINT '=== BAT DAU KIEM THU MANG C ===';
GO

-- ---------------------------------------------------------------------
-- T1. Kiểm thử các hàm (fn_so_ngay_qua_han, fn_so_sach_dang_muon, fn_c_loai_doc_gia)
-- ---------------------------------------------------------------------
SELECT
    dbo.fn_so_ngay_qua_han('PM003', 1) AS pm003_dung_han_ky_vong_0,
    dbo.fn_so_ngay_qua_han('PM004', 1) AS pm004_tre_han_ky_vong_7,
    dbo.fn_so_sach_dang_muon('ND012')  AS nd012_dang_muon_ky_vong_1,
    dbo.fn_c_loai_doc_gia('ND011')     AS nd011_loai_ky_vong_sinh_vien,
    dbo.fn_c_loai_doc_gia('ND041')     AS nd041_loai_ky_vong_giang_vien;
GO

-- ---------------------------------------------------------------------
-- T2. CHECK BR34 trên PHIEU_MUON (nhân viên không lập phiếu cho chính mình)
--     Kỳ vọng: bị chặn bởi chk_phieu_muon_nv_khac_doc_gia / BR34.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TEST_34', '2026-11-28', 'Tu lap cho minh', 'ND004', 'ND004');
    PRINT '[FAIL] T2: Khong chan duoc BR34!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T2 (BR34 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T3. Trigger BR30 trên CHI_TIET_PHIEU_MUON (han_tra < ngay_muon)
--     Kỳ vọng: bị chặn với thông báo BR30.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TEST_30', '2026-11-28', 'Test BR30', 'ND011', 'ND003');

    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES ('PM_TEST_30', 1, '2026-11-20', NULL, 0, NULL, 'TL001', 1, NULL);

    PRINT '[FAIL] T3: Khong chan duoc BR30!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T3 (BR30 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T4. Trigger BR09 (mượn bản sao đang được mượn chưa trả TL001 #2)
--     Kỳ vọng: bị chặn với thông báo BR09.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO PHIEU_MUON (ma_phieu_muon, ngay_muon, ghi_chu, ma_doc_gia, ma_nv_xu_ly)
    VALUES ('PM_TEST_09', '2026-11-28', 'Test BR09', 'ND013', 'ND003');

    INSERT INTO CHI_TIET_PHIEU_MUON (
        ma_phieu_muon, stt, han_tra, ngay_tra_thuc_te,
        so_lan_gia_han, tinh_trang_khi_tra, ma_tai_lieu, so_thu_tu_ban_sao, ma_nv_nhan_tra
    )
    VALUES ('PM_TEST_09', 1, '2026-12-12', NULL, 0, NULL, 'TL001', 2, NULL);

    PRINT '[FAIL] T4: Khong chan duoc BR09!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T4 (BR09 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T5. Trigger BR19 (chặn xóa CHI_TIET_PHIEU_MUON)
--     Kỳ vọng: bị chặn với thông báo BR19.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM CHI_TIET_PHIEU_MUON WHERE ma_phieu_muon = 'PM003' AND stt = 1;
    PRINT '[FAIL] T5: Khong chan duoc xoa lich su BR19!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T5 (BR19 bi chan): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T6. sp_lap_phieu_muon — Ca ĐÚNG (ND013 mượn TL001 #1, nhân viên ND003)
--     Kỳ vọng: lập phiếu thành công, BAN_SAO TL001 #1 chuyển sang 'đang mượn'.
-- ---------------------------------------------------------------------
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon
        @ma_phieu_muon     = 'PM_OK_01',
        @ma_doc_gia        = 'ND013',
        @ma_nv_xu_ly       = 'ND003',
        @danh_sach_ban_sao = 'TL001:1',
        @ngay_muon         = '2026-11-28',
        @ghi_chu           = 'Test lap phieu muon thanh cong';

    SELECT ma_tai_lieu, so_thu_tu_ban_sao, tinh_trang
    FROM BAN_SAO
    WHERE ma_tai_lieu = 'TL001' AND so_thu_tu_ban_sao = 1;

    PRINT '[PASS] T6: sp_lap_phieu_muon thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[FAIL] T6: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T7. sp_lap_phieu_muon — Các ca BỊ CHẶN theo BR
-- ---------------------------------------------------------------------
-- T7a. BR05: thẻ bị khóa (ND022 có thẻ TH012 trạng thái 'khóa')
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR05', 'ND022', 'ND003', 'TL001:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7a: Khong chan duoc BR05!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7a (BR05): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T7b. BR10: độc giả đang có sách quá hạn chưa trả (ND012 có PM002 quá hạn)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR10', 'ND012', 'ND003', 'TL001:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7b: Khong chan duoc BR10!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7b (BR10): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T7c. BR21: nhân viên đã nghỉ việc (ND008 trạng thái 'nghỉ việc')
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR21', 'ND013', 'ND008', 'TL001:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7c: Khong chan duoc BR21!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7c (BR21): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T7d. BR08: mượn tài liệu luận văn ở khu 'luận văn' (TL003 #1 ở KV04)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_BR08', 'ND013', 'ND003', 'TL003:1', '2026-11-28', NULL;
    PRINT '[FAIL] T7d: Khong chan duoc BR08!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T7d (BR08): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T8. sp_gia_han — Ca ĐÚNG và ca BỊ CHẶN (BR11, BR34)
-- ---------------------------------------------------------------------
-- T8a. Ca ĐÚNG: gia hạn PM001 (còn hạn tới 2026-12-04, so_lan_gia_han = 0)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_gia_han 'PM001', 1, 'ND003', '2026-11-28';
    SELECT ma_phieu_muon, stt, han_tra, so_lan_gia_han
    FROM CHI_TIET_PHIEU_MUON
    WHERE ma_phieu_muon = 'PM001' AND stt = 1;
    PRINT '[PASS] T8a: sp_gia_han thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[FAIL] T8a: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T8b. BR11: gia hạn dòng đã quá hạn (PM002 hạn 2026-10-15)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_gia_han 'PM002', 1, 'ND003', '2026-11-28';
    PRINT '[FAIL] T8b: Khong chan duoc BR11 qua han!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T8b (BR11 qua han): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- ---------------------------------------------------------------------
-- T9. sp_ghi_nhan_tra, sp_bao_mat_hu_hong, sp_tim_lai_ban_sao (cần D trên SQL Server)
-- ---------------------------------------------------------------------
-- T9a. Trả đúng hạn PM001 (kèm sp_phan_bo_ban_sao)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_ghi_nhan_tra 'PM001', 1, 'ND004', '2026-11-28', NULL;
    PRINT '[PASS] T9a: sp_ghi_nhan_tra dung han thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[INFO/CHECK] T9a: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T9b. BR34: nhân viên tự nhận trả cho phiếu mượn của chính mình
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_NV_01', 'ND004', 'ND003', 'TL001:1', '2026-11-28', NULL;
    EXEC dbo.sp_ghi_nhan_tra 'PM_NV_01', 1, 'ND004', '2026-11-28', NULL;
    PRINT '[FAIL] T9b: Khong chan duoc BR34 khi nhan tra!';
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[PASS] T9b (BR34): ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

-- T9c. sp_bao_mat_hu_hong (báo mất) + sp_tim_lai_ban_sao (tìm lại sách mất, BR35)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_lap_phieu_muon 'PM_MAT_01', 'ND013', 'ND003', 'TL001:1', '2026-11-28', NULL;
    EXEC dbo.sp_bao_mat_hu_hong 'PM_MAT_01', 1, 'mất', 'ND004', 'PP_MAT_01', NULL, NULL, '2026-11-28';
    EXEC dbo.sp_tim_lai_ban_sao 'PM_MAT_01', 1, 'ND004', '2026-11-29', NULL;
    PRINT '[PASS] T9c: sp_bao_mat_hu_hong & sp_tim_lai_ban_sao thanh cong!';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    PRINT '[INFO/CHECK] T9c: ' + ERROR_MESSAGE();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END CATCH;
GO

PRINT '=== KET THUC KIEM THU MANG C ===';
GO

-- ---------------------------------------------------------------------
-- T10. sp_tim_lai_ban_sao — Ca lỗi (BR35, BR30) & Ca đúng (PM006, BR35 + BR15 + BR12)
-- ---------------------------------------------------------------------
-- T10a. Ca lỗi: dòng mượn không báo mất (BR35) & ngày mang trả nhỏ hơn ngày mượn (BR30)
BEGIN TRY
    EXEC dbo.sp_tim_lai_ban_sao 'PM001', 1, 'ND003', '2026-03-10', NULL;
END TRY
BEGIN CATCH
    PRINT N'[PASS] T10a-1 (BR35): Msg ' + CAST(ERROR_NUMBER() AS VARCHAR) + N': ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    EXEC dbo.sp_tim_lai_ban_sao 'PM006', 1, 'ND003', '2026-02-20', NULL;
END TRY
BEGIN CATCH
    PRINT N'[PASS] T10a-2 (BR30): Msg ' + CAST(ERROR_NUMBER() AS VARCHAR) + N': ' + ERROR_MESSAGE();
END CATCH;
GO

-- T10b. Ca đúng: tìm lại bản sao PM006 (TL001 #5), hủy PP003, lập PP_QH_TEST, phân bổ giữ chỗ
BEGIN TRANSACTION;

SELECT ct.ma_phieu_muon, ct.stt, ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
       bs.ma_tai_lieu, bs.so_thu_tu_ban_sao, bs.tinh_trang AS tt_ban_sao,
       pp.ma_phieu_phat, pp.loai_phat, pp.so_tien, pp.trang_thai AS tt_phieu_phat
FROM CHI_TIET_PHIEU_MUON ct
JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
LEFT JOIN PHIEU_PHAT pp ON pp.ma_phieu_muon = ct.ma_phieu_muon AND pp.stt_chi_tiet = ct.stt
WHERE ct.ma_phieu_muon = 'PM006' AND ct.stt = 1;

EXEC dbo.sp_tim_lai_ban_sao 'PM006', 1, 'ND001', '2026-12-05', 'PP_QH_TEST';

SELECT ct.ma_phieu_muon, ct.stt, ct.ngay_tra_thuc_te, ct.tinh_trang_khi_tra,
       bs.ma_tai_lieu, bs.so_thu_tu_ban_sao, bs.tinh_trang AS tt_ban_sao,
       pp.ma_phieu_phat, pp.loai_phat, pp.so_tien, pp.trang_thai AS tt_phieu_phat
FROM CHI_TIET_PHIEU_MUON ct
JOIN BAN_SAO bs ON bs.ma_tai_lieu = ct.ma_tai_lieu AND bs.so_thu_tu_ban_sao = ct.so_thu_tu_ban_sao
LEFT JOIN PHIEU_PHAT pp ON pp.ma_phieu_muon = ct.ma_phieu_muon AND pp.stt_chi_tiet = ct.stt
WHERE ct.ma_phieu_muon = 'PM006' AND ct.stt = 1
ORDER BY pp.ma_phieu_phat;

PRINT N'[PASS] T10b: sp_tim_lai_ban_sao thanh cong (da rollback giu nguyen du lieu mau)!';
ROLLBACK TRANSACTION;
GO
