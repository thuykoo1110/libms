// =====================================================================
// LibMS app | lib/ma_tu_dong.js (mảng E: Linh)
// Sinh mã tiếp theo cho các thủ tục bắt app truyền sẵn mã (phiếu mượn, phiếu phạt, tài liệu).
// Ví dụ: layMaMoi('PHIEU_MUON', 'ma_phieu_muon', 'PM', 3) -> ['PM013'] (khi mã lớn nhất hiện có là PM012)
// Tên bảng, tên cột, tiền tố do code truyền vào (không lấy từ người dùng) và vẫn được kiểm tra mẫu.
// =====================================================================
const { truyVan } = require('../db');

async function layMaMoi(bang, cot, tienTo, soChuSo, soLuong = 1) {
  if (!/^[A-Z_]+$/.test(bang) || !/^[a-z_]+$/.test(cot) || !/^[A-Z]{1,4}$/.test(tienTo)) {
    throw new Error('Tham so sinh ma khong hop le');
  }
  const kq = await truyVan(
    `SELECT MAX(TRY_CAST(SUBSTRING(${cot}, ${tienTo.length + 1}, 10) AS int)) AS so
     FROM ${bang} WHERE ${cot} LIKE '${tienTo}[0-9]%'`);
  const dau = (kq[0] && kq[0].so ? Number(kq[0].so) : 0) + 1;
  return Array.from({ length: soLuong }, (_, i) => tienTo + String(dau + i).padStart(soChuSo, '0'));
}

module.exports = { layMaMoi };
