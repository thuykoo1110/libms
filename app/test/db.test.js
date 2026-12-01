// Kiểm thử phần thuần của db.js (không cần SQL Server): đổi ? thành @p1.. và dịch lỗi.
const test = require('node:test');
const assert = require('node:assert');
const { doiDauHoi, thongBaoLoi } = require('../db');

test('doiDauHoi: đánh số tham số theo thứ tự', () => {
  const r = doiDauHoi('SELECT * FROM NGUOI_DUNG WHERE ten_dang_nhap = ? AND email = ?');
  assert.strictEqual(r.cau, 'SELECT * FROM NGUOI_DUNG WHERE ten_dang_nhap = @p1 AND email = @p2');
  assert.strictEqual(r.soThamSo, 2);
});

test('doiDauHoi: bỏ qua dấu ? nằm trong chuỗi', () => {
  const r = doiDauHoi("SELECT '?' AS a, 'it''s ?' AS b WHERE x = ?");
  assert.strictEqual(r.cau, "SELECT '?' AS a, 'it''s ?' AS b WHERE x = @p1");
  assert.strictEqual(r.soThamSo, 1);
});

test('thongBaoLoi: THROW 500xx hiện nguyên văn mã BR', () => {
  assert.strictEqual(thongBaoLoi({ number: 50022, message: 'BR22: chu trinh' }), 'BR22: chu trinh');
});

test('thongBaoLoi: lỗi hệ thống của SQL Server', () => {
  assert.match(thongBaoLoi({ number: 2627, message: 'Violation of UNIQUE KEY' }), /trung/);
  assert.match(thongBaoLoi({ number: 547, message: 'The INSERT statement conflicted with the CHECK constraint "chk_x"' }), /CHECK/);
  assert.match(thongBaoLoi({ number: 547, message: 'The DELETE statement conflicted with the REFERENCE constraint "fk_x"' }), /BR19/);
  assert.match(thongBaoLoi({ number: 547, message: 'The INSERT statement conflicted with the FOREIGN KEY constraint "fk_x"' }), /khoa ngoai/);
  assert.match(thongBaoLoi({ code: 'ESOCKET', message: 'x' }), /Khong ket noi/);
});
