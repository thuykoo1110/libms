-- =====================================================================
-- LibMS | queries/C_muon_tra.sql
-- Mảng C: Mượn, trả, gia hạn
-- Người phụ trách: Dương Phúc Tất Nhiên
-- Nội dung: Các câu truy vấn phục vụ FR09–FR14 (SQL Server).
-- Mỗi truy vấn ghi rõ FR, màn hình (M04/M05), đầu vào và đầu ra.
-- =====================================================================

USE libms;
GO

-- ---------------------------------------------------------------------
-- Q1. FR09 (M04 Trang độc giả) [Truy vấn chấm điểm — SELECT-FROM-WHERE-ORDER BY]
--     Mục đích : Tra cứu lịch sử mượn và các tài liệu đang mượn của một độc giả.
--     Đầu vào  : @ma_doc_gia (VD: 'ND011')
--     Đầu ra   : ma_phieu_muon, stt, ngay_muon, ma_tai_lieu, tieu_de,
--                so_thu_tu_ban_sao, han_tra, ngay_tra_thuc_te,
--                so_lan_gia_han, tinh_trang_khi_tra, so_ngay_qua_han, trang_thai_dong.
-- ---------------------------------------------------------------------
DECLARE @ma_doc_gia VARCHAR(10) = 'ND012';

SELECT
    pm.ma_phieu_muon,
    ct.stt,
    pm.ngay_muon,
    ct.ma_tai_lieu,
    tl.tieu_de,
    ct.so_thu_tu_ban_sao,
    ct.han_tra,
    ct.ngay_tra_thuc_te,
    ct.so_lan_gia_han,
    ct.tinh_trang_khi_tra,
    dbo.fn_so_ngay_qua_han(ct.ma_phieu_muon, ct.stt) AS so_ngay_qua_han,
    CASE
        WHEN ct.ngay_tra_thuc_te IS NOT NULL THEN 'đã kết thúc'
        WHEN ct.han_tra < CAST(GETDATE() AS DATE) THEN 'quá hạn'
        ELSE 'đang mượn'
    END AS trang_thai_dong
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
WHERE pm.ma_doc_gia = @ma_doc_gia
ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon DESC, ct.stt ASC;
GO

-- ---------------------------------------------------------------------
-- Q2. FR10 (M05 Quầy mượn trả)
--     Mục đích : Kiểm tra nhanh tình trạng độc giả & các bản sao có thể cho mượn
--                (bao gồm bản sao 'sẵn sàng' hoặc 'đang giữ chỗ' cho đúng độc giả).
--     Đầu vào  : @ma_doc_gia, @ma_tai_lieu
--     Đầu ra   : Thông tin thẻ/số sách đang mượn/nợ phạt và danh sách bản sao khả dụng.
-- ---------------------------------------------------------------------
DECLARE @ma_doc_gia_q2 VARCHAR(10) = 'ND011';
DECLARE @ma_tai_lieu_q2 VARCHAR(10) = 'TL001';

SELECT
    dg.ma_nguoi_dung,
    nd.ho + ISNULL(' ' + nd.ten_dem, '') + ' ' + nd.ten AS ho_ten,
    nd.trang_thai_tai_khoan,
    th.so_the,
    th.trang_thai AS trang_thai_the,
    th.ngay_het_han,
    dbo.fn_c_loai_doc_gia(dg.ma_nguoi_dung) AS loai_doc_gia,
    dbo.fn_so_sach_dang_muon(dg.ma_nguoi_dung) AS so_sach_dang_muon,
    ISNULL((
        SELECT SUM(pp.so_tien)
        FROM PHIEU_PHAT pp
        JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = pp.ma_phieu_muon
        WHERE pm.ma_doc_gia = dg.ma_nguoi_dung
          AND pp.trang_thai = 'chưa thu'
    ), 0) AS tong_no_phat
FROM DOC_GIA dg
JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = dg.ma_nguoi_dung
JOIN THE_THU_VIEN th ON th.ma_doc_gia = dg.ma_nguoi_dung
WHERE dg.ma_nguoi_dung = @ma_doc_gia_q2;

SELECT
    bs.ma_tai_lieu,
    tl.tieu_de,
    bs.so_thu_tu_ban_sao,
    bs.tinh_trang,
    bs.vi_tri_ke,
    kv.ten_khu_vuc,
    kv.loai_khu_vuc
FROM BAN_SAO bs
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = bs.ma_tai_lieu
JOIN KHU_VUC kv  ON kv.ma_khu_vuc  = bs.ma_khu_vuc
WHERE bs.ma_tai_lieu = @ma_tai_lieu_q2
  AND tl.trang_thai_phuc_vu = 'đang phục vụ'
  AND tl.loai_tai_lieu <> 'e-book'
  AND kv.loai_khu_vuc = 'mượn về'
  AND (
      bs.tinh_trang = 'sẵn sàng'
      OR (
          bs.tinh_trang = 'đang giữ chỗ'
          AND EXISTS (
              SELECT 1
              FROM DAT_TRUOC dt
              WHERE dt.ma_doc_gia = @ma_doc_gia_q2
                AND dt.ma_tai_lieu_giu_cho = bs.ma_tai_lieu
                AND dt.so_thu_tu_giu_cho = bs.so_thu_tu_ban_sao
                AND dt.trang_thai = 'sẵn sàng nhận'
          )
      )
  )
ORDER BY bs.so_thu_tu_ban_sao ASC;
GO

-- ---------------------------------------------------------------------
-- Q3. FR11 & FR13 (M05 Quầy mượn trả)
--     Mục đích : Tra cứu các dòng mượn chưa trả theo mã phiếu mượn hoặc mã độc giả
--                để thực hiện ghi nhận trả (FR11) hoặc báo mất/hư hỏng (FR13).
--     Đầu vào  : @tu_khoa (mã phiếu mượn hoặc mã độc giả)
--     Đầu ra   : Chi tiết các dòng đang mượn kèm số ngày quá hạn tạm tính.
-- ---------------------------------------------------------------------
DECLARE @tu_khoa VARCHAR(10) = 'PM002';

SELECT
    pm.ma_phieu_muon,
    pm.ma_doc_gia,
    nd.ho + ISNULL(' ' + nd.ten_dem, '') + ' ' + nd.ten AS ten_doc_gia,
    ct.stt,
    ct.ma_tai_lieu,
    tl.tieu_de,
    ct.so_thu_tu_ban_sao,
    pm.ngay_muon,
    ct.han_tra,
    ct.so_lan_gia_han,
    dbo.fn_so_ngay_qua_han(ct.ma_phieu_muon, ct.stt) AS so_ngay_qua_han
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pm.ma_doc_gia
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
WHERE ct.ngay_tra_thuc_te IS NULL
  AND (pm.ma_phieu_muon = @tu_khoa OR pm.ma_doc_gia = @tu_khoa)
ORDER BY ct.han_tra ASC, ct.ma_phieu_muon ASC, ct.stt ASC;
GO

-- ---------------------------------------------------------------------
-- Q4. FR12 (M04 Trang độc giả / M05 Quầy mượn trả)
--     Mục đích : Liệt kê các dòng đang mượn và đánh dấu khả năng gia hạn (BR11).
--     Đầu vào  : @ma_doc_gia
--     Đầu ra   : Các dòng đang mượn, số lần đã gia hạn, tối đa, và trạng thái có thể gia hạn.
-- ---------------------------------------------------------------------
DECLARE @ma_doc_gia_q4 VARCHAR(10) = 'ND011';
DECLARE @loai_dg_q4 VARCHAR(20) = dbo.fn_c_loai_doc_gia(@ma_doc_gia_q4);
DECLARE @max_gh_q4 INT = CAST(dbo.fn_c_tham_so_so('SO_LAN_GIA_HAN_TOI_DA', @loai_dg_q4) AS INT);

SELECT
    ct.ma_phieu_muon,
    ct.stt,
    ct.ma_tai_lieu,
    tl.tieu_de,
    ct.so_thu_tu_ban_sao,
    ct.han_tra,
    ct.so_lan_gia_han,
    @max_gh_q4 AS so_lan_toi_da,
    CASE
        WHEN ct.han_tra < CAST(GETDATE() AS DATE) THEN 'không thể: quá hạn'
        WHEN ct.so_lan_gia_han >= @max_gh_q4 THEN 'không thể: hết lượt'
        WHEN EXISTS (
            SELECT 1 FROM DAT_TRUOC dt
            WHERE dt.ma_tai_lieu = ct.ma_tai_lieu AND dt.trang_thai = 'đang chờ'
        ) THEN 'không thể: có đặt trước'
        ELSE 'có thể gia hạn'
    END AS kha_nang_gia_han
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
WHERE pm.ma_doc_gia = @ma_doc_gia_q4
  AND ct.ngay_tra_thuc_te IS NULL
ORDER BY ct.han_tra ASC;
GO

-- ---------------------------------------------------------------------
-- Q5. FR14 (M05 Quầy mượn trả)
--     Mục đích : Liệt kê toàn bộ các dòng mượn đang quá hạn chưa trả để theo dõi,
--                nhắc trả và thống kê tình hình trễ hạn.
--     Đầu vào  : Không (hoặc @ngay_xet mặc định hôm nay)
--     Đầu ra   : Phiếu mượn, độc giả, tài liệu, bản sao, hạn trả, số ngày quá hạn.
-- ---------------------------------------------------------------------
DECLARE @ngay_xet DATE = CAST(GETDATE() AS DATE);

SELECT
    pm.ma_phieu_muon,
    ct.stt,
    pm.ma_doc_gia,
    nd.ho + ISNULL(' ' + nd.ten_dem, '') + ' ' + nd.ten AS ten_doc_gia,
    nd.email,
    ct.ma_tai_lieu,
    tl.tieu_de,
    ct.so_thu_tu_ban_sao,
    pm.ngay_muon,
    ct.han_tra,
    DATEDIFF(DAY, ct.han_tra, @ngay_xet) AS so_ngay_qua_han
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pm.ma_doc_gia
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu   = ct.ma_tai_lieu
WHERE ct.ngay_tra_thuc_te IS NULL
  AND ct.han_tra < @ngay_xet
ORDER BY so_ngay_qua_han DESC, ct.han_tra ASC;
GO
