// =====================================================================
// LibMS app | db.js  (mảng A: Thùy)  -- SQL Server (thư viện `mssql`)
// Connection pool dùng chung. Mọi truy vấn đi qua truyVan() / goiThuTuc() /
// goiHam() và truyền tham số bằng dấu ? (chống SQL injection), KHÔNG nối chuỗi.
//
// Vì sao vẫn giữ dấu ?: các mảng B-E đã viết route theo kiểu `truyVan(sql, [a, b])`.
// Hàm doiDauHoi() đổi ? thành @p1, @p2... trước khi gửi cho SQL Server, nên
// route của mọi người không phải sửa. Dấu ? nằm trong chuỗi '...' được bỏ qua.
// =====================================================================
require('dotenv').config();
const sql = require('mssql');

const cauHinh = {
  server: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'libms',
  user: process.env.DB_USER || 'sa',
  password: process.env.DB_PASSWORD || '',
  // Có DB_INSTANCE (ví dụ SQLEXPRESS) thì KHÔNG đặt port: SQL Server Browser tự tìm cổng.
  ...(process.env.DB_INSTANCE ? {} : { port: Number(process.env.DB_PORT || 1433) }),
  options: {
    instanceName: process.env.DB_INSTANCE || undefined,
    encrypt: process.env.DB_ENCRYPT === 'true',          // máy cá nhân: tắt cho đơn giản
    trustServerCertificate: true,                         // chứng chỉ tự ký của SQL Server cài sẵn
    enableArithAbort: true,
  },
  pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
  requestTimeout: 30000,
};

// Tạo pool lười (lần gọi đầu mới kết nối) để server vẫn khởi động được khi SQL Server chưa bật;
// nếu kết nối hỏng thì bỏ pool cũ để lần sau thử lại.
let poolPromise = null;
function layPool() {
  if (!poolPromise) {
    poolPromise = new sql.ConnectionPool(cauHinh).connect().catch((err) => {
      poolPromise = null;
      throw err;
    });
  }
  return poolPromise;
}

// Đổi ? thành @p1, @p2... (bỏ qua ? nằm trong chuỗi '...'). Trả về { cau, soThamSo }.
function doiDauHoi(cau) {
  let ra = '';
  let dem = 0;
  let trongChuoi = false;
  for (let i = 0; i < cau.length; i++) {
    const c = cau[i];
    if (c === "'") {
      // '' bên trong chuỗi là dấu nháy thoát, cứ đảo cờ hai lần là về đúng trạng thái
      trongChuoi = !trongChuoi;
      ra += c;
    } else if (c === '?' && !trongChuoi) {
      dem += 1;
      ra += '@p' + dem;
    } else {
      ra += c;
    }
  }
  return { cau: ra, soThamSo: dem };
}

// Gắn tham số @p1.. vào request. Kiểu dữ liệu để mssql tự suy ra từ giá trị JS
// (chuỗi -> NVARCHAR nên tiếng Việt có dấu không bị mất).
function ganThamSo(request, params) {
  params.forEach((giaTri, i) => request.input('p' + (i + 1), giaTri === undefined ? null : giaTri));
  return request;
}

// DATE/DATETIME trả về Date của JS; đổi sang chuỗi để view hiện đúng ngày, không lệch múi giờ.
//   DATE -> 'YYYY-MM-DD'      DATETIME/DATETIME2 -> 'YYYY-MM-DD HH:MM:SS'
function chuanHoaNgay(recordset) {
  const cot = recordset.columns || {};
  const tenCotNgay = Object.keys(cot).filter((k) => cot[k].type === sql.Date);
  const tenCotGio = Object.keys(cot).filter((k) => cot[k].type === sql.DateTime || cot[k].type === sql.DateTime2 || cot[k].type === sql.SmallDateTime);
  const dong = Array.from(recordset);
  for (const r of dong) {
    for (const k of tenCotNgay) if (r[k] instanceof Date) r[k] = r[k].toISOString().slice(0, 10);
    for (const k of tenCotGio) if (r[k] instanceof Date) r[k] = r[k].toISOString().slice(0, 19).replace('T', ' ');
  }
  return dong;
}

// SELECT/INSERT/UPDATE/DELETE thường. Trả về mảng dòng (SELECT); với lệnh ghi, mảng rỗng
// nhưng có thuộc tính .rowsAffected (mảng số dòng bị ảnh hưởng).
async function truyVan(cau, params = []) {
  const { cau: cauSql } = doiDauHoi(cau);
  const pool = await layPool();
  const kq = await ganThamSo(pool.request(), params).query(cauSql);
  const dong = kq.recordset ? chuanHoaNgay(kq.recordset) : [];
  dong.rowsAffected = kq.rowsAffected;
  return dong;
}

const TEN_HOP_LE = /^[A-Za-z_][A-Za-z0-9_]*$/;

// Gọi thủ tục: goiThuTuc('sp_lap_phieu_muon', ['ND015', 'TH005', ...]).
// Tham số truyền THEO VỊ TRÍ (đúng thứ tự khai báo của thủ tục): EXEC dbo.sp @p1, @p2...
// Trả về mảng các result set (mỗi SELECT trong thủ tục là một phần tử); thủ tục không SELECT thì mảng rỗng.
// Tên thủ tục được kiểm tra chặt vì không thể truyền tên bằng tham số.
async function goiThuTuc(ten, params = []) {
  if (!TEN_HOP_LE.test(ten)) throw new Error('Ten thu tuc khong hop le: ' + ten);
  const cho = params.map((_, i) => '@p' + (i + 1)).join(', ');
  const pool = await layPool();
  const kq = await ganThamSo(pool.request(), params).query(`EXEC dbo.${ten} ${cho}`);
  return (kq.recordsets || []).map(chuanHoaNgay);
}

// Gọi hàm vô hướng: goiHam('fn_lay_tham_so', ['SO_NGAY_MUON', 'sinh_vien']) -> '14'
async function goiHam(ten, params = []) {
  if (!TEN_HOP_LE.test(ten)) throw new Error('Ten ham khong hop le: ' + ten);
  const cho = params.map((_, i) => '@p' + (i + 1)).join(', ');
  const pool = await layPool();
  const kq = await ganThamSo(pool.request(), params).query(`SELECT dbo.${ten}(${cho}) AS kq`);
  return kq.recordset[0].kq;
}

// Đổi lỗi SQL Server thành câu hiển thị cho người dùng.
// Lỗi nghiệp vụ do THROW 500xx (số 50000 trở lên) mang nguyên văn 'BRxx: ...' nên hiện nguyên văn
// để cô thấy trigger/thủ tục chặn đúng. Các lỗi hệ thống còn lại dịch theo err.number.
function thongBaoLoi(err) {
  if (!err) return 'Loi khong xac dinh';
  const so = err.number || (err.originalError && err.originalError.info && err.originalError.info.number);
  const nd = err.message || '';

  if (so >= 50000) return nd;                          // THROW của thủ tục/trigger (BR, FR)
  switch (so) {
    case 2627:
    case 2601:
      return 'Du lieu bi trung (UNIQUE/khoa chinh): ' + nd;
    case 547:
      if (/CHECK constraint/i.test(nd)) return 'Vi pham rang buoc CHECK: ' + nd;      // tên chk_<bang>_<y_nghia>
      if (/REFERENCE constraint/i.test(nd)) return 'Khong xoa duoc vi dang duoc tham chieu (BR19): ' + nd;
      return 'Tham chieu khong ton tai (khoa ngoai): ' + nd;
    case 515:
      return 'Thieu du lieu bat buoc: ' + nd;
    case 8152:
    case 2628:
      return 'Du lieu qua dai so voi cot: ' + nd;
    case 4060:
      return 'Chua co database libms. Chay run_all cho SQL Server truoc.';
    case 18456:
      return 'Sai tai khoan/mat khau SQL Server trong file .env (can bat che do SQL Server and Windows Authentication).';
    default:
  }
  switch (err.code) {
    case 'ELOGIN':
      return 'Dang nhap SQL Server that bai. Kiem tra DB_USER, DB_PASSWORD, DB_NAME trong file .env: ' + nd;
    case 'ESOCKET':
    case 'ETIMEOUT':
    case 'ECONNREFUSED':
      return 'Khong ket noi duoc SQL Server. Kiem tra dich vu SQL Server dang chay, DB_HOST/DB_PORT/DB_INSTANCE (bat TCP/IP) trong file .env.';
    default:
      console.error(err);
      return 'Loi he thong: ' + nd;
  }
}

module.exports = { layPool, truyVan, goiThuTuc, goiHam, thongBaoLoi, doiDauHoi };
