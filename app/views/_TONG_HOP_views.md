# FILE TỔNG HỢP thư mục `app/views/` (chỉ để tra cứu bằng Ctrl+F)

Bản chép lại từ các file gốc, ứng dụng không nạp file này.

## Danh sách file

- bao-cao.ejs
- ca-nhan.ejs
- chua-lam.ejs
- dang-nhap.ejs
- doi-mat-khau.ejs
- ky-cau-hinh.ejs
- ky-dang-ky.ejs
- linh-m05.ejs
- linh-m06.ejs
- linh-m08.ejs
- loi.ejs
- partials/cuoi.ejs
- partials/dau.ejs
- tra-cuu.ejs
- trang-chu.ejs

## NGUỒN: app/views/bao-cao.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Báo cáo thống kê (M10)</h1>

<div style="display:flex;flex-wrap:wrap;gap:1rem;margin-bottom:1rem">
  <form method="get" action="/bao-cao" class="the" style="flex:2;min-width:300px;display:flex;flex-wrap:wrap;gap:.75rem;align-items:flex-end">
    <label style="margin:0">
      Từ ngày
      <input type="date" name="tu_ngay" value="<%= tuNgay %>" required style="display:block;margin-top:.25rem">
    </label>
    <label style="margin:0">
      Đến ngày
      <input type="date" name="den_ngay" value="<%= denNgay %>" required style="display:block;margin-top:.25rem">
    </label>
    <button type="submit" style="margin-top:0">Lọc báo cáo</button>
  </form>

  <form method="post" action="/bao-cao/het-han-giu-cho" class="the" style="flex:1;min-width:260px;display:flex;flex-wrap:wrap;gap:.75rem;align-items:flex-end">
    <label style="margin:0;flex:1">
      Xử lý hết hạn giữ chỗ (<code>sp_het_han_giu_cho</code>)
      <input type="date" name="ngay_xet" value="<%= denNgay %>" style="display:block;width:100%;margin-top:.25rem">
    </label>
    <button type="submit" style="margin-top:0" onclick="return confirm('Chạy thủ tục xử lý hết hạn giữ chỗ?')">Chạy thủ tục</button>
  </form>
</div>

<h2>1. Top tài liệu mượn nhiều nhất theo thể loại (FR31)</h2>
<% if (topMuonTheoTheLoai.length === 0) { %>
  <p class="chua-lam">Không có dữ liệu mượn trong khoảng thời gian này.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Thể loại</th>
      <th>Mã tài liệu</th>
      <th>Tiêu đề</th>
      <th>Số lượt mượn</th>
    </tr>
  </thead>
  <tbody>
    <% for (const r of topMuonTheoTheLoai) { %>
    <tr>
      <td><%= r.ten_the_loai %> (<%= r.ma_the_loai %>)</td>
      <td><%= r.ma_tai_lieu %></td>
      <td><strong><%= r.tieu_de %></strong></td>
      <td><strong><%= r.so_luot_muon %></strong></td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<h2>2. Độc giả đang có sách quá hạn (FR32)</h2>
<% if (docGiaQuaHan.length === 0) { %>
  <p class="chua-lam">Hiện không có độc giả nào đang quá hạn trả sách.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Mã độc giả</th>
      <th>Họ tên</th>
      <th>Số cuốn quá hạn</th>
      <th>Trễ nhiều nhất (ngày)</th>
      <th>Phạt tạm tính</th>
    </tr>
  </thead>
  <tbody>
    <% for (const r of docGiaQuaHan) { %>
    <tr>
      <td><%= r.ma_doc_gia %></td>
      <td><%= r.ho_ten %></td>
      <td><%= r.so_cuon_qua_han %></td>
      <td><%= r.so_ngay_tre_nhieu_nhat %></td>
      <td><strong><%= Number(r.phat_tam_tinh || 0).toLocaleString('vi-VN') %> đ</strong></td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<h2>3. Tiền phạt theo tháng và loại phạt (FR33)</h2>
<% if (tienPhatTheoThang.length === 0) { %>
  <p class="chua-lam">Không có phiếu phạt nào trong khoảng thời gian này.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Tháng</th>
      <th>Loại phạt</th>
      <th>Số phiếu</th>
      <th>Tổng phạt</th>
      <th>Đã thu</th>
      <th>Chưa thu</th>
    </tr>
  </thead>
  <tbody>
    <% for (const r of tienPhatTheoThang) { %>
    <tr>
      <td><%= String(r.thang).slice(0, 7) %></td>
      <td><%= r.loai_phat %></td>
      <td><%= r.so_phieu %></td>
      <td><%= Number(r.tong_phat || 0).toLocaleString('vi-VN') %> đ</td>
      <td><%= Number(r.da_thu || 0).toLocaleString('vi-VN') %> đ</td>
      <td><%= Number(r.chua_thu || 0).toLocaleString('vi-VN') %> đ</td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<h2>4. Tổng tiền nhập theo nhà cung cấp và tháng (FR34)</h2>
<% if (tienNhapTheoNcc.length === 0) { %>
  <p class="chua-lam">Không có phiếu nhập nào trong khoảng thời gian này.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Tháng</th>
      <th>Nhà cung cấp</th>
      <th>Số phiếu nhập</th>
      <th>Tổng số lượng</th>
      <th>Tổng tiền nhập</th>
    </tr>
  </thead>
  <tbody>
    <% for (const r of tienNhapTheoNcc) { %>
    <tr>
      <td><%= String(r.thang).slice(0, 7) %></td>
      <td><%= r.ten_ncc %> (<%= r.ma_ncc %>)</td>
      <td><%= r.so_phieu_nhap %></td>
      <td><%= r.tong_so_luong %></td>
      <td><strong><%= Number(r.tong_tien_nhap || 0).toLocaleString('vi-VN') %> đ</strong></td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<h2>5. Lượt mượn theo đối tượng độc giả và đơn vị (FR36)</h2>
<% if (luotMuonTheoDoiTuong.length === 0) { %>
  <p class="chua-lam">Không có dữ liệu mượn trong khoảng thời gian này.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Đối tượng</th>
      <th>Khoa / Bộ môn / Đơn vị</th>
      <th>Số lượt mượn</th>
      <th>Số phiếu mượn</th>
      <th>Số độc giả</th>
    </tr>
  </thead>
  <tbody>
    <% for (const r of luotMuonTheoDoiTuong) { %>
    <tr>
      <td><%= r.loai_doc_gia %></td>
      <td><%= r.don_vi %></td>
      <td><strong><%= r.so_luot_muon %></strong></td>
      <td><%= r.so_phieu_muon %></td>
      <td><%= r.so_doc_gia_muon %></td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/ca-nhan.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Trang cá nhân (M04)</h1>

<% if (thongTin) { %>
<div class="luoi">
  <div class="the">
    <strong><%= thongTin.ho_ten %></strong>
    <small>Mã độc giả: <%= thongTin.ma_nguoi_dung %> · <%= thongTin.loai_doc_gia || 'Độc giả' %></small>
    <small>Email: <%= thongTin.email || '—' %></small>
  </div>
  <div class="the">
    <strong>Thẻ thư viện: <%= thongTin.so_the || 'Chưa cấp' %></strong>
    <small>Trạng thái: <span class="nhan"><%= thongTin.trang_thai_the || '—' %></span></small>
    <small>Hạn thẻ: <%= thongTin.ngay_het_han || '—' %></small>
  </div>
  <div class="the">
    <strong>Đang mượn: <%= thongTin.so_sach_dang_muon ?? 0 %> cuốn</strong>
    <small>Nợ phạt chưa thu: <%= Number(thongTin.tong_no_phat || 0).toLocaleString('vi-VN') %> đ</small>
  </div>
  <div class="the">
    <strong>Phạt tạm tính: <%= Number(phatTamTinh.giaTri || 0).toLocaleString('vi-VN') %> đ</strong>
    <small>Tạm tính cho các tài liệu quá hạn chưa trả</small>
  </div>
</div>
<% } else { %>
<p class="chua-lam">Không tìm thấy hồ sơ độc giả cho tài khoản này.</p>
<% } %>

<h2>Lịch sử mượn &amp; tài liệu đang mượn (FR09, FR12)</h2>
<% if (lichSuMuon.length === 0) { %>
  <p class="chua-lam">Bạn chưa có lượt mượn nào.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Phiếu</th>
      <th>STT</th>
      <th>Tài liệu</th>
      <th>Bản sao</th>
      <th>Ngày mượn</th>
      <th>Hạn trả</th>
      <th>Ngày trả</th>
      <th>Gia hạn</th>
      <th>Quá hạn</th>
      <th>Trạng thái</th>
      <th>Thao tác</th>
    </tr>
  </thead>
  <tbody>
    <% for (const r of lichSuMuon) { %>
    <tr>
      <td><%= r.ma_phieu_muon %></td>
      <td><%= r.stt %></td>
      <td><strong><%= r.tieu_de %></strong><br><small><%= r.ma_tai_lieu %></small></td>
      <td>#<%= r.so_thu_tu_ban_sao %></td>
      <td><%= r.ngay_muon %></td>
      <td><%= r.han_tra %></td>
      <td><%= r.ngay_tra_thuc_te || '—' %></td>
      <td><%= r.so_lan_gia_han %></td>
      <td><%= r.so_ngay_qua_han > 0 ? r.so_ngay_qua_han + ' ngày' : '0' %></td>
      <td><span class="nhan"><%= r.trang_thai_dong %></span></td>
      <td>
        <% if (!r.ngay_tra_thuc_te) { %>
        <form method="post" action="/ca-nhan/gia-han" style="margin:0">
          <input type="hidden" name="ma_phieu_muon" value="<%= r.ma_phieu_muon %>">
          <input type="hidden" name="stt" value="<%= r.stt %>">
          <button type="submit" style="margin-top:0;padding:.3rem .6rem;font-size:.85rem">Gia hạn</button>
        </form>
        <% } else { %>
          <%= r.tinh_trang_khi_tra || '—' %>
        <% } %>
      </td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<h2>Yêu cầu đặt trước (FR16)</h2>
<% if (datTruoc.length === 0) { %>
  <p class="chua-lam">Bạn chưa có yêu cầu đặt trước nào.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Mã đặt trước</th>
      <th>Tài liệu</th>
      <th>Ngày đặt</th>
      <th>Trạng thái</th>
      <th>Hạn nhận</th>
      <th>Thứ tự hàng đợi</th>
      <th>Thao tác</th>
    </tr>
  </thead>
  <tbody>
    <% for (const d of datTruoc) { %>
    <tr>
      <td><%= d.ma_dat_truoc %></td>
      <td><strong><%= d.tieu_de %></strong><br><small><%= d.ma_tai_lieu %></small></td>
      <td><%= d.ngay_dat %></td>
      <td><span class="nhan"><%= d.trang_thai %></span></td>
      <td><%= d.han_nhan || '—' %></td>
      <td><%= d.thu_tu_hang_doi || '—' %></td>
      <td>
        <% if (d.trang_thai === 'đang chờ' || d.trang_thai === 'sẵn sàng nhận') { %>
        <form method="post" action="/ca-nhan/huy-dat-truoc" style="margin:0" onsubmit="return confirm('Hủy yêu cầu đặt trước này?')">
          <input type="hidden" name="ma_dat_truoc" value="<%= d.ma_dat_truoc %>">
          <button type="submit" style="margin-top:0;padding:.3rem .6rem;font-size:.85rem">Hủy đặt</button>
        </form>
        <% } else { %>—<% } %>
      </td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<h2>Phiếu phạt (FR20)</h2>
<% if (phieuPhat.length === 0) { %>
  <p class="chua-lam">Bạn không có phiếu phạt nào.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Mã phiếu phạt</th>
      <th>Phiếu mượn</th>
      <th>Tài liệu</th>
      <th>Loại phạt</th>
      <th>Số tiền</th>
      <th>Ngày lập</th>
      <th>Trạng thái</th>
      <th>Ngày thu</th>
    </tr>
  </thead>
  <tbody>
    <% for (const p of phieuPhat) { %>
    <tr>
      <td><%= p.ma_phieu_phat %></td>
      <td><%= p.ma_phieu_muon %> (#<%= p.stt_chi_tiet %>)</td>
      <td><%= p.tieu_de %></td>
      <td><%= p.loai_phat %></td>
      <td><%= Number(p.so_tien || 0).toLocaleString('vi-VN') %> đ</td>
      <td><%= p.ngay_lap %></td>
      <td><span class="nhan"><%= p.trang_thai %></span></td>
      <td><%= p.ngay_thu || '—' %></td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/chua-lam.ejs

~~~~html
<%- include('partials/dau') %>
<h1><%= man.ma %> | <%= man.ten %></h1>
<div class="chua-lam">
  <p>Màn hình này <strong>chưa được làm</strong>.</p>
  <ul>
    <li>Chức năng: <%= man.fr %></li>
    <li>Người phụ trách: mảng <%= man.mang %></li>
    <li>Mức ưu tiên: <%= { bat_buoc: 'Bắt buộc', nen_co: 'Nên có', neu_kip: 'Nếu kịp' }[man.uuTien] %></li>
  </ul>
  <p>Cách làm: sao chép <code>routes/_mau.js</code> thành <code>routes/&lt;Mảng&gt;_&lt;tên&gt;.js</code>, thêm route
     <code><%= man.url %></code>. Route thật tự thay trang này.</p>
</div>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/dang-nhap.ejs

~~~~html
<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Đăng nhập | LibMS</title>
  <link rel="stylesheet" href="/style.css">
</head>
<body class="trang-dang-nhap">
<main class="hop-dang-nhap">
  <h1>LibMS</h1>
  <p class="phu-de">Hệ thống quản lý thư viện trường đại học</p>
  <% if (locals.thongBao) { %><div class="thong-bao <%= thongBao.loai === 'ok' ? 'ok' : 'loi' %>" role="alert"><%= thongBao.noiDung %></div><% } %>
  <% if (locals.loi) { %><div class="thong-bao loi" role="alert"><%= loi %></div><% } %>
  <form method="post" action="/dang-nhap" autocomplete="on">
    <label for="ten_dang_nhap">Tên đăng nhập</label>
    <input id="ten_dang_nhap" name="ten_dang_nhap" value="<%= locals.tenDangNhap || '' %>" autofocus required>
    <label for="mat_khau">Mật khẩu</label>
    <input id="mat_khau" name="mat_khau" type="password" required>
    <button type="submit">Đăng nhập</button>
  </form>
  <p class="ho-tro">Quên mật khẩu hoặc tài khoản bị khóa: liên hệ quầy thư viện hoặc email thuvien@libms.edu.vn.</p>
</main>
</body>
</html>
~~~~

## NGUỒN: app/views/doi-mat-khau.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Đổi mật khẩu</h1>
<form method="post" action="/doi-mat-khau" class="bieu-mau">
  <label for="mat_khau_cu">Mật khẩu hiện tại</label>
  <input id="mat_khau_cu" name="mat_khau_cu" type="password" required>
  <label for="mat_khau_moi">Mật khẩu mới (tối thiểu 8 ký tự)</label>
  <input id="mat_khau_moi" name="mat_khau_moi" type="password" minlength="8" required>
  <label for="nhap_lai">Nhập lại mật khẩu mới</label>
  <input id="nhap_lai" name="nhap_lai" type="password" minlength="8" required>
  <button type="submit">Đổi mật khẩu</button>
</form>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/ky-cau-hinh.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Cấu hình quy định</h1>
<form method="post"><label>Mã tham số <input name="ma" required maxlength="30"></label>
<label>Phạm vi <select name="pv"><% for(const [k,v] of Object.entries(phamVi)){ %><option value="<%= k %>"><%= v %></option><% } %></select></label>
<label>Giá trị <input name="gt" maxlength="20" required></label>
<label>Đơn vị <input name="dv" maxlength="30"></label><label>Mô tả <input name="mo_ta" maxlength="255"></label><button name="action" value="them">Thêm</button></form>
<table><thead><tr><th>Phạm vi</th><th>Mã tham số</th><th>Đơn vị</th><th>Giá trị và mô tả</th></tr></thead>
<tbody><% for(const r of rows){ %><tr><td><%= phamVi[r.pham_vi_ap_dung] %></td><td><%= r.ma_tham_so %></td><td><%= r.don_vi %></td><td>
<form method="post"><input type="hidden" name="ma" value="<%= r.ma_tham_so %>"><input type="hidden" name="pv" value="<%= r.pham_vi_ap_dung %>">
<input aria-label="Đơn vị mới" name="dv" maxlength="30" value="<%= r.don_vi %>">
<input aria-label="Giá trị" name="gt" maxlength="20" required value="<%= r.gia_tri %>"><input aria-label="Mô tả" name="mo_ta" maxlength="255" value="<%= r.mo_ta %>">
<button name="action" value="sua">Lưu</button><button name="action" value="xoa" formnovalidate onclick="return confirm('Xóa tham số này?')">Xóa</button>
</form></td></tr><% } %></tbody></table>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/ky-dang-ky.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Đăng ký độc giả</h1>
<form method="post">
<label>Loại độc giả <select name="loai"><option value="sinh viên">Sinh viên</option><option value="giảng viên">Giảng viên</option><option value="nhân viên khác">Nhân viên khác</option></select></label>
<% for(const [key,label,max,required,type] of fields){ %>
<p><label><%= label %> <input name="<%= key %>" type="<%= type||'text' %>" maxlength="<%= max %>" <%= required?'required':'' %> <%= key==='mk'?'minlength=8':'' %>></label></p>
<% } %><button>Đăng ký và cấp thẻ</button></form>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/linh-m05.ejs

~~~~html
<%- include('partials/dau') %>
<div class="m05-dau-trang">
  <div>
    <h1>M05 – Quầy mượn trả</h1>
  </div>
  <a class="m05-nut-phu" href="/quay-muon-tra">Làm mới màn hình</a>
</div>

<section class="m05-thong-ke" aria-label="Tình hình lưu thông">
  <article><span>Đang lưu thông</span><strong><%= thongKe[0].dang_luu_thong %></strong><small>Dòng mượn chưa trả</small></article>
  <article><span>Đang quá hạn</span><strong class="m05-so-do"><%= thongKe[0].qua_han %></strong><small>Chưa ghi nhận trả</small></article>
  <article><span>Đặt trước đang chờ</span><strong><%= thongKe[0].dat_truoc_cho %></strong><small>Chưa được phân bổ bản sao</small></article>
  <article><span>Sẵn sàng nhận</span><strong class="m05-so-xanh"><%= thongKe[0].san_sang_nhan %></strong><small>Đã có bản sao giữ chỗ</small></article>
</section>

<section class="khoi m05-khoi">
  <div class="m05-tieu-de-khoi"><div><h2>Tra cứu độc giả</h2><p>Tìm theo mã độc giả, số thẻ thư viện hoặc họ tên.</p></div></div>
  <form method="get" action="/quay-muon-tra" class="m05-tim-kiem">
    <input name="doc_gia" value="<%= tuKhoa %>" placeholder="Ví dụ: ND001, số thẻ hoặc Nguyễn Văn An" aria-label="Mã độc giả, số thẻ hoặc họ tên" required>
    <button type="submit">Tra cứu độc giả</button>
  </form>
  <% if (tuKhoa && !dsDocGia.length) { %>
    <p class="m05-khong-co">Không tìm thấy độc giả phù hợp với từ khóa “<%= tuKhoa %>”. Hãy kiểm tra lại mã độc giả, số thẻ hoặc họ tên.</p>
  <% } %>
  <% if (dsDocGia.length > 1 && !docGia) { %>
    <div class="m05-ket-qua-tim"><strong>Tìm thấy <%= dsDocGia.length %> kết quả. Chọn đúng độc giả để mở hồ sơ tại quầy:</strong>
      <div class="m05-danh-sach-doc-gia">
        <% dsDocGia.forEach(d => { %>
          <a href="/quay-muon-tra?doc_gia=<%= encodeURIComponent(tuKhoa) %>&ma_doc_gia=<%= encodeURIComponent(d.ma) %>">
            <strong><%= d.ho_ten %></strong><span><%= d.ma %> · Thẻ: <%= d.so_the || 'Chưa cấp' %></span>
          </a>
        <% }) %>
      </div>
    </div>
  <% } %>
  <% if (docGia) { %>
    <div class="m05-ho-so">
      <div class="m05-ho-so-dau">
        <div><span class="m05-nhan-nho">HỒ SƠ ĐỘC GIẢ</span><h3><%= docGia.ho_ten %></h3><p><strong><%= docGia.ma %></strong> · <%= docGia.loai_doc_gia || 'Chưa xác định nhóm độc giả' %></p></div>
        <span class="m05-trang-thai <%= docGia.trang_thai_tai_khoan === 'hoạt động' && docGia.trang_thai_the === 'hoạt động' ? 'tot' : 'canh-bao' %>"><%= docGia.trang_thai_tai_khoan %> / Thẻ <%= docGia.trang_thai_the || 'chưa có' %></span>
      </div>
      <div class="m05-chi-tiet-doc-gia">
        <div><span>Số thẻ thư viện</span><strong><%= docGia.so_the || 'Chưa cấp thẻ' %></strong></div>
        <div><span>Ngày hết hạn thẻ</span><strong><%= docGia.ngay_het_han || '—' %></strong></div>
        <div><span>Đang mượn</span><strong><%= docGia.dang_muon == null ? '—' : docGia.dang_muon %><% if(docGia.han_muc_muon != null){ %> / <%= Number(docGia.han_muc_muon) %><% } %></strong></div>
        <div><span>Còn được mượn</span><strong><%= docGia.han_muc_muon == null ? 'Chưa xác định' : Math.max(0, Number(docGia.han_muc_muon) - Number(docGia.dang_muon || 0)) %> cuốn</strong></div>
        <div><span>Nợ phạt chưa thu</span><strong class="<%= Number(docGia.no_phat) > 0 ? 'm05-so-do' : 'm05-so-xanh' %>"><%= Number(docGia.no_phat || 0).toLocaleString('vi-VN') %> đ</strong></div>
        <div><span>Ngưỡng nợ phạt</span><strong><%= docGia.nguong_no_phat == null ? 'Chưa cấu hình' : Number(docGia.nguong_no_phat).toLocaleString('vi-VN') + ' đ' %></strong></div>
      </div>
      <% if (docGia.so_dong_qua_han > 0) { %><p class="m05-canh-bao">Độc giả đang có <strong><%= docGia.so_dong_qua_han %></strong> dòng mượn quá hạn. Thủ tục SQL sẽ kiểm tra điều kiện này khi xác nhận mượn/gia hạn.</p><% } %>
      <% if (docGia.trang_thai_tai_khoan !== 'hoạt động' || docGia.trang_thai_the !== 'hoạt động') { %><p class="m05-canh-bao">Tài khoản hoặc thẻ không ở trạng thái hoạt động. Hệ thống có thể từ chối cho mượn theo BR05.</p><% } %>
    </div>
  <% } %>
</section>

<% if (docGia) { %>
<section class="m05-hai-cot">
  <section class="khoi m05-khoi">
    <h2>Xác nhận cho mượn</h2>
    <p>Quét hoặc nhập mã nhiều bản sao. Mỗi mã có dạng <code>ma_tai_lieu:so_thu_tu</code>; có thể phân cách bằng dấu phẩy hoặc xuống dòng.</p>
    <form method="post" action="/quay-muon-tra/muon" class="m05-form">
      <input type="hidden" name="doc_gia" value="<%= docGia.ma %>">
      <input type="hidden" name="doc_gia_muon" value="<%= docGia.ma %>">
      <label for="danh_sach_ban_sao">Mã vạch bản sao</label>
      <textarea id="danh_sach_ban_sao" name="danh_sach_ban_sao" rows="3" placeholder="TL001:1&#10;TL002:1" required></textarea>
      <label for="ghi_chu">Ghi chú phiếu mượn (không bắt buộc)</label>
      <input id="ghi_chu" name="ghi_chu" maxlength="255" placeholder="Ghi chú nếu có">
      <button type="submit" onclick="return confirm('Xác nhận lập phiếu mượn cho độc giả này?');">Xác nhận cho mượn</button>
    </form>
    <div class="m05-goi-y">
      <strong>Một số bản sao đang sẵn sàng cho mượn về</strong>
      <% if (sanSang.length) { %>
        <div class="m05-ma-vach-list"><% sanSang.forEach(b => { %><button type="button" class="m05-ma-vach" data-ma-vach="<%= b.ma_vach %>" title="Thêm mã này vào danh sách mượn"><code><%= b.ma_vach %></code><span><%= b.tieu_de %></span></button><% }) %></div>
      <% } else { %><small>Hiện không có bản sao sẵn sàng trong khu vực “mượn về”.</small><% } %>
      <small>Chọn mã gợi ý để thêm vào danh sách, hoặc quét mã trực tiếp. Bản sao đang giữ chỗ chỉ được cho mượn đúng độc giả được phân bổ.</small>
    </div>
  </section>

  <section class="khoi m05-khoi">
    <h2>Thông tin lưu thông của độc giả</h2>
    <p>Các dòng đang mượn và các dòng đã báo mất cần theo dõi tìm lại.</p>
    <% if (dongMuon.length) { %>
      <div class="m05-danh-sach-the">
      <% dongMuon.forEach(d => { const mat = d.tinh_trang_khi_tra === 'mất'; %>
        <article class="m05-dong-muon">
          <div class="m05-dong-dau"><strong><%= d.tieu_de %></strong><span class="m05-trang-thai <%= mat ? 'canh-bao' : (d.so_ngay_qua_han > 0 ? 'qua-han' : 'tot') %>"><%= mat ? 'Đã báo mất' : (d.so_ngay_qua_han > 0 ? 'Quá hạn' : 'Đang mượn') %></span></div>
          <div class="m05-thong-tin-dong">
            <span>Phiếu/dòng: <strong><%= d.ma_phieu_muon %> / <%= d.stt %></strong></span>
            <span>Mã bản sao: <code><%= d.ma_vach %></code></span>
            <span>Ngày mượn: <strong><%= d.ngay_muon %></strong></span>
            <span>Hạn trả: <strong><%= d.han_tra %></strong></span>
            <span>Số lần gia hạn: <strong><%= d.so_lan_gia_han %></strong></span>
            <% if (d.so_ngay_qua_han > 0) { %><span class="m05-so-do">Quá hạn <strong><%= d.so_ngay_qua_han %></strong> ngày</span><% } %>
          </div>
          <div class="m05-thao-tac-dong">
            <% if (!mat && !d.ngay_tra_thuc_te) { %>
              <form method="post" action="/quay-muon-tra/tra" onsubmit="return confirm('Xác nhận đã nhận lại bản sao này?');">
                <input type="hidden" name="doc_gia" value="<%= docGia.ma %>"><input type="hidden" name="ma_phieu_muon" value="<%= d.ma_phieu_muon %>"><input type="hidden" name="stt" value="<%= d.stt %>">
                <button type="submit">Ghi nhận trả</button>
              </form>
              <form method="post" action="/quay-muon-tra/gia-han" onsubmit="return confirm('Gửi yêu cầu gia hạn dòng mượn này?');">
                <input type="hidden" name="doc_gia" value="<%= docGia.ma %>"><input type="hidden" name="ma_phieu_muon" value="<%= d.ma_phieu_muon %>"><input type="hidden" name="stt" value="<%= d.stt %>">
                <button type="submit" class="m05-nut-phu">Gia hạn</button>
              </form>
              <form method="post" action="/quay-muon-tra/bao-mat-hu-hong" class="m05-form-bao-loi" onsubmit="return confirm('Xác nhận ghi nhận tình trạng bản sao?');">
                <input type="hidden" name="doc_gia" value="<%= docGia.ma %>"><input type="hidden" name="ma_phieu_muon" value="<%= d.ma_phieu_muon %>"><input type="hidden" name="stt" value="<%= d.stt %>">
                <select name="tinh_trang" aria-label="Tình trạng bản sao" onchange="const x=this.form.querySelector('[name=muc_hu_hong]');x.required=this.value==='hư hỏng';x.disabled=this.value!=='hư hỏng';">
                  <option value="mất">Mất</option><option value="hư hỏng">Hư hỏng</option>
                </select>
                <input name="muc_hu_hong" type="number" min="0" step="1000" placeholder="Mức phạt hư hỏng" disabled>
                <button type="submit" class="m05-nut-canh-bao">Báo mất / hư hỏng</button>
              </form>
            <% } else if (mat) { %>
              <form method="post" action="/quay-muon-tra/tim-lai" onsubmit="return confirm('Xác nhận độc giả đã mang trả lại bản sao từng báo mất?');">
                <input type="hidden" name="doc_gia" value="<%= docGia.ma %>"><input type="hidden" name="ma_phieu_muon" value="<%= d.ma_phieu_muon %>"><input type="hidden" name="stt" value="<%= d.stt %>">
                <button type="submit">Ghi nhận tìm lại bản sao</button>
              </form>
            <% } else { %><small>Dòng mượn đã kết thúc.</small><% } %>
          </div>
        </article>
      <% }) %>
      </div>
    <% } else { %><p class="m05-khong-co">Độc giả hiện không có dòng mượn đang mở hoặc dòng đã báo mất.</p><% } %>
  </section>
</section>
<% } else if (tuKhoa && dsDocGia.length === 1) { %>
  <p class="m05-khong-co">Không thể mở hồ sơ độc giả đã chọn. Hãy tra cứu lại.</p>
<% } else { %>
  <section class="khoi m05-khoi m05-huong-dan"><h2>Bắt đầu giao dịch tại quầy</h2><p>Tra cứu độc giả trước. Sau khi chọn đúng hồ sơ, màn hình sẽ hiển thị hạn mức, nợ phạt, các dòng mượn và biểu mẫu cho mượn/trả/gia hạn/báo mất hoặc hư hỏng.</p></section>
<% } %>

<section class="khoi m05-khoi">
  <div class="m05-tieu-de-khoi"><div><h2>Hàng đợi đặt trước</h2><p>Ưu tiên các yêu cầu đã sẵn sàng nhận. Cán bộ có thể giao sách trực tiếp từ đây.</p></div></div>
  <div class="m05-bang-cuon"><table>
    <thead><tr><th>Mã đặt trước</th><th>Độc giả</th><th>Tài liệu</th><th>Ngày đặt</th><th>Hạn nhận</th><th>Bản sao giữ chỗ</th><th>Trạng thái / thao tác</th></tr></thead>
    <tbody><% datTruoc.forEach(d => { %>
      <tr>
        <td><strong><%= d.ma_dat_truoc %></strong></td>
        <td><%= d.ho_ten %><br><small><%= d.ma_doc_gia %> · Thẻ <%= d.so_the || '—' %></small></td>
        <td><%= d.tieu_de %><br><small><%= d.ma_tai_lieu %></small></td>
        <td><%= d.ngay_dat %></td><td><%= d.han_nhan || 'Chưa phân bổ' %></td>
        <td><% if (d.ma_vach_giu_cho) { %><code><%= d.ma_vach_giu_cho %></code><% } else { %>—<% } %></td>
        <td><span class="m05-trang-thai <%= d.trang_thai === 'sẵn sàng nhận' ? 'tot' : 'cho' %>"><%= d.trang_thai %></span>
          <% if (d.trang_thai === 'sẵn sàng nhận' && d.ma_vach_giu_cho) { %>
            <form method="post" action="/quay-muon-tra/muon" class="m05-giao-sach" onsubmit="return confirm('Lập phiếu mượn và giao bản sao giữ chỗ này cho đúng độc giả?');">
              <input type="hidden" name="doc_gia" value="<%= d.ma_doc_gia %>"><input type="hidden" name="doc_gia_muon" value="<%= d.ma_doc_gia %>"><input type="hidden" name="danh_sach_ban_sao" value="<%= d.ma_vach_giu_cho %>">
              <button type="submit">Giao sách / Cho mượn</button>
            </form>
          <% } else { %><a class="m05-mo-ho-so" href="/quay-muon-tra?doc_gia=<%= encodeURIComponent(d.ma_doc_gia) %>&ma_doc_gia=<%= encodeURIComponent(d.ma_doc_gia) %>">Mở hồ sơ</a><% } %>
        </td>
      </tr>
    <% }) %></tbody>
  </table></div>
  <% if (!datTruoc.length) { %><p class="m05-khong-co">Không có yêu cầu đặt trước đang chờ hoặc sẵn sàng nhận.</p><% } %>
</section>

<section class="khoi m05-khoi">
  <div class="m05-tieu-de-khoi"><div><h2>Danh sách quá hạn</h2><p>Các dòng mượn chưa trả và đã quá hạn, sắp xếp theo hạn trả cũ nhất.</p></div></div>
  <form method="get" action="/quay-muon-tra" class="m05-tim-kiem m05-tim-kiem-phu">
    <input type="hidden" name="doc_gia" value="<%= tuKhoa %>"><input type="hidden" name="ma_doc_gia" value="<%= docGia ? docGia.ma : maDocGiaChon %>">
    <input name="qua_han" value="<%= tuKhoaQuaHan %>" placeholder="Lọc theo mã độc giả, số thẻ, họ tên, mã phiếu hoặc mã bản sao" aria-label="Lọc danh sách quá hạn">
    <button type="submit">Lọc danh sách</button>
    <% if (tuKhoaQuaHan) { %><a class="m05-xoa-loc" href="/quay-muon-tra<%= docGia ? '?doc_gia='+encodeURIComponent(docGia.ma)+'&ma_doc_gia='+encodeURIComponent(docGia.ma) : '' %>">Xóa lọc</a><% } %>
  </form>
  <div class="m05-bang-cuon"><table>
    <thead><tr><th>Độc giả</th><th>Phiếu / dòng</th><th>Bản sao / tài liệu</th><th>Ngày mượn</th><th>Hạn trả</th><th>Số ngày quá hạn</th><th>Thao tác</th></tr></thead>
    <tbody><% quaHan.forEach(d => { %>
      <tr>
        <td><strong><%= d.ho_ten %></strong><br><small><%= d.ma_doc_gia %> · Thẻ <%= d.so_the || '—' %></small></td>
        <td><%= d.ma_phieu_muon %> / <%= d.stt %></td>
        <td><code><%= d.ma_vach %></code><br><%= d.tieu_de %></td>
        <td><%= d.ngay_muon %></td><td><%= d.han_tra %></td>
        <td><strong class="m05-so-do"><%= d.so_ngay_qua_han %> ngày</strong></td>
        <td><a class="m05-mo-ho-so" href="/quay-muon-tra?doc_gia=<%= encodeURIComponent(d.ma_doc_gia) %>&ma_doc_gia=<%= encodeURIComponent(d.ma_doc_gia) %>">Mở hồ sơ / Ghi nhận trả</a></td>
      </tr>
    <% }) %></tbody>
  </table></div>
  <% if (!quaHan.length) { %><p class="m05-khong-co">Không có dòng mượn quá hạn phù hợp bộ lọc.</p><% } %>
  <small>Danh sách hiển thị tối đa 100 dòng gần nhất theo hạn trả. Muốn xử lý một dòng, mở hồ sơ độc giả tương ứng ở cột thao tác.</small>
</section>

<section class="khoi m05-khoi m05-xu-ly-het-han">
  <div><h2>Xử lý giữ chỗ hết hạn</h2><p>Thao tác thủ công để kiểm thử/demo. Khi triển khai vận hành, nghiệp vụ xét hết hạn cần được cấu hình chạy tự động hằng ngày.</p></div>
  <form method="post" action="/quay-muon-tra/xu-ly-het-han" class="m05-tim-kiem">
    <label for="ngay_xet">Thời điểm xét hết hạn</label><input id="ngay_xet" type="datetime-local" name="ngay_xet" value="<%= new Date(Date.now() - new Date().getTimezoneOffset()*60000).toISOString().slice(0,16) %>" required>
    <button type="submit" onclick="return confirm('Chạy thủ tục xử lý các yêu cầu giữ chỗ đã quá hạn tại thời điểm đã chọn?');">Xử lý hết hạn giữ chỗ</button>
  </form>
</section>

<script>
(() => {
  const textarea = document.getElementById('danh_sach_ban_sao');
  if (!textarea) return;
  document.querySelectorAll('[data-ma-vach]').forEach(button => {
    button.addEventListener('click', () => {
      const code = button.getAttribute('data-ma-vach');
      const values = textarea.value.split(/[;,\n\r]+/).map(x => x.trim()).filter(Boolean);
      if (!values.includes(code)) values.push(code);
      textarea.value = values.join('\n');
      textarea.focus();
    });
  });
})();
</script>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/linh-m06.ejs

~~~~html
<%- include('partials/dau') %>
<h1>M06 – Quản lý tài liệu và bản sao <small>(FR23, FR24)</small></h1>
<p>Quản lý danh mục tài liệu, tác giả, thể loại và bản sao vật lý. Các quy tắc BR26, BR32, BR36 được kiểm tra ở SQL Server; trạng thái “đang mượn/đang giữ chỗ” được cập nhật bởi quy trình mượn trả, không sửa tùy tiện tại màn hình này.</p>

<section class="khoi">
  <h2>Tra cứu danh mục tài liệu</h2>
  <form method="get" action="/quan-ly-tai-lieu" class="form-inline">
    <label for="q">Mã hoặc tiêu đề</label><input id="q" name="q" value="<%= q %>" placeholder="Nhập mã hoặc từ khóa">
    <button type="submit">Tìm kiếm</button>
  </form>
  <div class="bang-cuon"><table>
    <thead><tr><th>Mã</th><th>Tiêu đề</th><th>Loại</th><th>Tác giả</th><th>Nhà xuất bản</th><th>Năm XB</th><th>Số trang</th><th>Chủ đề</th><th>Trạng thái phục vụ</th><th>Số bản sao</th><th></th></tr></thead>
    <tbody><% taiLieu.forEach(t=>{ %>
      <tr><td><%= t.ma_tai_lieu %></td><td><%= t.tieu_de %></td><td><%= t.loai_tai_lieu %></td><td><%= t.danh_sach_tac_gia || '-' %></td><td><%= t.ten_nxb || '-' %></td><td><%= t.nam_xuat_ban || '-' %></td><td><%= t.so_trang || '-' %></td><td><%= t.danh_sach_the_loai || '-' %></td><td><%= t.trang_thai_phuc_vu %></td><td><%= t.so_ban_sao %></td><td><a href="/quan-ly-tai-lieu?tl=<%= encodeURIComponent(t.ma_tai_lieu) %>&q=<%= encodeURIComponent(q) %>">Xem bản sao</a></td></tr>
    <% }) %></tbody>
  </table></div>
  <% if(!taiLieu.length){ %><p>Không tìm thấy tài liệu.</p><% } %>
</section>

<section class="khoi">
  <h2>Thêm tài liệu (FR23)</h2>
  <form method="post" action="/quan-ly-tai-lieu/them" class="bieu-mau">
    <label>Tiêu đề</label><input name="tieu_de" maxlength="255" required>
    <label>Loại tài liệu</label><select name="loai_tai_lieu"><% loaiTaiLieu.forEach(x=>{ %><option value="<%= x %>"><%= x %></option><% }) %></select>
    <label>ISBN</label><input name="isbn" maxlength="13">
    <label>Năm xuất bản</label><input name="nam_xuat_ban" type="number" min="1000">
    <label>Số trang</label><input name="so_trang" type="number" min="1">
    <label>Ngôn ngữ</label><input name="ngon_ngu" value="Tiếng Việt" maxlength="30">
    <label>Giá bìa (đồng)</label><input name="gia_bia" type="number" min="0">
    <label>Nhà xuất bản (không áp dụng luận văn)</label><select name="ma_nxb"><option value="">-- Chọn --</option><% nxb.forEach(x=>{ %><option value="<%= x.ma_nxb %>"><%= x.ten_nxb %></option><% }) %></select>
    <label>Tác giả (chọn nhiều; người đầu tiên là tác giả chính)</label><select name="ma_tac_gia" multiple required size="4"><% tacGia.forEach(x=>{ %><option value="<%= x.ma_tac_gia %>"><%= x.ten %></option><% }) %></select>
    <label>Thể loại (có thể chọn nhiều)</label><select name="ma_the_loai" multiple required size="4"><% theLoai.forEach(x=>{ %><option value="<%= x.ma_the_loai %>"><%= x.ten_the_loai %></option><% }) %></select>
    <label>Đường dẫn điện tử (bắt buộc với e-book)</label><input name="duong_dan_dien_tu" maxlength="500">
    <label>Từ khóa (phân cách bằng dấu phẩy)</label><input name="tu_khoa">
    <label>Tóm tắt</label><textarea name="tom_tat" rows="2"></textarea>
    <button type="submit">Thêm tài liệu</button>
  </form>
  <small>Tài liệu được thêm cùng danh sách tác giả có vai trò/thứ tự và ít nhất một thể loại trong cùng thủ tục (BR37). Mã vạch hiển thị được ghép từ mã tài liệu và số thứ tự bản sao theo khóa định danh trong CSDL; không nhập thủ công.</small>
</section>

<% if(chon){ %>
<section class="khoi">
  <h2>Bản sao của tài liệu <%= chon %></h2>
  <form method="post" action="/quan-ly-tai-lieu/them-ban-sao" class="form-inline">
    <input type="hidden" name="ma_tai_lieu" value="<%= chon %>">
    <label>Khu vực</label><select name="ma_khu_vuc" required><option value="">-- Chọn --</option><% khuVuc.forEach(k=>{ %><option value="<%= k.ma_khu_vuc %>"><%= k.ten_khu_vuc %> (<%= k.loai_khu_vuc %>)</option><% }) %></select>
    <label>Vị trí kệ</label><input name="vi_tri_ke" maxlength="30" placeholder="A1-01">
    <button type="submit">Thêm bản sao</button>
  </form>
  <div class="bang-cuon"><table>
    <thead><tr><th>Barcode hiển thị</th><th>STT</th><th>Tình trạng</th><th>Khu vực</th><th>Vị trí kệ</th><th>Ngày nhập</th><th>Cập nhật</th><th>Xóa</th></tr></thead>
    <tbody><% banSao.forEach(b=>{ %>
      <tr><td><code><%= b.ma_vach_hien_thi %></code></td><td><%= b.so_thu_tu_ban_sao %></td><td><strong><%= b.tinh_trang %></strong></td><td><%= b.ten_khu_vuc %> (<%= b.loai_khu_vuc %>)</td><td><%= b.vi_tri_ke || '-' %></td><td><%= b.ngay_nhap || '-' %></td>
        <td><form method="post" action="/quan-ly-tai-lieu/ban-sao" class="form-inline">
          <input type="hidden" name="ma_tai_lieu" value="<%= chon %>"><input type="hidden" name="so_thu_tu_ban_sao" value="<%= b.so_thu_tu_ban_sao %>">
          <select name="tinh_trang_moi"><option value="">Giữ tình trạng</option><% tinhTrang.forEach(t=>{ %><option value="<%= t %>"><%= t %></option><% }) %></select>
          <select name="ma_khu_vuc_moi"><option value="">Giữ khu vực</option><% khuVuc.forEach(k=>{ %><option value="<%= k.ma_khu_vuc %>"><%= k.ten_khu_vuc %></option><% }) %></select>
          <input name="vi_tri_ke_moi" maxlength="30" placeholder="Vị trí mới"><button class="nut-phu">Lưu thay đổi</button>
        </form></td>
        <td><form method="post" action="/quan-ly-tai-lieu/xoa-ban-sao" onsubmit="return confirm('Chỉ xóa được bản sao chưa có lịch sử tham chiếu. Tiếp tục?');">
          <input type="hidden" name="ma_tai_lieu" value="<%= chon %>"><input type="hidden" name="so_thu_tu_ban_sao" value="<%= b.so_thu_tu_ban_sao %>"><button class="nut-nguy-hiem">Xóa</button>
        </form></td>
      </tr>
    <% }) %></tbody>
  </table></div>
  <% if(!banSao.length){ %><p>Tài liệu này chưa có bản sao vật lý.</p><% } %>
</section>
<% } else { %><p>Chọn “Xem bản sao” ở một tài liệu để quản lý các bản sao.</p><% } %>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/linh-m08.ejs

~~~~html
<%- include('partials/dau') %>
<h1>M08 – Phiếu phạt <small>(FR18, FR19, FR20)</small></h1>
<p>Màn hình theo dõi phiếu phạt chính thức (không bao gồm phạt tạm tính của tài liệu đang còn mượn quá hạn). Thao tác thu/hủy cập nhật trạng thái bằng thủ tục; Trigger 1 bảo vệ phiếu đã thu và phiếu đã hủy (BR17, BR19, BR35).</p>
<section class="khoi">
  <h2>Tổng hợp</h2>
  <p>Nợ phạt chính thức chưa thu: <strong><%= Number(tong.no_phat).toLocaleString('vi-VN') %> đ</strong> · Đã thu: <strong><%= Number(tong.da_thu).toLocaleString('vi-VN') %> đ</strong></p>
  <form method="get" action="/phieu-phat" class="form-inline">
    <label for="trang_thai">Lọc trạng thái</label><select id="trang_thai" name="trang_thai"><option value="">Tất cả</option><% trangThai.forEach(t=>{ %><option value="<%= t %>" <%= tt===t?'selected':'' %>><%= t %></option><% }) %></select><button type="submit">Lọc</button>
  </form>
</section>
<section class="khoi">
  <h2>Danh sách phiếu phạt</h2>
  <div class="bang-cuon"><table>
    <thead><tr><th>Mã phiếu</th><th>Độc giả</th><th>Phiếu mượn / dòng</th><th>Bản sao liên quan</th><th>Tài liệu</th><th>Loại</th><th>Số tiền</th><th>Ngày lập</th><th>Trạng thái</th><th>Thông tin xử lý</th><th>Thao tác</th></tr></thead>
    <tbody><% phieu.forEach(p=>{ %>
      <tr><td><%= p.ma_phieu_phat %></td><td><%= p.ho_ten %> (<%= p.ma_doc_gia %>)</td><td><%= p.ma_phieu_muon %>/<%= p.stt_chi_tiet %></td><td><code><%= p.ma_vach_hien_thi %></code></td><td><%= p.tieu_de %></td><td><%= p.loai_phat %></td><td><%= Number(p.so_tien).toLocaleString('vi-VN') %> đ</td><td><%= p.ngay_lap %></td><td><strong><%= p.trang_thai %></strong></td>
        <td><%= p.trang_thai==='đã thu' ? (p.ngay_thu+' · '+p.phuong_thuc_thu+' · '+p.ma_nv_thu) : (p.trang_thai==='đã hủy' ? p.ly_do_huy : 'Chưa xử lý') %></td>
        <td>
          <% if(p.trang_thai==='chưa thu'){ %>
            <form method="post" action="/phieu-phat/thu" class="form-inline"><input type="hidden" name="ma_phieu_phat" value="<%= p.ma_phieu_phat %>"><input type="hidden" name="trang_thai" value="<%= tt %>"><select name="phuong_thuc"><option value="tiền mặt">Tiền mặt</option><option value="chuyển khoản">Chuyển khoản</option></select><button>Đã thu</button></form>
            <form method="post" action="/phieu-phat/huy" class="form-inline"><input type="hidden" name="ma_phieu_phat" value="<%= p.ma_phieu_phat %>"><input type="hidden" name="trang_thai" value="<%= tt %>"><input name="ly_do" maxlength="255" placeholder="Lý do hủy" required><button class="nut-phu">Hủy phiếu</button></form>
          <% } else { %><small>Phiếu đã xử lý; không còn nút thu/hủy.</small><% } %>
          <form method="post" action="/phieu-phat/xoa" class="form-inline" onsubmit="return confirm('Thử xóa phiếu này? Trigger BR19 sẽ chặn nếu phiếu đã thu.');"><input type="hidden" name="ma_phieu_phat" value="<%= p.ma_phieu_phat %>"><input type="hidden" name="trang_thai" value="<%= tt %>"><button class="nut-nguy-hiem">Xóa thử</button></form>
        </td>
      </tr>
    <% }) %></tbody>
  </table></div>
  <% if(!phieu.length){ %><p>Không có phiếu phạt phù hợp bộ lọc.</p><% } %>
  <small>Xóa phiếu chưa thu chỉ thực hiện khi không bị ràng buộc tham chiếu; xóa phiếu đã thu phải bị Trigger 1 từ chối theo BR19.</small>
</section>
<section class="khoi">
  <h2>Lập phiếu phạt (FR18 – chỉ sau khi đã ghi nhận trả/báo mất theo BR29)</h2>
  <p>Thủ tục SQL tính/kiểm tra số tiền theo loại phạt, dữ liệu mượn và các quy định liên quan; không nhập số tiền thủ công.</p>
  <form method="post" action="/phieu-phat/lap" class="bieu-mau">
    <label>Mã phiếu mượn</label><input name="ma_phieu_muon" required>
    <label>Dòng chi tiết (STT)</label><input name="stt_chi_tiet" type="number" min="1" value="1" required>
    <label>Loại phạt</label><select name="loai_phat"><option value="quá hạn">Quá hạn</option><option value="hư hỏng">Hư hỏng</option><option value="mất">Mất</option></select>
    <label>Mức phạt hư hỏng (chỉ nhập khi chọn hư hỏng)</label><input name="muc_hu_hong" type="number" min="0">
    <button type="submit">Lập phiếu phạt</button>
  </form>
</section>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/loi.ejs

~~~~html
<%- include('partials/dau') %>
<h1><%= tieuDe %></h1>
<div class="thong-bao loi"><%= noiDungLoi %></div>
<p><a href="/trang-chu">Về trang chủ</a></p>
<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/partials/cuoi.ejs

~~~~html
</main>
<footer class="chan-trang">LibMS | BTL2 Hệ cơ sở dữ liệu (CO2013), HK261, lớp L09</footer>
</body>
</html>
~~~~

## NGUỒN: app/views/partials/dau.ejs

~~~~html
<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><%= locals.tieuDe ? tieuDe + ' | LibMS' : 'LibMS' %></title>
  <link rel="stylesheet" href="/style.css">
</head>
<body>
<header class="thanh-tren">
  <a class="logo" href="/trang-chu">LibMS <span>Thư viện trường đại học</span></a>
  <% if (locals.user) { %>
  <nav class="menu" aria-label="Màn hình">
    <% menu.forEach(function (m) { %>
      <a href="<%= m.url %>" class="<%= duongDan === m.url ? 'dang-chon' : '' %>" title="<%= m.ma %> | <%= m.fr %>"><%= m.ten %></a>
    <% }) %>
  </nav>
  <div class="tai-khoan">
    <span><%= user.hoTen %></span>
    <a href="/doi-mat-khau">Đổi mật khẩu</a>
    <form method="post" action="/dang-xuat"><button type="submit" class="lien-ket">Đăng xuất</button></form>
  </div>
  <% } %>
</header>
<main class="noi-dung">
<% if (locals.thongBao) { %>
  <div class="thong-bao <%= thongBao.loai === 'ok' ? 'ok' : 'loi' %>" role="alert"><%= thongBao.noiDung %></div>
<% } %>
~~~~

## NGUỒN: app/views/tra-cuu.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Tra cứu tài liệu (M02)</h1>

<form method="get" action="/tra-cuu" class="the" style="display:flex;flex-wrap:wrap;gap:.75rem;align-items:flex-end;margin-bottom:1rem">
  <label style="flex:1;min-width:220px;margin:0">
    Từ khóa (tiêu đề, tác giả, từ khóa, ISBN)
    <input type="text" name="q" value="<%= tuKhoa %>" placeholder="Nhập từ khóa tìm kiếm..." style="width:100%;margin-top:.25rem">
  </label>
  <label style="min-width:220px;margin:0">
    Thể loại (bao gồm thể loại con)
    <select name="the_loai" style="width:100%;margin-top:.25rem">
      <option value="">— Tất cả thể loại —</option>
      <% for (const tl of danhSachTheLoai) { %>
        <option value="<%= tl.ma_the_loai %>" <%= maTheLoai === tl.ma_the_loai ? 'selected' : '' %>>
          <%= '\u00A0\u00A0\u00A0'.repeat(tl.cap || 0) %><%= (tl.cap || 0) > 0 ? '↳ ' : '' %><%= tl.ten_the_loai %> (<%= tl.ma_the_loai %>)
        </option>
      <% } %>
    </select>
  </label>
  <button type="submit" style="margin-top:0">Tìm kiếm</button>
  <% if (tuKhoa || maTheLoai) { %>
    <a href="/tra-cuu" style="padding:.55rem .4rem">Đặt lại</a>
  <% } %>
</form>

<% if (theLoaiDangChon && thongKeTheLoai) { %>
<div class="thong-bao ok">
  Thể loại <strong><%= theLoaiDangChon.ten_the_loai %></strong> (gồm cả các thể loại con) hiện có
  <strong><%= thongKeTheLoai.soLuong %></strong> bản sao khả dụng để mượn về.
</div>
<% } %>

<p>Tìm thấy <strong><%= taiLieu.length %></strong> tài liệu.</p>

<% if (taiLieu.length === 0) { %>
  <p class="chua-lam">Không có tài liệu nào khớp điều kiện tra cứu.</p>
<% } else { %>
<table>
  <thead>
    <tr>
      <th>Mã</th>
      <th>Tiêu đề &amp; ISBN</th>
      <th>Tác giả</th>
      <th>NXB / Năm</th>
      <th>Loại</th>
      <th>Bản sao khả dụng</th>
      <th>Đánh giá</th>
      <th>Trạng thái</th>
    </tr>
  </thead>
  <tbody>
    <% for (const item of taiLieu) { %>
    <tr>
      <td><%= item.ma_tai_lieu %></td>
      <td>
        <strong><%= item.tieu_de %></strong>
        <% if (item.isbn) { %><br><small>ISBN: <%= item.isbn %></small><% } %>
        <% if (item.duong_dan_dien_tu) { %>
          <br><small><a href="<%= item.duong_dan_dien_tu %>" target="_blank" rel="noopener">Đọc bản điện tử</a></small>
        <% } %>
      </td>
      <td><%= item.tac_gia || '—' %></td>
      <td><%= item.ten_nxb || '—' %><br><small><%= item.nam_xuat_ban || '—' %></small></td>
      <td><%= item.loai_tai_lieu %></td>
      <td>
        <% if (item.loai_tai_lieu === 'e-book') { %>
          Không giới hạn
        <% } else { %>
          <strong><%= item.so_ban_sao_kha_dung %></strong>
        <% } %>
      </td>
      <td><%= item.diem_tb != null ? Number(item.diem_tb).toFixed(1) + ' ★' : '—' %></td>
      <td><span class="nhan"><%= item.trang_thai_phuc_vu %></span></td>
    </tr>
    <% } %>
  </tbody>
</table>
<% } %>

<%- include('partials/cuoi') %>
~~~~

## NGUỒN: app/views/trang-chu.ejs

~~~~html
<%- include('partials/dau') %>
<h1>Xin chào, <%= user.hoTen %></h1>
<p>
  Vai trò:
  <% if (user.vaiTro.includes('quan_tri')) { %><span class="nhan">Quản trị viên</span><% } %>
  <% if (user.vaiTro.includes('can_bo') && !user.vaiTro.includes('quan_tri')) { %><span class="nhan">Cán bộ thư viện</span><% } %>
  <% if (user.vaiTro.includes('doc_gia')) { %><span class="nhan">Độc giả (<%= user.loaiDocGia %>)</span><% } %>
</p>
<div class="luoi">
  <% menu.forEach(function (m) { %>
    <a class="the" href="<%= m.url %>">
      <strong><%= m.ten %></strong>
      <small><%= m.ma %> | <%= m.fr %></small>
    </a>
  <% }) %>
</div>
<%- include('partials/cuoi') %>
~~~~
