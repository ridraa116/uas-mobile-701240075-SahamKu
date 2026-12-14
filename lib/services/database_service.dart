import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/holding.dart';
import '../models/stock.dart';
import '../models/trade.dart';
import '../utils/trade_logic.dart';

/// Data milik user (saldo, portofolio, riwayat) disimpan di SQLite.
class DatabaseService {
  DatabaseService(this.userId);

  final int userId;
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'sahamku_v2_$userId.db');
    return openDatabase(path, version: 1, onCreate: _create);
  }

  Future<void> _create(Database db, int version) async {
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
