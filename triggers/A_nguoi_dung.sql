USE libms;
GO
-- =====================================================================
--  nhân viên nghỉ việc thì khóa tài khoản
-- =====================================================================
CREATE OR ALTER TRIGGER dbo.trg_nhan_vien_br21
ON dbo.NHAN_VIEN
AFTER INSERT, UPDATE
AS
BEGIN
  SET NOCOUNT ON;

  IF NOT UPDATE(trang_thai_lam_viec) RETURN;

  UPDATE nd
  SET    nd.trang_thai_tai_khoan = 'khóa'
  FROM   dbo.NGUOI_DUNG AS nd
  JOIN   inserted       AS i ON i.ma_nguoi_dung = nd.ma_nguoi_dung
  LEFT JOIN deleted     AS d ON d.ma_nguoi_dung = i.ma_nguoi_dung   -- NULL khi INSERT
  WHERE  i.trang_thai_lam_viec = 'nghỉ việc'
    AND (d.ma_nguoi_dung IS NULL OR d.trang_thai_lam_viec <> 'nghỉ việc')
    AND  nd.trang_thai_tai_khoan <> 'khóa';                          -- khóa rồi thì bỏ qua
END
GO

-- =====================================================================
-- QUAN_LY không tạo chu trình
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
