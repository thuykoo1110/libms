// Nạp các script của nhóm trên cùng một kết nối, trong một giao dịch.
const fs = require('node:fs');
const path = require('node:path');
const { layPool, pool } = require('./db');

const root = path.resolve(__dirname, '..');
const folders = ['schema', 'fk', 'check', 'index', 'seed', 'functions', 'procedures', 'triggers'];
const modules = ['A_nguoi_dung', 'B_tai_lieu', 'C_muon_tra', 'D_dat_truoc_phat', 'E_ca_truc_thong_ke'];

async function init() {
  const db = await layPool();
  const transaction = db.transaction();
  let rolledBack = false;
  transaction.on('rollback', () => { rolledBack = true; });
  await transaction.begin();
  try {
    await transaction.request().batch(`
      SET XACT_ABORT ON;
      SET ANSI_NULLS ON;
      SET ANSI_PADDING ON;
      SET ANSI_WARNINGS ON;
      SET ARITHABORT ON;
      SET CONCAT_NULL_YIELDS_NULL ON;
      SET QUOTED_IDENTIFIER ON;
      SET NUMERIC_ROUNDABORT OFF;
      IF DB_ID() <= 4 THROW 51000, N'Hãy chọn CSDL demo mới trong app/.env.', 1;
      IF EXISTS (SELECT 1 FROM sys.objects WHERE is_ms_shipped=0)
        THROW 51000, N'CSDL đã có đối tượng. Dùng CSDL trống hoặc khởi động app nếu đã cài.', 1;
      IF COLLATIONPROPERTY(CONVERT(sysname,DATABASEPROPERTYEX(DB_NAME(),'Collation')),'CodePage') <> 65001
        THROW 51000, N'CSDL demo cần collation UTF8 để lưu tiếng Việt.', 1;`);
    for (const folder of folders) {
      for (const moduleName of modules) {
        const file = path.join(folder, moduleName + '.sql');
        const source = fs.readFileSync(path.join(root, file), 'utf8');
        // Các script SSMS chọn libms. Giữ CSDL mà thành viên đã chọn trong .env.
        const batches = source.replace(/^\s*USE\s+libms\s*;[ \t]*\r?$/gim, '')
          .split(/^\s*GO[ \t]*\r?$/gim);
        for (const [i, batch] of batches.entries()) {
          if (!batch.trim()) continue;
          try {
            let sql = batch;
            if (folder === 'procedures') {
              // Bỏ qua phần chú thích đầu batch khi nhận diện khai báo.
              const declaration = /^((?:\s+|--[^\r\n]*(?:\r?\n|$)|\/\*[\s\S]*?\*\/)*)CREATE\s+OR\s+ALTER\s+PROC(?:EDURE)?\s+(dbo\.\w+)\b/i;
              const match = declaration.exec(batch);
              if (match) {
                const result = await transaction.request()
                  .input('procedureName', match[2])
                  .query("SELECT OBJECT_ID(@procedureName, 'P') AS id");
                const verb = result.recordset[0].id == null ? 'CREATE' : 'ALTER';
                sql = batch.replace(declaration, (_, prefix, name) =>
                  prefix + verb + ' PROCEDURE ' + name);
              }
            }
            await transaction.request().batch(sql);
          } catch (error) {
            const details = [...(error.precedingErrors || []), error].map(e =>
              'Mã ' + (e.number ?? '?') + ' | dòng ' + (e.lineNumber ?? '?') + ' | ' + e.message);
            throw new Error(file + ' (batch ' + (i + 1) + ')\n' + details.join('\n'));
          }
        }
        console.log('Đã nạp ' + file);
      }
    }
    await transaction.commit();
    console.log('Đã khởi tạo CSDL demo thành công.');
  } catch (error) {
    if (!rolledBack) await transaction.rollback().catch(() => {});
    throw error;
  }
}

init().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
}).finally(() => pool.close());
