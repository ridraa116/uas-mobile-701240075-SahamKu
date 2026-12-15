import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/holding.dart';
import '../models/stock.dart';
import '../models/trade.dart';
import '../models/user.dart';
import '../utils/password.dart';
import '../utils/trade_logic.dart';

/// Akun admin bawaan. Admin tidak bisa didaftarkan lewat aplikasi.
const String adminEmail = 'admin@sahamku.com';
const String adminPassword = 'admin123';

/// Semua akses SQLite ada di sini.
class DatabaseService {
  Future<Database>? _db;

  Future<Database> get database => _db ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'sahamku_v3.db');
    return openDatabase(path, version: 1, onCreate: _create);
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE stocks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        previous_price INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE holdings(
        user_id INTEGER NOT NULL,
        stock_id INTEGER NOT NULL,
        lots INTEGER NOT NULL,
        average_price REAL NOT NULL,
        PRIMARY KEY (user_id, stock_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE trades(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        code TEXT NOT NULL,
        type TEXT NOT NULL,
        lots INTEGER NOT NULL,
        price INTEGER NOT NULL,
        total INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute(
        'CREATE TABLE accounts(user_id INTEGER PRIMARY KEY, balance INTEGER NOT NULL)');

    final salt = generateSalt();
    await db.insert('users', {
      'name': 'Admin Sekuritas',
      'email': adminEmail,
      'password_hash': hashPassword(adminPassword, salt),
      'salt': salt,
      'role': 'admin',
    });

    // Harga contoh ini fiktif, hanya untuk simulasi.
    const samples = [
      Stock(code: 'BBCA', name: 'Bank Central Asia', price: 9000, previousPrice: 8900),
      Stock(code: 'BBRI', name: 'Bank Rakyat Indonesia', price: 4200, previousPrice: 4300),
      Stock(code: 'TLKM', name: 'Telkom Indonesia', price: 3000, previousPrice: 2950),
      Stock(code: 'ASII', name: 'Astra International', price: 5100, previousPrice: 5100),
    ];
    for (final stock in samples) {
      await db.insert('stocks', stock.toMap());
    }
  }

  // ---------- Akun ----------

  /// Mendaftarkan user baru. Mengembalikan null bila email sudah dipakai.
  Future<User?> createUser(String name, String email, String password) async {
    final db = await database;
    return db.transaction((txn) async {
      final existing = await txn.query('users', where: 'email = ?', whereArgs: [email]);
      if (existing.isNotEmpty) return null;
      final salt = generateSalt();
      final id = await txn.insert('users', {
        'name': name,
        'email': email,
        'password_hash': hashPassword(password, salt),
        'salt': salt,
        'role': 'user',
      });
      await txn.insert('accounts', {'user_id': id, 'balance': initialBalance});
      return User(id: id, name: name, email: email, role: 'user');
    });
  }

  /// Mengembalikan null bila email atau password salah.
  Future<User?> findUser(String email, String password) async {
    final db = await database;
    final rows = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (rows.isEmpty) return null;
    final row = rows.first;
    if (hashPassword(password, row['salt'] as String) != row['password_hash']) return null;
    return User.fromMap(row);
  }

  Future<User?> userById(int id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  // ---------- Saham (CRUD oleh admin) ----------

  Future<List<Stock>> getStocks() async {
    final db = await database;
    final rows = await db.query('stocks', orderBy: 'code');
    return rows.map(Stock.fromMap).toList();
  }

  Future<void> insertStock(Stock stock) async {
    final db = await database;
    // Kode yang pernah dihapus diaktifkan kembali.
    final revived = await db.update(
      'stocks',
      stock.toMap()..remove('id'),
      where: 'code = ? AND is_active = 0',
      whereArgs: [stock.code],
    );
    if (revived == 0) await db.insert('stocks', stock.toMap());
  }

  Future<void> updateStock(Stock stock) async {
    final db = await database;
    await db.update('stocks', stock.toMap(), where: 'id = ?', whereArgs: [stock.id]);
  }

  /// Saham hanya dinonaktifkan agar user yang memilikinya masih bisa menjual.
  Future<void> deleteStock(int id) async {
    final db = await database;
    await db.update('stocks', {'is_active': 0}, where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Data milik user ----------

  Future<List<Holding>> getHoldings(int userId) async {
    final db = await database;
    final rows = await db.query('holdings', where: 'user_id = ?', whereArgs: [userId]);
    return rows.map(Holding.fromMap).toList();
  }

  Future<List<Trade>> getTrades(int userId) async {
    final db = await database;
    final rows = await db.query('trades',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'id DESC');
    return rows.map(Trade.fromMap).toList();
  }

  Future<int> getBalance(int userId) async {
    final db = await database;
    final rows = await db.query('accounts', where: 'user_id = ?', whereArgs: [userId]);
    return rows.first['balance'] as int;
  }

  /// Menyimpan transaksi. Saldo, portofolio, dan riwayat diubah sekaligus;
  /// bila salah satu gagal, semuanya dibatalkan (database transaction).
  Future<void> executeTrade({
    required int userId,
    required Stock stock,
    required TradeType type,
    required int lots,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      const byUser = 'user_id = ?';
      const byStock = 'user_id = ? AND stock_id = ?';
      final account = await txn.query('accounts', where: byUser, whereArgs: [userId]);
      final balance = account.first['balance'] as int;
      final rows = await txn.query('holdings', where: byStock, whereArgs: [userId, stock.id]);
      final old = rows.isEmpty ? null : Holding.fromMap(rows.first);
      final ownedLots = old?.lots ?? 0;
      final total = tradeTotal(stock.price, lots);
      final isBuy = type == TradeType.buy;

      final error = validateLots(
        input: '$lots',
        isBuy: isBuy,
        price: stock.price,
        balance: balance,
        ownedLots: ownedLots,
      );
      if (error != null) throw StateError(error);

      final newLots = isBuy ? ownedLots + lots : ownedLots - lots;
      if (newLots == 0) {
        await txn.delete('holdings', where: byStock, whereArgs: [userId, stock.id]);
      } else {
        final average = isBuy
            ? newAveragePrice(
                oldLots: ownedLots,
                oldAverage: old?.averagePrice ?? 0,
                buyLots: lots,
                buyPrice: stock.price,
              )
            : old!.averagePrice;
        final holding = Holding(stockId: stock.id!, lots: newLots, averagePrice: average);
        await txn.insert(
          'holdings',
          {'user_id': userId, ...holding.toMap()},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await txn.update(
        'accounts',
        {'balance': isBuy ? balance - total : balance + total},
        where: byUser,
        whereArgs: [userId],
      );
      final trade = Trade(
        code: stock.code,
        type: type,
        lots: lots,
        price: stock.price,
        total: total,
        createdAt: DateTime.now(),
      );
      await txn.insert('trades', {'user_id': userId, ...trade.toMap()});
    });
  }
}
