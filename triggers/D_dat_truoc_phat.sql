USE libms;
GO
-- 2.2.a BR17/19/35: xét toàn bộ tập deleted và inserted.
CREATE OR ALTER TRIGGER dbo.trg_d_phieu_phat ON dbo.PHIEU_PHAT AFTER INSERT,UPDATE,DELETE AS
  BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted WHERE trang_thai='đã thu')
    BEGIN
      IF NOT EXISTS(SELECT 1 FROM inserted) THROW 50019,N'BR19: Không xóa phiếu đã thu.',1;
      THROW 50017,N'BR17: Không sửa phiếu đã thu.',1;
    END;
    IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.ma_phieu_phat=i.ma_phieu_phat
      WHERE d.ma_phieu_phat IS NULL AND i.trang_thai<>'chưa thu') THROW 50035,N'BR35: Phiếu mới phải chưa thu.',1;
    IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phieu_phat=i.ma_phieu_phat
      WHERE d.trang_thai='đã hủy' AND i.trang_thai<>'đã hủy') THROW 50035,N'BR35: Không mở lại phiếu đã hủy.',1;
    IF UPDATE(ma_phieu_phat) AND EXISTS(SELECT 1 FROM deleted) AND EXISTS(SELECT 1 FROM inserted)
      THROW 50001,N'BR01: Không đổi mã phiếu.',1;
  END
GO

CREATE OR ALTER TRIGGER dbo.trg_d_danh_gia ON dbo.DANH_GIA AFTER INSERT,UPDATE AS
  BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM inserted i WHERE NOT EXISTS(
      SELECT 1 FROM PHIEU_MUON m JOIN CHI_TIET_PHIEU_MUON c ON c.ma_phieu_muon=m.ma_phieu_muon
        JOIN TAI_LIEU tl ON tl.ma_tai_lieu=c.ma_tai_lieu
        WHERE m.ma_doc_gia=i.ma_doc_gia AND c.ma_tai_lieu=i.ma_tai_lieu AND tl.loai_tai_lieu<>'e-book'))
      THROW 50018,N'BR18: Chỉ được đánh giá tài liệu đã mượn.',1;
  END
GO
