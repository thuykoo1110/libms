USE libms;
GO
CREATE OR ALTER PROCEDURE dbo.sp_d_kiem_tra_nhan_vien
 @nv varchar(10)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
IF NOT EXISTS(SELECT 1 FROM NHAN_VIEN WHERE ma_nguoi_dung=@nv AND trang_thai_lam_viec='đang làm')
   THROW 50021,N'BR21: Nhân viên phải đang làm việc.',1;
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_dat_truoc
 @dt varchar(10), @dg varchar(10), @tl varchar(10)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR05/10/13. Không xét hạn mức mượn BR06 khi đặt trước.
  IF NULLIF(TRIM(@dt),'') IS NULL THROW 50001,N'BR01: Thiếu mã đặt trước.',1;
  IF NOT EXISTS(SELECT 1 FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl AND loai_tai_lieu<>'e-book' AND trang_thai_phuc_vu='đang phục vụ')
   THROW 50013,N'BR13: Tài liệu không nhận đặt trước.',1;
  IF NOT EXISTS(SELECT 1 FROM NGUOI_DUNG n JOIN THE_THU_VIEN t ON t.ma_doc_gia=n.ma_nguoi_dung WHERE n.ma_nguoi_dung=@dg AND n.trang_thai_tai_khoan='hoạt động'
   AND t.trang_thai='hoạt động' AND CAST(GETDATE() AS date) BETWEEN t.ngay_cap AND t.ngay_het_han) THROW 50005,N'BR05: Kiểm tra thẻ và tài khoản.',1;
  DECLARE @nguong decimal(18,4)=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('NGUONG_NO_PHAT','tất cả'));
  IF @nguong IS NULL OR @nguong<0 THROW 50028,N'BR28: Kiểm tra ngưỡng nợ.',1;
  IF dbo.fn_tong_no_phat(@dg)>@nguong OR EXISTS(SELECT 1 FROM PHIEU_MUON m JOIN CHI_TIET_PHIEU_MUON c ON c.ma_phieu_muon=m.ma_phieu_muon
   WHERE m.ma_doc_gia=@dg AND c.ngay_tra_thuc_te IS NULL AND c.han_tra<CAST(GETDATE() AS date)) THROW 50010,N'BR10: Có sách quá hạn hoặc nợ vượt ngưỡng.',1;
  IF EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_doc_gia=@dg AND ma_tai_lieu=@tl AND trang_thai IN ('đang chờ','sẵn sàng nhận'))
   OR EXISTS(SELECT 1 FROM PHIEU_MUON m JOIN CHI_TIET_PHIEU_MUON c ON c.ma_phieu_muon=m.ma_phieu_muon WHERE m.ma_doc_gia=@dg AND c.ma_tai_lieu=@tl AND c.ngay_tra_thuc_te IS NULL)
   THROW 50013,N'BR13: Đang mượn hoặc đã đặt tài liệu.',1;
  IF EXISTS(SELECT 1 FROM BAN_SAO b JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND k.loai_khu_vuc='mượn về' AND b.tinh_trang='sẵn sàng')
   OR NOT EXISTS(SELECT 1 FROM BAN_SAO b JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND k.loai_khu_vuc='mượn về' AND b.tinh_trang IN ('đang mượn','đang giữ chỗ'))
   THROW 50013,N'BR13: Còn bản sẵn sàng hoặc không có bản lưu thông.',1;
  INSERT DAT_TRUOC(ma_dat_truoc,ma_doc_gia,ma_tai_lieu,ngay_dat) VALUES(@dt,@dg,@tl,GETDATE());
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_phan_bo_ban_sao
 @tl varchar(10), @stt smallint, @luc datetime=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR12/14/30. Khóa từng tài liệu để hai quầy không cấp cùng một vị trí.
  DECLARE @pv varchar(20),@tt varchar(20),@khu varchar(20),@dt varchar(10),@dat datetime;
  SELECT @pv=trang_thai_phuc_vu FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl;
  SELECT @tt=b.tinh_trang,@khu=k.loai_khu_vuc FROM BAN_SAO b WITH(UPDLOCK,HOLDLOCK) JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND b.so_thu_tu_ban_sao=@stt;
  IF @tt IS NULL OR @tt NOT IN ('sẵn sàng','đang giữ chỗ') THROW 50012,N'BR12: Bản sao chưa sẵn sàng phân bổ.',1;
  IF EXISTS(SELECT 1 FROM DAT_TRUOC WHERE ma_tai_lieu_giu_cho=@tl AND so_thu_tu_giu_cho=@stt AND trang_thai='sẵn sàng nhận')
  BEGIN
   IF @tt<>'đang giữ chỗ' THROW 50030,N'BR30: Trạng thái bản sao và giữ chỗ không khớp.',1;
  END
  ELSE
  BEGIN
   IF @tt='đang giữ chỗ' UPDATE BAN_SAO SET tinh_trang='sẵn sàng' WHERE ma_tai_lieu=@tl AND so_thu_tu_ban_sao=@stt;
   IF @khu='mượn về' AND @pv='đang phục vụ'
    SELECT TOP(1) @dt=ma_dat_truoc,@dat=ngay_dat FROM DAT_TRUOC WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl AND trang_thai='đang chờ' ORDER BY ngay_dat,ma_dat_truoc;
   IF @dt IS NOT NULL
   BEGIN
    DECLARE @ngay int=TRY_CONVERT(int,dbo.fn_lay_tham_so('SO_NGAY_GIU_CHO','tất cả'));
    IF @ngay IS NULL OR @ngay<=0 THROW 50028,N'BR28: Kiểm tra số ngày giữ chỗ.',1;
    SET @luc=COALESCE(@luc,GETDATE());
    IF @luc<@dat THROW 50030,N'BR30: Phân bổ trước ngày đặt.',1;
    UPDATE DAT_TRUOC SET trang_thai='sẵn sàng nhận',han_nhan=DATEADD(day,@ngay,@luc),ma_tai_lieu_giu_cho=@tl,so_thu_tu_giu_cho=@stt WHERE ma_dat_truoc=@dt;
    UPDATE BAN_SAO SET tinh_trang='đang giữ chỗ' WHERE ma_tai_lieu=@tl AND so_thu_tu_ban_sao=@stt;
   END;
  END;
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_huy_dat_truoc
 @dt varchar(10), @dg varchar(10)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR14: chủ yêu cầu hủy; nếu đã giữ bản, chuyển cho người kế tiếp.
  DECLARE @tl varchar(10),@lock varchar(10),@tt varchar(20),@stt smallint;
  SELECT @tl=ma_tai_lieu FROM DAT_TRUOC WHERE ma_dat_truoc=@dt;
  SELECT @lock=ma_tai_lieu FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl;
  SELECT @tt=trang_thai,@stt=so_thu_tu_giu_cho FROM DAT_TRUOC WITH(UPDLOCK,HOLDLOCK) WHERE ma_dat_truoc=@dt AND ma_doc_gia=@dg;
  IF @tt IS NULL OR @tt NOT IN ('đang chờ','sẵn sàng nhận') THROW 50014,N'BR14: Sai chủ yêu cầu hoặc yêu cầu đã kết thúc.',1;
  UPDATE DAT_TRUOC SET trang_thai='đã hủy' WHERE ma_dat_truoc=@dt;
  IF @tt='sẵn sàng nhận' EXEC dbo.sp_phan_bo_ban_sao @tl,@stt;
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_lap_phieu_phat
 @pp varchar(10), @pm varchar(10), @stt smallint, @loai varchar(20), @muc_hu_hong decimal(12,0), @nv varchar(10)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- FR18. BR15/16/27/29/33/34. Bên gọi ghi nhận trả trước, trong cùng giao dịch.
  EXEC dbo.sp_d_kiem_tra_nhan_vien @nv;
  DECLARE @dg varchar(10),@gia decimal(12,0),@han date,@tra date,@tt varchar(20);
  SELECT @dg=m.ma_doc_gia,@gia=t.gia_bia,@han=c.han_tra,@tra=c.ngay_tra_thuc_te,@tt=c.tinh_trang_khi_tra
   FROM CHI_TIET_PHIEU_MUON c WITH(UPDLOCK,HOLDLOCK) JOIN PHIEU_MUON m ON m.ma_phieu_muon=c.ma_phieu_muon
   JOIN TAI_LIEU t ON t.ma_tai_lieu=c.ma_tai_lieu WHERE c.ma_phieu_muon=@pm AND c.stt=@stt;
  IF @dg IS NULL OR NULLIF(TRIM(@pp),'') IS NULL THROW 50001,N'BR01: Kiểm tra mã phiếu và dòng mượn.',1;
  IF @dg=@nv THROW 50034,N'BR34: Không tự xử lý phạt của mình.',1;
  IF @tra IS NULL THROW 50029,N'BR29: Chưa trả hoặc báo mất, chỉ tính phạt tạm.',1;
  IF @gia IS NULL THROW 50030,N'BR30: Thiếu giá bìa.',1;
  IF @loai IS NULL OR @loai NOT IN ('quá hạn','hư hỏng','mất') THROW 50001,N'BR01: Loại phạt không hợp lệ.',1;
  IF EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND loai_phat=@loai)
   THROW 50027,N'BR27: Dòng mượn đã có phiếu cùng loại.',1;
  DECLARE @ngay decimal(18,4)=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('MUC_PHAT_QUA_HAN','tất cả')),
          @ty_le decimal(18,4)=TRY_CONVERT(decimal(18,4),dbo.fn_lay_tham_so('TY_LE_PHAT_MAT','tất cả'));
  IF @ngay IS NULL OR @ngay<=0 OR @ty_le IS NULL OR @ty_le<100 THROW 50028,N'BR28: Kiểm tra tham số phạt.',1;
  DECLARE @tran decimal(18,0)=ROUND(@gia*@ty_le/100,0), @tre decimal(18,0), @tien decimal(18,0);
  SET @tre=CASE WHEN @tra<=@han THEN 0 WHEN DATEDIFF(day,@han,@tra)*@ngay>@gia THEN @gia ELSE DATEDIFF(day,@han,@tra)*@ngay END;
  IF (@loai='mất' AND @tt<>'mất') OR (@loai<>'mất' AND @tt='mất') OR EXISTS(SELECT 1 FROM PHIEU_PHAT
   WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND trang_thai<>'đã hủy'
   AND ((@loai='mất' AND loai_phat<>'mất') OR (@loai<>'mất' AND loai_phat='mất')))
   THROW 50027,N'BR27: Phạt mất không đi kèm phạt khác.',1;
  IF @loai='mất' SET @tien=@tran;
  ELSE IF @loai='quá hạn'
  BEGIN
   IF @tre<=0 THROW 50015,N'BR15: Không phát sinh quá hạn.',1;
   IF EXISTS(SELECT 1 FROM PHIEU_PHAT WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND loai_phat='hư hỏng' AND trang_thai<>'đã hủy' AND so_tien+@tre>@tran)
    THROW 50016,N'BR16: Tổng phạt vượt trần.',1;
   SET @tien=@tre;
  END
  ELSE
  BEGIN
   IF @tt<>'hư hỏng' OR @muc_hu_hong IS NULL OR @muc_hu_hong<0 THROW 50016,N'BR16: Kiểm tra mức và tình trạng hư hỏng.',1;
   DECLARE @da_lap decimal(18,0)=(SELECT SUM(so_tien) FROM PHIEU_PHAT WHERE ma_phieu_muon=@pm AND stt_chi_tiet=@stt AND loai_phat='quá hạn' AND trang_thai<>'đã hủy');
   IF @tre>0 AND @da_lap IS NULL THROW 50016,N'BR16: Lập phiếu quá hạn trước phiếu hư hỏng.',1;
   SELECT @tien=MIN(v) FROM (VALUES (@muc_hu_hong),(@gia),(@tran-COALESCE(@da_lap,0))) x(v);
   IF @tien<0 THROW 50016,N'BR16: Tổng phạt vượt trần.',1;
  END;
  INSERT PHIEU_PHAT(ma_phieu_phat,loai_phat,so_tien,ngay_lap,ma_phieu_muon,stt_chi_tiet) VALUES(@pp,@loai,@tien,GETDATE(),@pm,@stt);
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_thu_phat
 @pp varchar(10), @nv varchar(10), @pt varchar(20)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
EXEC dbo.sp_d_kiem_tra_nhan_vien @nv;
  DECLARE @tt varchar(20),@dg varchar(10);
  SELECT @tt=p.trang_thai,@dg=m.ma_doc_gia FROM PHIEU_PHAT p WITH(UPDLOCK,HOLDLOCK) JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon WHERE p.ma_phieu_phat=@pp;
  IF @dg=@nv THROW 50034,N'BR34: Không tự xử lý phiếu của mình.',1;
  IF @tt IS NULL OR @tt<>'chưa thu' THROW 50017,N'BR17: Chỉ thu phiếu chưa thu.',1;
  IF @pt IS NULL OR @pt NOT IN ('tiền mặt','chuyển khoản') THROW 50030,N'BR30: Kiểm tra phương thức thu.',1;
  UPDATE PHIEU_PHAT SET trang_thai='đã thu',ngay_thu=GETDATE(),phuong_thuc_thu=@pt,ma_nv_thu=@nv WHERE ma_phieu_phat=@pp;
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_huy_phieu_phat
 @pp varchar(10), @nv varchar(10), @ly_do varchar(255)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
EXEC dbo.sp_d_kiem_tra_nhan_vien @nv;
  DECLARE @tt varchar(20),@dg varchar(10);
  SELECT @tt=p.trang_thai,@dg=m.ma_doc_gia FROM PHIEU_PHAT p WITH(UPDLOCK,HOLDLOCK) JOIN PHIEU_MUON m ON m.ma_phieu_muon=p.ma_phieu_muon WHERE p.ma_phieu_phat=@pp;
  IF @dg=@nv THROW 50034,N'BR34: Không tự xử lý phiếu của mình.',1;
  IF @tt IS NULL OR @tt<>'chưa thu' OR NULLIF(TRIM(@ly_do),'') IS NULL THROW 50035,N'BR35: Chỉ hủy phiếu chưa thu, cần lý do.',1;
  UPDATE PHIEU_PHAT SET trang_thai='đã hủy',ly_do_huy=TRIM(@ly_do) WHERE ma_phieu_phat=@pp;
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_danh_gia
 @dg varchar(10), @tl varchar(10), @sao tinyint, @binh_luan varchar(max)
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR18/26. Trigger kiểm tra lịch sử cả khi INSERT trực tiếp.
  IF @sao IS NULL OR @sao NOT BETWEEN 1 AND 5 THROW 50002,N'BR02: Chọn từ 1 đến 5 sao.',1;
  IF NOT EXISTS(SELECT 1 FROM TAI_LIEU WHERE ma_tai_lieu=@tl AND loai_tai_lieu<>'e-book') THROW 50026,N'BR26: Tài liệu không phù hợp.',1;
  UPDATE DANH_GIA WITH(UPDLOCK,HOLDLOCK) SET so_sao=@sao,binh_luan=@binh_luan,ngay_danh_gia=GETDATE() WHERE ma_doc_gia=@dg AND ma_tai_lieu=@tl;
  IF @@ROWCOUNT=0 INSERT DANH_GIA(ma_doc_gia,ma_tai_lieu,so_sao,binh_luan,ngay_danh_gia) VALUES(@dg,@tl,@sao,@binh_luan,GETDATE());
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_quan_tri_them_tham_so
 @nv varchar(10), @ma varchar(30), @pv varchar(20), @gt varchar(20), @dv varchar(30)=NULL, @mo_ta varchar(255)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- 2.1.a, FR37/M11. Khóa ghép gồm mã và phạm vi.
  IF NOT EXISTS(SELECT 1 FROM NHAN_VIEN n JOIN NGUOI_DUNG u ON u.ma_nguoi_dung=n.ma_nguoi_dung WHERE u.trang_thai_tai_khoan='hoạt động' AND n.ma_nguoi_dung=@nv AND chuc_vu='quản trị viên' AND trang_thai_lam_viec='đang làm')
   THROW 50021,N'BR21: Chỉ quản trị viên đang làm được thêm tham số.',1;
  IF NULLIF(TRIM(@ma),'') IS NULL OR NULLIF(TRIM(@gt),'') IS NULL OR @pv IS NULL OR @pv NOT IN ('tất cả','sinh viên','giảng viên','nhân viên khác','ca sáng','ca chiều','ca tối')
   THROW 50028,N'BR28: Kiểm tra mã, giá trị và phạm vi.',1;
  IF @ma IN ('SO_CUON_TOI_DA','SO_NGAY_MUON','SO_LAN_GIA_HAN_TOI_DA') AND @pv NOT IN ('sinh viên','giảng viên','nhân viên khác')
   THROW 50028,N'BR28: Quy định mượn áp dụng theo nhóm độc giả.',1;
  IF @ma IN ('MUC_PHAT_QUA_HAN','TY_LE_PHAT_MAT','NGUONG_NO_PHAT','SO_NGAY_GIU_CHO','SO_KHU_VUC_TOI_DA_MOI_CA','THOI_HAN_THE') AND @pv<>'tất cả'
   THROW 50028,N'BR28: Tham số dùng chung cần phạm vi "tất cả".',1;
  IF @ma IN ('GIO_BAT_DAU','GIO_KET_THUC')
  BEGIN
   IF @pv NOT IN ('ca sáng','ca chiều','ca tối') OR TRY_CONVERT(time(0),@gt) IS NULL OR
    (@gt NOT LIKE '[0-9][0-9]:[0-9][0-9]' AND @gt NOT LIKE '[0-9][0-9]:[0-9][0-9]:[0-9][0-9]')
    THROW 50028,N'BR28: Kiểm tra phạm vi ca và định dạng giờ.',1;
  END
  ELSE
  BEGIN
   DECLARE @so decimal(24,8)=TRY_CONVERT(decimal(24,8),@gt);
   IF @so IS NULL OR @gt LIKE '%[^0-9.]%' OR @gt LIKE '.%' OR @gt LIKE '%.' OR @gt LIKE '%.%.%' OR (@ma='TY_LE_PHAT_MAT' AND @so<100)
    THROW 50028,N'BR28: Giá trị số sai hoặc tỷ lệ phạt mất dưới 100%.',1;
   IF @ma IN ('SO_CUON_TOI_DA','SO_NGAY_MUON','SO_NGAY_GIU_CHO','THOI_HAN_THE','SO_KHU_VUC_TOI_DA_MOI_CA','SO_LAN_GIA_HAN_TOI_DA') AND (@gt LIKE '%.%' OR (@so=0 AND @ma<>'SO_LAN_GIA_HAN_TOI_DA'))
    THROW 50028,N'BR28: Kiểm tra giá trị nguyên của hạn mức.',1;
   IF @ma='MUC_PHAT_QUA_HAN' AND @so<=0 THROW 50028,N'BR28: Mức phạt phải dương.',1;
  END;
  IF EXISTS(SELECT 1 FROM THAM_SO_HE_THONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_tham_so=@ma AND pham_vi_ap_dung=@pv) THROW 50001,N'BR01: Trùng mã và phạm vi.',1;
  INSERT THAM_SO_HE_THONG(ma_tham_so,pham_vi_ap_dung,gia_tri,don_vi,mo_ta) VALUES(@ma,@pv,@gt,@dv,@mo_ta);
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_d_huy_dat_truoc_he_thong
 @dg varchar(10)=NULL, @tl varchar(10)=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 DECLARE @own bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
 BEGIN TRY
  IF @own=1 BEGIN TRAN;
-- BR14. Hook A/B gọi sau khi khóa tài khoản hoặc ngừng lưu thông.
  IF (@dg IS NULL AND @tl IS NULL) OR (@dg IS NOT NULL AND @tl IS NOT NULL) THROW 50014,N'BR14: Chọn đúng một bộ lọc.',1;
  IF @dg IS NOT NULL AND NOT EXISTS(SELECT 1 FROM NGUOI_DUNG WITH(UPDLOCK,HOLDLOCK) WHERE ma_nguoi_dung=@dg AND trang_thai_tai_khoan='khóa') THROW 50014,N'BR14: Tài khoản còn hoạt động.',1;
  IF @tl IS NOT NULL AND EXISTS(SELECT 1 FROM TAI_LIEU WITH(UPDLOCK,HOLDLOCK) WHERE ma_tai_lieu=@tl AND trang_thai_phuc_vu='đang phục vụ')
   AND EXISTS(SELECT 1 FROM BAN_SAO b JOIN KHU_VUC k ON k.ma_khu_vuc=b.ma_khu_vuc WHERE b.ma_tai_lieu=@tl AND k.loai_khu_vuc='mượn về' AND b.tinh_trang IN ('sẵn sàng','đang mượn','đang giữ chỗ'))
   THROW 50014,N'BR14: Tài liệu còn lưu thông.',1;
  DECLARE @copies table(tl varchar(10),stt smallint);
  UPDATE DAT_TRUOC SET trang_thai='đã hủy' OUTPUT deleted.ma_tai_lieu,deleted.so_thu_tu_giu_cho INTO @copies
   WHERE trang_thai IN ('đang chờ','sẵn sàng nhận') AND (@dg IS NULL OR ma_doc_gia=@dg) AND (@tl IS NULL OR ma_tai_lieu=@tl);
  DECLARE @title varchar(10),@stt smallint;
  WHILE EXISTS(SELECT 1 FROM @copies WHERE stt IS NOT NULL)
  BEGIN
   SELECT TOP(1) @title=tl,@stt=stt FROM @copies WHERE stt IS NOT NULL ORDER BY tl,stt;
   IF EXISTS(SELECT 1 FROM BAN_SAO WHERE ma_tai_lieu=@title AND so_thu_tu_ban_sao=@stt AND tinh_trang IN ('sẵn sàng','đang giữ chỗ')) EXEC dbo.sp_phan_bo_ban_sao @title,@stt;
   DELETE FROM @copies WHERE tl=@title AND stt=@stt;
  END;
  IF @own=1 COMMIT;
 END TRY
 BEGIN CATCH
  IF @own=1 AND XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END
GO
