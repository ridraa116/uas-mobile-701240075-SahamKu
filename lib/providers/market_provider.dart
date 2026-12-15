import 'package:flutter/foundation.dart';

import '../models/holding.dart';
import '../models/stock.dart';
import '../models/trade.dart';
import '../services/database_service.dart';
import '../utils/trade_logic.dart';

/// State saham, portofolio, dan riwayat yang dipakai beberapa halaman.
class MarketProvider extends ChangeNotifier {
  MarketProvider(this._database, this.userId, {required this.isAdmin});

  final DatabaseService _database;
  final int userId;
  final bool isAdmin;

  List<Stock> stocks = [];
  List<Holding> holdings = [];
  List<Trade> trades = [];
  int balance = 0;
  bool isLoading = true;
  String? error;

  Future<void> loadAll() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await _fetch();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> _fetch() async {
    stocks = await _database.getStocks();
    // Admin tidak bertransaksi, jadi tidak punya saldo dan portofolio.
    if (isAdmin) return;
    holdings = await _database.getHoldings(userId);
    trades = await _database.getTrades(userId);
    balance = await _database.getBalance(userId);
  }

  Future<void> _reload() async {
    await _fetch();
    notifyListeners();
  }

  /// Saham yang masih dijual di pasar.
  List<Stock> get activeStocks => stocks.where((s) => s.isActive).toList();

  Stock? stockById(int id) {
    for (final stock in stocks) {
      if (stock.id == id) return stock;
    }
    return null;
  }

  Holding? holdingFor(int stockId) {
    for (final holding in holdings) {
      if (holding.stockId == stockId) return holding;
    }
    return null;
  }

  /// Nilai seluruh saham yang dimiliki dengan harga saat ini.
  int get portfolioValue {
    var total = 0;
    for (final h in holdings) {
      final stock = stockById(h.stockId);
      if (stock != null) total += tradeTotal(stock.price, h.lots);
    }
    return total;
  }

  /// Keuntungan atau kerugian yang belum direalisasikan.
  double get profitLoss {
    var cost = 0.0;
    for (final h in holdings) {
      cost += h.averagePrice * h.lots * sharesPerLot;
    }
    return portfolioValue - cost;
  }

  Future<void> addStock(Stock stock) async {
    await _database.insertStock(stock);
    await _reload();
  }

  Future<void> updateStock(Stock stock) async {
    await _database.updateStock(stock);
    await _reload();
  }

  Future<void> deleteStock(int id) async {
    await _database.deleteStock(id);
    await _reload();
  }

  Future<void> trade(Stock stock, TradeType type, int lots) async {
    if (type == TradeType.buy && !stock.isActive) {
      throw StateError('Saham sudah tidak dijual');
    }
    await _database.executeTrade(userId: userId, stock: stock, type: type, lots: lots);
    await _reload();
  }
}
