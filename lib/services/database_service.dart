import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/holding.dart';
import '../models/stock.dart';
import '../models/trade.dart';
import '../utils/trade_logic.dart';

/// Semua akses SQLite ada di sini.
class DatabaseService {
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'sahamku.db');
    return openDatabase(path, version: 1, onCreate: _create);
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE stocks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        previous_price INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE holdings(
        stock_id INTEGER PRIMARY KEY,
        lots INTEGER NOT NULL,
        average_price REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE trades(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL,
        type TEXT NOT NULL,
        lots INTEGER NOT NULL,
        price INTEGER NOT NULL,
        total INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE TABLE account(balance INTEGER NOT NULL)');
    await db.insert('account', {'balance': initialBalance});

    // Data contoh. Harga ini fiktif, hanya untuk simulasi.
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

  Future<List<Stock>> getStocks() async {
    final db = await database;
    final rows = await db.query('stocks', orderBy: 'code');
    return rows.map(Stock.fromMap).toList();
  }

  Future<void> insertStock(Stock stock) async {
    final db = await database;
    await db.insert('stocks', stock.toMap());
  }

  Future<void> updateStock(Stock stock) async {
    final db = await database;
    await db.update('stocks', stock.toMap(), where: 'id = ?', whereArgs: [stock.id]);
  }

  Future<void> deleteStock(int id) async {
    final db = await database;
    await db.delete('stocks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Holding>> getHoldings() async {
    final db = await database;
    final rows = await db.query('holdings');
    return rows.map(Holding.fromMap).toList();
  }

  Future<List<Trade>> getTrades() async {
    final db = await database;
    final rows = await db.query('trades', orderBy: 'id DESC');
    return rows.map(Trade.fromMap).toList();
  }

  Future<int> getBalance() async {
    final db = await database;
    final rows = await db.query('account');
    return rows.first['balance'] as int;
  }

  /// Menyimpan transaksi. Saldo, portofolio, dan riwayat diubah sekaligus;
  /// bila salah satu gagal, semuanya dibatalkan (database transaction).
  Future<void> executeTrade({
    required Stock stock,
    required TradeType type,
    required int lots,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      final account = await txn.query('account');
      final balance = account.first['balance'] as int;
      final rows = await txn.query('holdings', where: 'stock_id = ?', whereArgs: [stock.id]);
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
        await txn.delete('holdings', where: 'stock_id = ?', whereArgs: [stock.id]);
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
        await txn.insert('holdings', holding.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }

      await txn.update('account', {'balance': isBuy ? balance - total : balance + total});
      final trade = Trade(
        code: stock.code,
        type: type,
        lots: lots,
        price: stock.price,
        total: total,
        createdAt: DateTime.now(),
      );
      await txn.insert('trades', trade.toMap());
    });
  }
}
