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
