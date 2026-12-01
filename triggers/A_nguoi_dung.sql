USE libms;
GO
-- =====================================================================
-- Trigger trên NHAN_VIEN: nhân viên nghỉ việc thì khóa tài khoản
--
--    Khi nào chạy : sau INSERT hoặc UPDATE trên NHAN_VIEN, và chỉ làm việc
--                   khi câu lệnh có đụng tới cột trang_thai_lam_viec.
--    Làm gì       : với mỗi nhân viên VỪA CHUYỂN sang 'nghi_viec' (trước đó
--                   chưa nghỉ, hoặc là dòng mới thêm), đặt
--                   NGUOI_DUNG.trang_thai_tai_khoan = 'khoa'.
--    Ảnh hưởng    : 2 bảng (NHAN_VIEN là bảng bị sửa, NGUOI_DUNG là bảng
--                   bị trigger cập nhật).
-- =====================================================================
CREATE OR ALTER TRIGGER dbo.trg_nhan_vien_br21
ON dbo.NHAN_VIEN
AFTER INSERT, UPDATE
AS
BEGIN
  SET NOCOUNT ON;

  IF NOT UPDATE(trang_thai_lam_viec) RETURN;

  UPDATE nd
  SET    nd.trang_thai_tai_khoan = 'khoa'
  FROM   dbo.NGUOI_DUNG AS nd
  JOIN   inserted       AS i ON i.ma_nguoi_dung = nd.ma_nguoi_dung
  LEFT JOIN deleted     AS d ON d.ma_nguoi_dung = i.ma_nguoi_dung   -- NULL khi INSERT
  WHERE  i.trang_thai_lam_viec = 'nghi_viec'
    AND (d.ma_nguoi_dung IS NULL OR d.trang_thai_lam_viec <> 'nghi_viec')
    AND  nd.trang_thai_tai_khoan <> 'khoa';                          -- khóa rồi thì bỏ qua
END
GO

-- =====================================================================
-- 2. Trigger trên NHAN_VIEN (BR22): QUAN_LY không tạo chu trình
--
--    Khi nào chạy : sau INSERT hoặc UPDATE trên NHAN_VIEN, chỉ làm việc khi
--                   câu lệnh có đụng tới cột ma_nguoi_quan_ly.
--    Làm gì       : với mỗi nhân viên vừa được gán người quản lý, đi LÊN
--                   dọc chuỗi quản lý (người quản lý, rồi người quản lý của
--                   người đó, ...). Nếu gặp lại chính nhân viên xuất phát
--                   thì có chu trình, từ chối bằng THROW 50022.
--    Phân công với CHECK: tự quản lý mình (ma_nguoi_quan_ly = ma_nguoi_dung)
--                   đã bị chk_nhan_vien_khong_tu_quan_ly chặn khi khai báo
--                   bảng. CHECK chỉ nhìn được một dòng nên không bắt được
--                   chu trình nhiều cấp; đó là phần của trigger này.
--    Vì sao AFTER : lúc trigger chạy, bảng NHAN_VIEN đã mang trạng thái
--                   MỚI, nên đi lên chuỗi là đi trên dữ liệu sau khi sửa.
--                   Cách này đúng cả khi một câu UPDATE sửa nhiều dòng cùng
--                   lúc (ví dụ đổi chỗ hai người quản lý cho nhau): chỉ cần
--                   trạng thái cuối không có chu trình là hợp lệ.
-- =====================================================================
CREATE OR ALTER TRIGGER dbo.trg_nhan_vien_br22
ON dbo.NHAN_VIEN
AFTER INSERT, UPDATE
AS
BEGIN
  SET NOCOUNT ON;

  IF NOT UPDATE(ma_nguoi_quan_ly) RETURN;

  DECLARE @co_chu_trinh INT = 0;

  ;WITH LenTren AS (
      -- goc = nhân viên vừa sửa, cha = người quản lý của họ
      SELECT i.ma_nguoi_dung     AS goc,
              i.ma_nguoi_quan_ly  AS cha,
              1                   AS cap
      FROM   inserted AS i
      WHERE  i.ma_nguoi_quan_ly IS NOT NULL

      UNION ALL

      -- Đi lên một cấp: cha mới = người quản lý của cha hiện tại
      SELECT l.goc,
              nv.ma_nguoi_quan_ly,
              l.cap + 1
      FROM   LenTren AS l
      JOIN   dbo.NHAN_VIEN AS nv ON nv.ma_nguoi_dung = l.cha
      WHERE  nv.ma_nguoi_quan_ly IS NOT NULL   -- tới đỉnh cây thì dừng
        AND  l.cha <> l.goc                    -- đã quay về chính mình thì dừng
        AND  l.cap < 50
  )
  SELECT @co_chu_trinh = 1
  FROM   LenTren
  WHERE  cha = goc;                            -- gặp lại nhân viên xuất phát

  IF @co_chu_trinh = 1
  BEGIN
      IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
      THROW 50022, N'BR22: Người quản lý không được là chính nhân viên đó hoặc cấp dưới của họ (chu trình QUAN_LY).', 1;
  END
END
GO
