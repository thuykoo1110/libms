
SET NOEXEC ON;
GO


-- ######################################################################
-- ##### NGUỒN: queries/A_nguoi_dung.sql
-- ######################################################################

USE libms;
GO
-- =====================================================================
-- Q1. FR36, màn hình M10 (báo cáo): THỐNG KÊ LƯỢT MƯỢN THEO ĐỐI TƯỢNG ĐỘC GIẢ
--     VÀ KHOA / BỘ MÔN / ĐƠN VỊ CÔNG TÁC
-- =====================================================================
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT dt.loai_doc_gia,
  ISNULL(dt.ten_don_vi, 'chua_khai_bao')  AS don_vi,
  COUNT(*)                            AS so_luot_muon,
  COUNT(DISTINCT pm.ma_phieu_muon)    AS so_phieu_muon,
  COUNT(DISTINCT pm.ma_doc_gia)       AS so_doc_gia_muon,
  MIN(pm.ngay_muon)                   AS lan_muon_dau,
  MAX(pm.ngay_muon)                   AS lan_muon_cuoi
FROM   PHIEU_MUON AS pm
JOIN   CHI_TIET_PHIEU_MUON AS ct ON ct.ma_phieu_muon = pm.ma_phieu_muon
JOIN  (SELECT ma_nguoi_dung, 'sinh viên' AS loai_doc_gia, khoa AS ten_don_vi FROM SINH_VIEN
  UNION ALL
  SELECT ma_nguoi_dung, 'giảng viên' AS loai_doc_gia, bo_mon AS ten_don_vi FROM GIANG_VIEN
  UNION ALL
  SELECT ma_nguoi_dung, 'nhân viên khác' AS loai_doc_gia, don_vi_cong_tac AS ten_don_vi FROM NHAN_VIEN_KHAC) AS dt
    ON dt.ma_nguoi_dung = pm.ma_doc_gia
WHERE  pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY dt.loai_doc_gia, ISNULL(dt.ten_don_vi, 'chua_khai_bao')
HAVING COUNT(*) >= 1
ORDER BY dt.loai_doc_gia, so_luot_muon DESC, don_vi;
GO

DECLARE @pham_vi VARCHAR(20) = NULL;   -- ví dụ 'sinh viên'

SELECT ma_tham_so, pham_vi_ap_dung, gia_tri, don_vi, mo_ta
FROM   THAM_SO_HE_THONG
WHERE  @pham_vi IS NULL OR pham_vi_ap_dung = @pham_vi
ORDER BY ma_tham_so, pham_vi_ap_dung;
GO
GO

-- ######################################################################
-- ##### NGUỒN: queries/B_tai_lieu.sql
-- ######################################################################

USE libms;
GO
-- =====================================================================
-- Truy vấn 1 (Hàng 1.2.a - FR06 / Màn hình M02):
--   - Chức năng: Tìm kiếm tài liệu theo tiêu đề, tác giả, từ khóa hoặc ISBN.
--   - Đầu vào  : @tu_khoa NVARCHAR(100) - chuỗi từ khóa người dùng nhập.
--   - Đầu ra   : Danh sách tài liệu khớp điều kiện (ma_tai_lieu, isbn, tieu_de,
--                nam_xuat_ban, loai_tai_lieu, trang_thai_phuc_vu, gia_bia, duong_dan_dien_tu).
-- =====================================================================
DECLARE @tu_khoa NVARCHAR(100) = N'lập trình';

SELECT DISTINCT
    tl.ma_tai_lieu,
    tl.isbn,
    tl.tieu_de,
    tl.nam_xuat_ban,
    tl.lan_tai_ban,
    tl.so_trang,
    tl.ngon_ngu,
    tl.loai_tai_lieu,
    tl.trang_thai_phuc_vu,
    tl.gia_bia,
    tl.duong_dan_dien_tu,
    tl.ma_nxb
FROM TAI_LIEU tl
    LEFT JOIN VIET v ON tl.ma_tai_lieu = v.ma_tai_lieu
    LEFT JOIN TAC_GIA tg ON v.ma_tac_gia = tg.ma_tac_gia
    LEFT JOIN TAI_LIEU_TU_KHOA tk ON tl.ma_tai_lieu = tk.ma_tai_lieu
WHERE
    @tu_khoa IS NULL
    OR tl.tieu_de COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR CONCAT_WS(N' ', NULLIF(tg.ho, N''), NULLIF(tg.ten_dem, N''), NULLIF(tg.ten, N''))
        COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tk.tu_khoa COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tl.isbn COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
ORDER BY
    tl.nam_xuat_ban DESC,
    tl.tieu_de ASC
;
GO

-- =====================================================================
-- Truy vấn 3 (Hàng 1.2.c - FR34 / Màn hình M10):
--   - Người phụ trách: Cái Ngọc Phương Thùy
--   - Chức năng: Thống kê tổng tiền nhập theo nhà cung cấp, theo tháng.
--   - Đầu vào  : @tu_ngay DATE, @den_ngay DATE - khoảng ngày nhập cần xem.
--   - Đầu ra   : thang, ma_ncc, ten_ncc, so_phieu_nhap, tong_so_luong,
--                tong_tien_nhap.
--   - Chỉ tính phiếu hình thức 'mua' (BR02: chỉ phiếu mua mới có nhà cung cấp).
--     thanh_tien = so_luong x don_gia là thuộc tính dẫn xuất (BR25).
-- =====================================================================
DECLARE @tu_ngay DATE = '2026-01-01', @den_ngay DATE = '2026-12-31';

SELECT
    DATEFROMPARTS(YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap), 1) AS thang,
    ncc.ma_ncc,
    ncc.ten_ncc,
    COUNT(DISTINCT pn.ma_phieu_nhap) AS so_phieu_nhap,
    SUM(ct.so_luong)                 AS tong_so_luong,
    SUM(ct.so_luong * ct.don_gia)    AS tong_tien_nhap
FROM PHIEU_NHAP pn
    JOIN CHI_TIET_PHIEU_NHAP ct ON ct.ma_phieu_nhap = pn.ma_phieu_nhap
    JOIN NHA_CUNG_CAP ncc ON ncc.ma_ncc = pn.ma_ncc
WHERE
    pn.hinh_thuc_nhap = N'mua'
    AND pn.ngay_nhap BETWEEN @tu_ngay AND @den_ngay
GROUP BY
    DATEFROMPARTS(YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap), 1),
    ncc.ma_ncc,
    ncc.ten_ncc
ORDER BY
    thang ASC,
    tong_tien_nhap DESC
;
GO
GO

-- ######################################################################
-- ##### NGUỒN: queries/C_muon_tra.sql
-- ######################################################################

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
GO

-- ######################################################################
-- ##### NGUỒN: queries/D_dat_truoc_phat.sql
-- ######################################################################

USE libms;
GO
-- FR33/M10. Nhóm theo tháng lập, loại phạt. Tách khoản đã thu và khoản còn nợ.
SELECT DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1) AS thang, loai_phat,
       COUNT(*) AS so_phieu, SUM(so_tien) AS tong_phat,
       SUM(CASE WHEN trang_thai='đã thu' THEN so_tien ELSE 0 END) AS da_thu,
       SUM(CASE WHEN trang_thai='chưa thu' THEN so_tien ELSE 0 END) AS chua_thu
FROM PHIEU_PHAT WHERE trang_thai<>'đã hủy'
GROUP BY DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1), loai_phat
ORDER BY thang, loai_phat;
GO

-- ND015: nợ/phạt và chi tiết phiếu. ND018: yêu cầu đang giữ chỗ.
DECLARE @ma_doc_gia varchar(10)='ND015';
SELECT dbo.fn_tong_no_phat(@ma_doc_gia) AS no_phat_chua_thu,
 dbo.fn_phat_tam_tinh(@ma_doc_gia) AS phat_tam_tinh;
SELECT d.ma_dat_truoc,t.tieu_de,d.ngay_dat,d.trang_thai,d.han_nhan,
 dbo.fn_thu_tu_hang_doi(d.ma_dat_truoc) AS thu_tu_hang_doi
FROM DAT_TRUOC d JOIN TAI_LIEU t ON t.ma_tai_lieu=d.ma_tai_lieu
WHERE d.ma_doc_gia='ND018' ORDER BY d.ngay_dat DESC,d.ma_dat_truoc DESC;
SELECT pp.*,pm.ma_doc_gia,ct.ma_tai_lieu,ct.so_thu_tu_ban_sao,t.tieu_de
FROM PHIEU_PHAT pp JOIN PHIEU_MUON pm ON pm.ma_phieu_muon=pp.ma_phieu_muon
JOIN CHI_TIET_PHIEU_MUON ct ON ct.ma_phieu_muon=pp.ma_phieu_muon AND ct.stt=pp.stt_chi_tiet
JOIN TAI_LIEU t ON t.ma_tai_lieu=ct.ma_tai_lieu
WHERE pm.ma_doc_gia=@ma_doc_gia ORDER BY pp.ngay_lap DESC,pp.ma_phieu_phat DESC;
GO
GO

-- ######################################################################
-- ##### NGUỒN: queries/E_ca_truc_thong_ke.sql
-- ######################################################################

-- =====================================================================
-- LibMS | queries/E_ca_truc_thong_ke.sql
-- Mảng E: Ca trực, thống kê
-- Người phụ trách: Lê Quốc Linh
-- Nội dung: Truy vấn cho từng FR: ghi FR, đầu vào, đầu ra.
--
-- Quy tắc: chỉ người phụ trách sửa file này. Thấy lỗi thì nhắn người
-- phụ trách hoặc mở Issue trên GitHub. Giữ đúng tên bảng, tên cột trong
-- báo cáo BTL1. Mỗi hàm, thủ tục, trigger ghi rõ đang hiện thực BR nào.
-- =====================================================================
--
-- Việc cần làm:
--   [x] FR29  Xem lịch trực theo khoảng ngày, FR30 xem lịch trực cá nhân (M09)
--   [x] Truy vấn 5 / hàng 1.2.e (FR31, M10): 2 truy vấn lồng + hàm gộp
--   [x] FR32  Danh sách độc giả quá hạn (M10)
--   [x] FR33, FR34, FR35, FR36 (M10): bản dùng cho màn hình báo cáo M10
--
-- Ghi chú về FR33 đến FR36: các truy vấn graded do người khác viết nằm ở queries/D (FR33),
-- queries/B (FR34, FR35), queries/A (FR36). Bản dưới đây dành cho màn hình M10 của mảng E,
-- cùng cách tính với bản của người đó; nếu họ đổi cách tính thì sửa lại cho khớp.
--
-- Chạy từng khối (bôi đen từ DECLARE đến GO) trong SSMS.

USE libms;
GO

-- =====================================================================
-- FR29 | M09 | Xem lịch trực theo khoảng ngày (lưới Tuần x Ca)
-- Đầu vào : @tu_ngay, @den_ngay
-- Đầu ra  : mỗi dòng là một nhân viên trực một khu vực trong một ca.
--           Ca chưa có ai trực vẫn hiện (nhân viên, khu vực để trống) nhờ LEFT JOIN.
-- Dùng chỉ mục ix_ca_truc_ngay_truc.
-- =====================================================================
DECLARE @tu_ngay date = '2026-11-23', @den_ngay date = '2026-11-29';

SELECT ct.ngay_truc, ct.ten_ca, ct.gio_bat_dau, ct.gio_ket_thuc,
       kv.ten_khu_vuc,
       CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS nhan_vien,
       pc.ghi_chu
FROM CA_TRUC ct
LEFT JOIN PHAN_CONG pc  ON pc.ma_ca = ct.ma_ca
LEFT JOIN KHU_VUC kv    ON kv.ma_khu_vuc = pc.ma_khu_vuc
LEFT JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pc.ma_nv
WHERE ct.ngay_truc BETWEEN @tu_ngay AND @den_ngay
ORDER BY ct.ngay_truc, ct.gio_bat_dau, kv.ma_khu_vuc;
GO

-- =====================================================================
-- FR30 | M09 | Cán bộ thư viện xem lịch trực cá nhân
-- Đầu vào : @ma_nv (mã nhân viên), @tu_ngay (xem từ ngày nào)
-- Đầu ra  : các ca và khu vực nhân viên đó được phân công, theo thứ tự thời gian.
-- =====================================================================
DECLARE @ma_nv varchar(10) = 'ND002', @tu_ngay date = '2026-11-23';

SELECT ct.ngay_truc, ct.ten_ca, ct.gio_bat_dau, ct.gio_ket_thuc,
       kv.ten_khu_vuc, kv.loai_khu_vuc, pc.ghi_chu
FROM PHAN_CONG pc
JOIN CA_TRUC ct ON ct.ma_ca = pc.ma_ca
JOIN KHU_VUC kv ON kv.ma_khu_vuc = pc.ma_khu_vuc
WHERE pc.ma_nv = @ma_nv
  AND ct.ngay_truc >= @tu_ngay
ORDER BY ct.ngay_truc, ct.gio_bat_dau, kv.ma_khu_vuc;
GO

-- =====================================================================
-- Q5 | FR31 | M10 Bảng điều khiển báo cáo | Hàng 1.2.e của Bảng kê nhiệm vụ
-- Yêu cầu : 2 truy vấn lồng + hàm gộp (COUNT, MAX).
-- Mô tả   : Top tài liệu được mượn nhiều, THEO THỂ LOẠI: với mỗi thể loại, tài liệu
--           có số lượt mượn nhiều nhất trong khoảng ngày được chọn. Dùng để quản trị
--           viên quyết định mua thêm bản sao của tài liệu nào trong từng thể loại.
--           Tài liệu thuộc nhiều thể loại (bảng THUOC) được tính ở từng thể loại đó.
--           Nếu hai tài liệu cùng số lượt cao nhất trong một thể loại thì hiện cả hai.
-- Đầu vào : @tu_ngay, @den_ngay (ngày mượn trong phiếu mượn)
-- Đầu ra  : thể loại, mã tài liệu, tiêu đề, số lượt mượn, xếp theo số lượt giảm dần.
-- Cách hoạt động:
--   - Truy vấn lồng trong cùng: đếm số lượt mượn của từng (thể loại, tài liệu).
--   - Truy vấn lồng bên ngoài nó: lấy MAX của các số đếm đó trong cùng thể loại.
--   - Truy vấn chính: đếm lượt mượn từng (thể loại, tài liệu) rồi chỉ giữ dòng nào
--     bằng MAX của thể loại mình (HAVING).
-- Bảng liên quan: CHI_TIET_PHIEU_MUON, PHIEU_MUON, THUOC, THE_LOAI, TAI_LIEU.
-- =====================================================================
DECLARE @tu_ngay date = '2026-01-01', @den_ngay date = '2026-12-31';

SELECT tlo.ma_the_loai,
       tlo.ten_the_loai,
       tl.ma_tai_lieu,
       tl.tieu_de,
       COUNT(*) AS so_luot_muon
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN THUOC th      ON th.ma_tai_lieu = ct.ma_tai_lieu
JOIN THE_LOAI tlo  ON tlo.ma_the_loai = th.ma_the_loai
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY tlo.ma_the_loai, tlo.ten_the_loai, tl.ma_tai_lieu, tl.tieu_de
HAVING COUNT(*) = (
    SELECT MAX(d.so_luot)
    FROM (
        SELECT th2.ma_the_loai, ct2.ma_tai_lieu, COUNT(*) AS so_luot
        FROM CHI_TIET_PHIEU_MUON ct2
        JOIN PHIEU_MUON pm2 ON pm2.ma_phieu_muon = ct2.ma_phieu_muon
        JOIN THUOC th2      ON th2.ma_tai_lieu = ct2.ma_tai_lieu
        WHERE pm2.ngay_muon BETWEEN @tu_ngay AND @den_ngay
        GROUP BY th2.ma_the_loai, ct2.ma_tai_lieu
    ) AS d
    WHERE d.ma_the_loai = tlo.ma_the_loai
)
ORDER BY so_luot_muon DESC, tlo.ma_the_loai, tl.ma_tai_lieu;
GO

-- =====================================================================
-- FR32 | M10 | Danh sách độc giả đang có sách quá hạn
-- Mô tả   : Mỗi độc giả: số cuốn quá hạn, số ngày trễ nhiều nhất, tiền phạt TẠM TÍNH và
--           nợ phạt (BTL1 M10). Tạm tính mỗi cuốn = số ngày trễ x mức phạt, không vượt
--           giá bìa (BR15, BR29: chỉ để hiển thị, chưa phải phiếu phạt). Nợ phạt = tổng
--           các phiếu phạt chưa thu (BR29), lấy bằng hàm fn_tong_no_phat của Kỳ.
-- Dòng đang quá hạn: ngay_tra_thuc_te IS NULL và han_tra < hôm nay (mục 1.3.1).
-- Đầu vào : mức phạt lấy từ THAM_SO_HE_THONG (MUC_PHAT_QUA_HAN, phạm vi 'tất cả').
-- Đầu ra  : mỗi độc giả một dòng, xếp theo tiền tạm tính giảm dần.
-- Bảng liên quan: CHI_TIET_PHIEU_MUON, PHIEU_MUON, NGUOI_DUNG, TAI_LIEU, THAM_SO_HE_THONG, PHIEU_PHAT.
-- =====================================================================
DECLARE @hom_nay  date = CAST(GETDATE() AS date);
DECLARE @muc_phat decimal(18,0) = (SELECT TRY_CONVERT(decimal(18,0), gia_tri)
                                   FROM THAM_SO_HE_THONG
                                   WHERE ma_tham_so = 'MUC_PHAT_QUA_HAN' AND pham_vi_ap_dung = 'tất cả');

SELECT pm.ma_doc_gia,
       CONCAT_WS(' ', nd.ho, nd.ten_dem, nd.ten) AS ho_ten,
       COUNT(*) AS so_cuon_qua_han,
       MAX(DATEDIFF(day, ct.han_tra, @hom_nay)) AS so_ngay_tre_nhieu_nhat,
       SUM(CASE WHEN DATEDIFF(day, ct.han_tra, @hom_nay) * @muc_phat < tl.gia_bia
                THEN DATEDIFF(day, ct.han_tra, @hom_nay) * @muc_phat
                ELSE tl.gia_bia END) AS phat_tam_tinh,
       dbo.fn_tong_no_phat(pm.ma_doc_gia) AS no_phat_chua_thu
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN NGUOI_DUNG nd ON nd.ma_nguoi_dung = pm.ma_doc_gia
JOIN TAI_LIEU tl   ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE ct.ngay_tra_thuc_te IS NULL
  AND ct.han_tra < @hom_nay
GROUP BY pm.ma_doc_gia, nd.ho, nd.ten_dem, nd.ten
ORDER BY phat_tam_tinh DESC, pm.ma_doc_gia;
GO

-- =====================================================================
-- FR33 | M10 | Thống kê tiền phạt theo tháng và theo loại phạt
-- Mô tả   : Mỗi tháng lập phiếu và mỗi loại phạt (quá hạn, hư hỏng, mất): số phiếu, tổng phạt,
--           phần đã thu, phần còn nợ. Phiếu đã hủy không tính. Cùng cách tính với queries/D (Kỳ).
-- Đầu vào : @nam (năm cần thống kê)
-- Bảng liên quan: PHIEU_PHAT.
-- =====================================================================
DECLARE @nam int = 2026;

SELECT DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1) AS thang,
       loai_phat,
       COUNT(*)      AS so_phieu,
       SUM(so_tien)  AS tong_phat,
       SUM(CASE WHEN trang_thai = 'đã thu'   THEN so_tien ELSE 0 END) AS da_thu,
       SUM(CASE WHEN trang_thai = 'chưa thu' THEN so_tien ELSE 0 END) AS chua_thu
FROM PHIEU_PHAT
WHERE trang_thai <> 'đã hủy'
  AND YEAR(ngay_lap) = @nam
GROUP BY DATEFROMPARTS(YEAR(ngay_lap), MONTH(ngay_lap), 1), loai_phat
ORDER BY thang, loai_phat;
GO

-- =====================================================================
-- FR34 | M10 | Thống kê nhập tài liệu theo nhà cung cấp và theo thời gian (tháng)
-- Mô tả   : Mỗi tháng và mỗi nhà cung cấp: số phiếu nhập, tổng số bản nhập, tổng tiền
--           (so_luong x don_gia). Phiếu biếu tặng, nộp lưu chiểu không có nhà cung cấp
--           (ma_ncc NULL) nên dùng LEFT JOIN để vẫn được thống kê.
-- Đầu vào : @tu_ngay, @den_ngay (ngày nhập)
-- Bảng liên quan: PHIEU_NHAP, CHI_TIET_PHIEU_NHAP, NHA_CUNG_CAP.
-- =====================================================================
DECLARE @tu_ngay date = '2026-01-01', @den_ngay date = '2026-12-31';

SELECT DATEFROMPARTS(YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap), 1) AS thang,
       COALESCE(ncc.ten_ncc, N'(Không qua nhà cung cấp)') AS nha_cung_cap,
       COUNT(DISTINCT pn.ma_phieu_nhap)  AS so_phieu,
       SUM(ct.so_luong)                  AS tong_so_luong,
       SUM(ct.so_luong * ct.don_gia)     AS tong_tien
FROM PHIEU_NHAP pn
JOIN CHI_TIET_PHIEU_NHAP ct ON ct.ma_phieu_nhap = pn.ma_phieu_nhap
LEFT JOIN NHA_CUNG_CAP ncc  ON ncc.ma_ncc = pn.ma_ncc
WHERE pn.ngay_nhap BETWEEN @tu_ngay AND @den_ngay
GROUP BY DATEFROMPARTS(YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap), 1), ncc.ma_ncc, ncc.ten_ncc
ORDER BY thang, nha_cung_cap;
GO

-- =====================================================================
-- FR35 | M10 | Tình trạng kho: số bản sao theo 6 trạng thái
-- Mô tả   : Đếm bản sao theo tinh_trang (sẵn sàng, đang mượn, đang giữ chỗ, hư hỏng, mất,
--           thanh lý). Dùng danh sách trạng thái làm bảng chính và LEFT JOIN để trạng thái
--           chưa có bản sao nào vẫn hiện với số 0.
-- Bảng liên quan: BAN_SAO.
-- =====================================================================
SELECT tt.tinh_trang,
       COUNT(b.so_thu_tu_ban_sao) AS so_ban_sao
FROM (VALUES ('sẵn sàng', 1), ('đang mượn', 2), ('đang giữ chỗ', 3),
             ('hư hỏng', 4), ('mất', 5), ('thanh lý', 6)) AS tt(tinh_trang, thu_tu)
LEFT JOIN BAN_SAO b ON b.tinh_trang = tt.tinh_trang
GROUP BY tt.tinh_trang, tt.thu_tu
ORDER BY tt.thu_tu;
GO

-- =====================================================================
-- FR36 | M10 | Thống kê lượt mượn (a) theo đối tượng độc giả và khoa/bộ môn/đơn vị công tác
-- Mô tả   : Mỗi dòng là một nhóm: đối tượng (sinh_vien theo khoa, giang_vien theo bo_mon,
--           nhan_vien_khac theo don_vi_cong_tac), số độc giả có mượn và số lượt mượn.
--           Một lượt mượn là một dòng CHI_TIET_PHIEU_MUON.
-- Đầu vào : @tu_ngay, @den_ngay (ngày mượn)
-- Bảng liên quan: CHI_TIET_PHIEU_MUON, PHIEU_MUON, SINH_VIEN, GIANG_VIEN, NHAN_VIEN_KHAC.
-- =====================================================================
DECLARE @tu_ngay date = '2026-01-01', @den_ngay date = '2026-12-31';

WITH luot AS (
    SELECT pm.ma_doc_gia, COUNT(*) AS so_luot
    FROM CHI_TIET_PHIEU_MUON ct
    JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
    WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
    GROUP BY pm.ma_doc_gia
)
SELECT 'sinh viên' AS doi_tuong, COALESCE(sv.khoa, '(chua ro)') AS don_vi,
       COUNT(*) AS so_doc_gia, SUM(l.so_luot) AS so_luot_muon
FROM luot l JOIN SINH_VIEN sv ON sv.ma_nguoi_dung = l.ma_doc_gia
GROUP BY sv.khoa
UNION ALL
SELECT 'giảng viên', COALESCE(gv.bo_mon, '(chua ro)'), COUNT(*), SUM(l.so_luot)
FROM luot l JOIN GIANG_VIEN gv ON gv.ma_nguoi_dung = l.ma_doc_gia
GROUP BY gv.bo_mon
UNION ALL
SELECT 'nhân viên khác', COALESCE(nk.don_vi_cong_tac, '(chua ro)'), COUNT(*), SUM(l.so_luot)
FROM luot l JOIN NHAN_VIEN_KHAC nk ON nk.ma_nguoi_dung = l.ma_doc_gia
GROUP BY nk.don_vi_cong_tac
ORDER BY doi_tuong, so_luot_muon DESC;
GO

-- =====================================================================
-- FR36 | M10 | Thống kê lượt mượn (b) theo thể loại
-- Mô tả   : Số lượt mượn của từng thể loại. Tài liệu thuộc nhiều thể loại (bảng THUOC)
--           được tính ở từng thể loại đó.
-- Đầu vào : @tu_ngay, @den_ngay (ngày mượn)
-- Bảng liên quan: CHI_TIET_PHIEU_MUON, PHIEU_MUON, THUOC, THE_LOAI.
-- =====================================================================
DECLARE @tu_ngay date = '2026-01-01', @den_ngay date = '2026-12-31';

SELECT tlo.ma_the_loai, tlo.ten_the_loai, COUNT(*) AS so_luot_muon
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN THUOC th      ON th.ma_tai_lieu = ct.ma_tai_lieu
JOIN THE_LOAI tlo  ON tlo.ma_the_loai = th.ma_the_loai
WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY tlo.ma_the_loai, tlo.ten_the_loai
ORDER BY so_luot_muon DESC, tlo.ma_the_loai;
GO
GO

-- ######################################################################
-- ##### NGUỒN: queries/tổng hơp.sql
-- ######################################################################

USE libms;
GO

-- QUERY 1: Tìm tài liệu theo tiêu đề, tác giả, từ khóa hoặc ISBN
DECLARE @tu_khoa NVARCHAR(100) = N'lập trình';

SELECT DISTINCT
    tl.ma_tai_lieu, tl.isbn, tl.tieu_de, tl.nam_xuat_ban,
    tl.lan_tai_ban, tl.so_trang, tl.ngon_ngu, tl.loai_tai_lieu,
    tl.trang_thai_phuc_vu, tl.gia_bia, tl.duong_dan_dien_tu, tl.ma_nxb
FROM TAI_LIEU tl
LEFT JOIN VIET v ON tl.ma_tai_lieu = v.ma_tai_lieu
LEFT JOIN TAC_GIA tg ON v.ma_tac_gia = tg.ma_tac_gia
LEFT JOIN TAI_LIEU_TU_KHOA tk ON tl.ma_tai_lieu = tk.ma_tai_lieu
WHERE
    @tu_khoa IS NULL
    OR tl.tieu_de COLLATE Vietnamese_CI_AI
        LIKE N'%' + @tu_khoa + N'%'
    OR CONCAT_WS(N' ', NULLIF(tg.ho, N''),
                      NULLIF(tg.ten_dem, N''),
                      NULLIF(tg.ten, N''))
        COLLATE Vietnamese_CI_AI LIKE N'%' + @tu_khoa + N'%'
    OR tk.tu_khoa COLLATE Vietnamese_CI_AI
        LIKE N'%' + @tu_khoa + N'%'
    OR tl.isbn COLLATE Vietnamese_CI_AI
        LIKE N'%' + @tu_khoa + N'%'
ORDER BY tl.nam_xuat_ban DESC, tl.tieu_de ASC;
GO


-- QUERY 2: Xem lịch sử mượn của một độc giả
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
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ma_doc_gia = @ma_doc_gia
ORDER BY pm.ngay_muon DESC, ct.ma_phieu_muon DESC, ct.stt ASC;
GO


-- QUERY 3: Tổng tiền nhập theo nhà cung cấp và tháng
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT
    ncc.ma_ncc,
    ncc.ten_ncc,
    YEAR(pn.ngay_nhap) AS nam,
    MONTH(pn.ngay_nhap) AS thang,
    COUNT(DISTINCT pn.ma_phieu_nhap) AS so_phieu_nhap,
    SUM(ct.so_luong) AS tong_so_cuon,
    SUM(ct.so_luong * ct.don_gia) AS tong_tien_nhap
FROM NHA_CUNG_CAP AS ncc
JOIN PHIEU_NHAP AS pn ON pn.ma_ncc = ncc.ma_ncc
JOIN CHI_TIET_PHIEU_NHAP AS ct
    ON ct.ma_phieu_nhap = pn.ma_phieu_nhap
WHERE pn.hinh_thuc_nhap = 'mua'
  AND pn.ngay_nhap BETWEEN @tu_ngay AND @den_ngay
GROUP BY ncc.ma_ncc, ncc.ten_ncc,
         YEAR(pn.ngay_nhap), MONTH(pn.ngay_nhap)
ORDER BY nam, thang, tong_tien_nhap DESC;
GO


-- QUERY 4: Tiền phạt theo tháng và loại, tách đã thu/chưa thu
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT
    YEAR(ngay_lap) AS nam,
    MONTH(ngay_lap) AS thang,
    loai_phat,
    COUNT(*) AS so_phieu,
    SUM(so_tien) AS tong_tien_phat,
    SUM(CASE WHEN trang_thai = 'đã thu'
             THEN so_tien ELSE 0 END) AS da_thu,
    SUM(CASE WHEN trang_thai = 'chưa thu'
             THEN so_tien ELSE 0 END) AS chua_thu
FROM PHIEU_PHAT
WHERE trang_thai <> 'đã hủy'
  AND ngay_lap BETWEEN @tu_ngay AND @den_ngay
GROUP BY YEAR(ngay_lap), MONTH(ngay_lap), loai_phat
ORDER BY nam, thang, loai_phat;
GO


-- QUERY 5: Tài liệu được mượn nhiều nhất trong từng thể loại
-- Giữ tất cả tài liệu đồng hạng cao nhất
DECLARE @tu_ngay  DATE = '2026-01-01';
DECLARE @den_ngay DATE = '2026-12-31';

SELECT
    tlo.ma_the_loai,
    tlo.ten_the_loai,
    tl.ma_tai_lieu,
    tl.tieu_de,
    COUNT(*) AS so_luot_muon
FROM CHI_TIET_PHIEU_MUON ct
JOIN PHIEU_MUON pm ON pm.ma_phieu_muon = ct.ma_phieu_muon
JOIN THUOC th ON th.ma_tai_lieu = ct.ma_tai_lieu
JOIN THE_LOAI tlo ON tlo.ma_the_loai = th.ma_the_loai
JOIN TAI_LIEU tl ON tl.ma_tai_lieu = ct.ma_tai_lieu
WHERE pm.ngay_muon BETWEEN @tu_ngay AND @den_ngay
GROUP BY tlo.ma_the_loai, tlo.ten_the_loai,
         tl.ma_tai_lieu, tl.tieu_de
HAVING COUNT(*) = (
    SELECT MAX(d.so_luot)
    FROM (
        SELECT
            th2.ma_the_loai,
            ct2.ma_tai_lieu,
            COUNT(*) AS so_luot
        FROM CHI_TIET_PHIEU_MUON ct2
        JOIN PHIEU_MUON pm2
            ON pm2.ma_phieu_muon = ct2.ma_phieu_muon
        JOIN THUOC th2 ON th2.ma_tai_lieu = ct2.ma_tai_lieu
        WHERE pm2.ngay_muon BETWEEN @tu_ngay AND @den_ngay
        GROUP BY th2.ma_the_loai, ct2.ma_tai_lieu
    ) AS d
    WHERE d.ma_the_loai = tlo.ma_the_loai
)
ORDER BY so_luot_muon DESC, tlo.ma_the_loai, tl.ma_tai_lieu;
GO
GO

-- Hết file: bật lại chế độ thực thi
SET NOEXEC OFF;
GO
