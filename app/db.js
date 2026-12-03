// =====================================================================
// LibMS app | db.js  (mảng A: Thùy; phiên bản SQL Server)
// LibMS | Kết nối SQL Server dùng chung cho ứng dụng.
// Connection pool dùng chung. Các route gọi truyVan() / goiThuTuc() / goiHam().
// Giá trị đầu vào được truyền qua tham số (chống SQL injection), KHÔNG nối chuỗi.
// Giữ giao diện gọi hàm bằng dấu ? của bản MySQL cũ, chuyển sang @p1, @p2...
// =====================================================================

// Đọc cấu hình từ .env; mssql là thư viện kết nối Microsoft SQL Server.
require('dotenv').config();
const sql = require('mssql');

// ---------------------------------------------------------------------
// 1. Cấu hình kết nối và connection pool dùng chung
// ---------------------------------------------------------------------
// Nếu có DB_INSTANCE thì kết nối theo tên instance (ví dụ SQLEXPRESS).
// Nếu không có thì kết nối qua cổng TCP DB_PORT (mặc định 1433).
const instanceName = process.env.DB_INSTANCE || undefined;
const pool = new sql.ConnectionPool({
  // Tên máy chủ và tên CSDL; tài khoản/mật khẩu lấy từ .env.
  server: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'libms',
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  ...(instanceName ? {} : { port: Number(process.env.DB_PORT || 1433) }),
  // Mã hóa kết nối mặc định; chỉ tắt khi DB_ENCRYPT=false.
  options: {
    instanceName,
    encrypt: process.env.DB_ENCRYPT !== 'false',
    // true cho phép dùng chứng chỉ tự ký (chỉ nên dùng môi trường demo nội bộ).
    trustServerCertificate: process.env.DB_TRUST_CERT === 'true',
    // Đọc ngày giờ theo UTC để chuẩn hóa kết quả trả về nhất quán.
    useUTC: true,
  },
  // Tối đa 10 kết nối; không giữ kết nối rảnh quá 30 giây.
  pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
  // Thời gian chờ mở kết nối: 15 giây; thực thi truy vấn: 30 giây.
  connectionTimeout: 15000,
  requestTimeout: 30000,
});

// Ghi lỗi phát sinh từ pool ra terminal để hỗ trợ kiểm tra kết nối.
pool.on('error', (err) => console.error('Lỗi pool SQL Server:', err));

// Lấy pool đã kết nối; mssql quản lý việc tái sử dụng kết nối.
function layPool() {
  return pool.connect();
}

// ---------------------------------------------------------------------
// 2. Chuyển tham số từ cú pháp MySQL sang SQL Server
// ---------------------------------------------------------------------
// Ví dụ: WHERE ma_doc_gia = ? AND stt = ? -> WHERE ma_doc_gia = @p1 AND stt = @p2.
// Trả về câu SQL đã chuyển và số lượng tham số tìm thấy.
// Giữ dấu ? ở chuỗi, tên được bao bằng nháy hoặc ngoặc vuông, và chú thích SQL.
function doiDauHoi(cau) {
  // Nhận diện chuỗi, định danh, chú thích và dấu ? thay vì replace toàn bộ.
  const token = /'(?:''|[^'])*'|"(?:""|[^"])*"|\[(?:\]\]|[^\]])*\]|--[^\r\n]*|\/\*|\?/g;
  let ra = '';
  let viTri = 0;
  let soThamSo = 0;
  let khop;
  while ((khop = token.exec(cau))) {
    ra += cau.slice(viTri, khop.index);
    // Bỏ qua toàn bộ chú thích khối, kể cả chú thích /* ... */ lồng nhau.
    if (khop[0] === '/*') {
      let doSau = 1;
      const dauChuThich = /\/\*|\*\//g;
      dauChuThich.lastIndex = token.lastIndex;
      let dau;
      while (doSau && (dau = dauChuThich.exec(cau))) {
        doSau += dau[0] === '/*' ? 1 : -1;
      }
      token.lastIndex = doSau ? cau.length : dauChuThich.lastIndex;
      ra += cau.slice(khop.index, token.lastIndex);
    // Chỉ đánh số những dấu ? thực sự dùng làm tham số.
    } else if (khop[0] === '?') {
      ra += '@p' + ++soThamSo;
    } else {
      ra += khop[0];
    }
    viTri = token.lastIndex;
  }
  return { cau: ra + cau.slice(viTri), soThamSo };
}

// Tạo request riêng cho từng lần truy vấn và gắn giá trị bằng request.input().
// undefined/null được truyền thành NULL; kiểu dữ liệu do mssql suy luận.
async function taoYeuCau(params) {
  const ketNoi = await layPool();
  const request = ketNoi.request();
  params.forEach((giaTri, i) => request.input('p' + (i + 1), giaTri ?? null));
  return request;
}

// ---------------------------------------------------------------------
// 3. Chuẩn hóa ngày giờ cho giao diện EJS (tương tự dateStrings của MySQL)
// ---------------------------------------------------------------------
// DATE -> 'YYYY-MM-DD'; DATETIME/DATETIME2/SMALLDATETIME -> 'YYYY-MM-DD HH:mm:ss'.
// Chỉ chuyển những giá trị Date thuộc các kiểu trên, giữ nguyên các cột khác.
const KIEU_NGAY_GIO = new Set([sql.DateTime, sql.DateTime2, sql.SmallDateTime]);

function chuanHoaNgay(recordset) {
  // Metadata columns giúp phân biệt DATE và DATETIME do driver trả về.
  const cot = Object.entries(recordset.columns || {});
  return Array.from(recordset, (dong) => {
    const ketQua = { ...dong };
    for (const [ten, { type }] of cot) {
      if (!(dong[ten] instanceof Date)) continue;
      if (type === sql.Date) {
        ketQua[ten] = dong[ten].toISOString().slice(0, 10);
      } else if (KIEU_NGAY_GIO.has(type)) {
        ketQua[ten] = dong[ten].toISOString().slice(0, 19).replace('T', ' ');
      }
    }
    return ketQua;
  });
}

// ---------------------------------------------------------------------
// 4. SELECT/INSERT/UPDATE/DELETE thường
// ---------------------------------------------------------------------
// Ví dụ: truyVan('SELECT * FROM DOC_GIA WHERE ma_doc_gia = ?', ['ND015']).
// SELECT trả về mảng dòng của result set đầu tiên, đã chuẩn hóa ngày giờ.
// Với DML không có result set, trả mảng rỗng kèm affectedRows (số dòng của
// kết quả đếm đầu tiên); rowsAffected chứa toàn bộ các số đếm từ driver.
async function truyVan(cau, params = []) {
  const { cau: cauSql, soThamSo } = doiDauHoi(cau);
  // Kiểm tra số lượng tham số trước khi gửi truy vấn đến CSDL.
  if (soThamSo !== params.length) {
    throw new Error(`Câu SQL cần ${soThamSo} tham số, nhưng nhận ${params.length}.`);
  }
  const request = await taoYeuCau(params);
  const ketQua = await request.query(cauSql);
  const dong = ketQua.recordset ? chuanHoaNgay(ketQua.recordset) : [];
  dong.rowsAffected = ketQua.rowsAffected || [];
  if (!ketQua.recordset) dong.affectedRows = dong.rowsAffected[0] ?? 0;
  return dong;
}

// ---------------------------------------------------------------------
// 5. Gọi thủ tục và hàm SQL Server
// ---------------------------------------------------------------------
// Tên thủ tục/hàm không thể truyền dưới dạng tham số giá trị.
// Chỉ chấp nhận tên hợp lệ và cố định schema dbo để tránh chèn cú pháp SQL.
function tenDoiTuong(ten) {
  if (typeof ten !== 'string' || !/^[A-Za-z_][A-Za-z0-9_]*$/.test(ten)) {
    throw new Error('Tên đối tượng SQL không hợp lệ.');
  }
  return `dbo.[${ten}]`;
}

// Sinh danh sách biến @p1, @p2,...; không ghép giá trị đầu vào vào câu SQL.
function danhSachThamSo(params) {
  return params.map((_, i) => '@p' + (i + 1)).join(', ');
}

// Gọi thủ tục: goiThuTuc('sp_lap_phieu_muon', [...]).
// Trả về mảng các result set (mỗi result set là một mảng dòng).
// Nếu thủ tục không trả SELECT thì kết quả là mảng rỗng; không trả ResultSetHeader.
// EXEC nhận tham số theo đúng thứ tự khai báo trong thủ tục.
async function goiThuTuc(ten, params = []) {
  const doiTuong = tenDoiTuong(ten);
  const request = await taoYeuCau(params);
  const ketQua = await request.query(`EXEC ${doiTuong} ${danhSachThamSo(params)}`);
  return (ketQua.recordsets || []).map(chuanHoaNgay);
}

// Gọi hàm vô hướng bằng SELECT dbo.[ten_ham](...) AS kq.
// Trả về trực tiếp giá trị kq, không phải mảng dòng.
async function goiHam(ten, params = []) {
  const doiTuong = tenDoiTuong(ten);
  const request = await taoYeuCau(params);
  const ketQua = await request.query(`SELECT ${doiTuong}(${danhSachThamSo(params)}) AS kq`);
  return chuanHoaNgay(ketQua.recordset)[0].kq;
}

// ---------------------------------------------------------------------
// 6. Đổi lỗi SQL Server thành thông báo hiển thị cho người dùng
// ---------------------------------------------------------------------
// Lấy mã lỗi SQL Server từ lỗi chính hoặc lỗi gốc của driver.
function soLoi(err) {
  return err.number ?? err.originalError?.info?.number;
}

function thongBaoLoi(err) {
  if (!err) return 'Đã xảy ra lỗi không xác định.';
  // Lỗi nghiệp vụ do thủ tục/trigger ném ra (THROW với mã >= 50000).
  // Giữ nguyên thông báo, kể cả mã BR (ví dụ BR10: ...), để demo đúng ràng buộc.
  // Kiểm tra cả precedingErrors vì lỗi nghiệp vụ có thể nằm trước lỗi cuối.
  const cacLoi = [err, ...(err.precedingErrors || [])];
  const loiNghiepVu = cacLoi.find((loi) => soLoi(loi) >= 50000 && loi.message);
  if (loiNghiepVu) return loiNghiepVu.message;

  const noiDung = err.message || '';
  // Phân loại các lỗi dữ liệu, quyền truy cập và cấu trúc CSDL thường gặp.
  switch (soLoi(err)) {
    // Trùng khóa chính, UNIQUE constraint hoặc unique index.
    case 2627:
    case 2601:
      return 'Dữ liệu bị trùng. Kiểm tra lại mã hoặc thông tin yêu cầu duy nhất.';
    // Mã 547 dùng chung cho CHECK và khóa ngoại; phân biệt theo nội dung lỗi.
    case 547:
      if (/CHECK constraint/i.test(noiDung)) return 'Dữ liệu không thỏa điều kiện kiểm tra.';
      if (/\b(?:DELETE|UPDATE)\b.*\bREFERENCE constraint\b/i.test(noiDung)) {
        return 'Không thể thay đổi dữ liệu vì có bản ghi khác đang tham chiếu.';
      }
      if (/FOREIGN KEY constraint|REFERENCE constraint/i.test(noiDung)) {
        return 'Dữ liệu tham chiếu không hợp lệ. Kiểm tra lại bản ghi liên quan.';
      }
      return 'Dữ liệu vi phạm ràng buộc của CSDL.';
    // Cột NOT NULL chưa có giá trị.
    case 515:
      return 'Thiếu dữ liệu bắt buộc.';
    // Giá trị chuỗi/binary vượt độ dài cột.
    case 8152:
    case 2628:
      return 'Dữ liệu dài hơn độ dài cho phép.';
    // CSDL không tồn tại hoặc tài khoản không mở được CSDL.
    case 911:
    case 4060:
      return 'Không mở được CSDL. Kiểm tra DB_NAME và quyền truy cập của tài khoản SQL Server.';
    // SQL Server từ chối đăng nhập.
    case 18456:
      return 'SQL Server từ chối đăng nhập. Kiểm tra tài khoản và chế độ xác thực.';
    // Thiếu quyền thực thi câu lệnh hoặc truy cập đối tượng.
    case 229:
      return 'Tài khoản SQL Server chưa được cấp quyền cho thao tác này.';
    // Không tìm thấy bảng/đối tượng hoặc stored procedure.
    case 208:
    case 2812:
      return 'Không tìm thấy bảng hoặc thủ tục cần thiết. Kiểm tra DB_NAME và các file SQL đã nạp.';
    default:
      break;
  }

  // Phân loại lỗi kết nối và timeout theo mã lỗi của thư viện mssql.
  switch (err.code) {
    case 'ELOGIN':
      return 'Đăng nhập SQL Server thất bại. Kiểm tra DB_USER, DB_PASSWORD và DB_NAME.';
    // Phân biệt timeout khi thực thi câu lệnh và khi mở kết nối.
    case 'ETIMEOUT':
      return err.name === 'RequestError'
        ? 'Truy vấn SQL Server vượt quá thời gian chờ.'
        : 'Kết nối SQL Server vượt quá thời gian chờ. Kiểm tra dịch vụ và cổng TCP.';
    // Lỗi socket, tìm instance hoặc kết nối chưa mở.
    case 'ESOCKET':
    case 'EINSTLOOKUP':
    case 'ECONNREFUSED':
    case 'ENOTOPEN':
      return 'Không kết nối được SQL Server. Kiểm tra TCP/IP, DB_HOST và DB_PORT hoặc DB_INSTANCE.';
    default:
      // Lỗi khác: ghi chi tiết ở terminal, không hiện thông tin nội bộ lên web.
      console.error(err);
      return 'Không thể hoàn tất thao tác. Xem lỗi chi tiết trong terminal chạy ứng dụng.';
  }
}

// ---------------------------------------------------------------------
// 7. Các hàm dùng chung cho route và script kiểm tra CSDL
// ---------------------------------------------------------------------
// Xuất pool để script kiểm tra có thể gọi pool.close() khi chạy xong.
// Các route web tái sử dụng pool, không đóng pool sau từng truy vấn.
module.exports = { pool, layPool, truyVan, goiThuTuc, goiHam, thongBaoLoi, doiDauHoi };
