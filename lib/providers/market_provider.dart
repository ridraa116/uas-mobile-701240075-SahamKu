import 'package:flutter/foundation.dart';

import '../models/holding.dart';
import '../models/stock.dart';
import '../models/trade.dart';
import '../services/database_service.dart';
import '../services/stock_service.dart';
import '../utils/trade_logic.dart';

/// State aplikasi yang dipakai bersama oleh beberapa halaman.
class MarketProvider extends ChangeNotifier {
  MarketProvider(this._database, this._stockService, {required this.isAdmin});

  final DatabaseService _database;
  final StockService _stockService;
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

  /// Memuat ulang tanpa layar loading, dipakai saat daftar ditarik ke bawah.
  Future<void> refresh() async {
    await _fetch();
    notifyListeners();
  }

  Future<void> _fetch() async {
    stocks = await _stockService.getStocks();
    // Admin tidak bertransaksi, jadi tidak perlu data lokal.
    if (isAdmin) return;
    await _fetchLocal();
  }

  Future<void> _fetchLocal() async {
    holdings = await _database.getHoldings();
    trades = await _database.getTrades();
    balance = await _database.getBalance();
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
    await _stockService.insertStock(stock);
    await refresh();
  }

  Future<void> updateStock(Stock stock) async {
    await _stockService.updateStock(stock);
    await refresh();
  }

  Future<void> deleteStock(int id) async {
    await _stockService.deleteStock(id);
    await refresh();
  }

  Future<void> trade(Stock stock, TradeType type, int lots) async {
    // Ambil harga terbaru dulu, karena admin bisa mengubahnya kapan saja.
    await refresh();
    final latest = stockById(stock.id!);
    if (latest == null || (type == TradeType.buy && !latest.isActive)) {
      throw StateError('Saham sudah tidak dijual');
    }
    if (latest.price != stock.price) {
      throw StateError('Harga berubah. Periksa lagi totalnya.');
    }
    await _database.executeTrade(stock: latest, type: type, lots: lots);
    // Cukup data lokal, agar transaksi yang sudah tersimpan tidak dianggap gagal
    // bila koneksi putus.
    await _fetchLocal();
    notifyListeners();
  }
}
