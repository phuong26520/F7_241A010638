import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/ghi_chu.dart';

class Csdl {
  Csdl._tao();
  static final Csdl instance = Csdl._tao();

  static const _tenTep = 'ghi_chu.db';
  static const _phienBan = 2;
  static const bang = 'ghi_chu';
  static const cId = 'id';
  static const cTieuDe = 'tieu_de';
  static const cNoiDung = 'noi_dung';
  static const cGhim = 'ghim';
  static const cCapNhat = 'cap_nhat_luc';

  Database? _db;

  Future<Database> _moDb() async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), _tenTep);
    _db = await openDatabase(
      path,
      version: _phienBan,
      onCreate: _taoBang,
      onUpgrade: _nangCap,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
    return _db!;
  }

  Future<void> _taoBang(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $bang (
        $cId INTEGER PRIMARY KEY AUTOINCREMENT,
        $cTieuDe TEXT NOT NULL,
        $cNoiDung TEXT NOT NULL DEFAULT '',
        $cGhim INTEGER NOT NULL DEFAULT 0,
        $cCapNhat INTEGER NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_cap_nhat ON $bang($cCapNhat DESC)');
    await _themMau(db);
  }

  Future<void> _nangCap(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE $bang ADD COLUMN $cGhim INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future<void> _themMau(Database db) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    batch.insert(bang, {
      cTieuDe: 'Chào mừng',
      cNoiDung: 'Vuốt sang trái để xóa. Bấm vào ghi chú để sửa.',
      cGhim: 1,
      cCapNhat: now,
    });
    batch.insert(bang, {
      cTieuDe: 'Mẹo nhỏ',
      cNoiDung: 'Dùng ô tìm kiếm để lọc theo tiêu đề hoặc nội dung.',
      cGhim: 0,
      cCapNhat: now - 60000,
    });
    await batch.commit(noResult: true);
  }

  Future<int> them(GhiChu ghiChu) async {
    return (await _moDb()).insert(bang, ghiChu.toMap());
  }

  Future<List<GhiChu>> danhSach({String tuKhoa = '', bool theoTieuDe = false}) async {
    final db = await _moDb();
    String? where;
    List<Object?>? whereArgs;
    if (tuKhoa.trim().isNotEmpty) {
      where = '$cTieuDe LIKE ? OR $cNoiDung LIKE ?';
      final mau = '%${tuKhoa.trim()}%';
      whereArgs = [mau, mau];
    }
    final rows = await db.query(
      bang,
      where: where,
      whereArgs: whereArgs,
      orderBy: theoTieuDe
          ? '$cGhim DESC, $cTieuDe COLLATE NOCASE ASC'
          : '$cGhim DESC, $cCapNhat DESC',
    );
    return rows.map(GhiChu.fromMap).toList();
  }

  Future<int> dem() async {
    final result = await (await _moDb()).rawQuery('SELECT COUNT(*) FROM $bang');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> capNhat(GhiChu ghiChu) async {
    if (ghiChu.id == null) throw ArgumentError('Ghi chú chưa có id');
    return (await _moDb()).update(
      bang,
      ghiChu.toMap(),
      where: '$cId = ?',
      whereArgs: [ghiChu.id],
    );
  }

  Future<int> doiGhim(int id, bool ghim) async {
    return (await _moDb()).update(
      bang,
      {cGhim: ghim ? 1 : 0, cCapNhat: DateTime.now().millisecondsSinceEpoch},
      where: '$cId = ?',
      whereArgs: [id],
    );
  }

  Future<int> xoa(int id) async {
    return (await _moDb()).delete(bang, where: '$cId = ?', whereArgs: [id]);
  }

  Future<int> xoaHet() async {
    late int count;
    final db = await _moDb();
    await db.transaction((txn) async {
      count = await txn.delete(bang);
    });
    return count;
  }

  Future<void> dong() async {
    await _db?.close();
    _db = null;
  }
}
