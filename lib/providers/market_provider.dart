import 'package:flutter/foundation.dart';

import '../models/holding.dart';
import '../models/stock.dart';
import '../models/trade.dart';
import '../services/database_service.dart';
import '../utils/trade_logic.dart';

/// State aplikasi yang dipakai bersama oleh beberapa halaman.
class MarketProvider extends ChangeNotifier {
  MarketProvider(this._service);

  final DatabaseService _service;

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
      await _refresh();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> _refresh() async {
    stocks = await _service.getStocks();
    holdings = await _service.getHoldings();
    trades = await _service.getTrades();
    balance = await _service.getBalance();
  }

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
    await _service.insertStock(stock);
    await _refresh();
    notifyListeners();
  }

  Future<void> updateStock(Stock stock) async {
    await _service.updateStock(stock);
    await _refresh();
    notifyListeners();
  }

  Future<void> deleteStock(int id) async {
    if (holdingFor(id) != null) {
      throw StateError('Jual dulu saham ini sebelum menghapusnya');
    }
    await _service.deleteStock(id);
    await _refresh();
    notifyListeners();
  }

  Future<void> trade(Stock stock, TradeType type, int lots) async {
    await _service.executeTrade(stock: stock, type: type, lots: lots);
    await _refresh();
    notifyListeners();
  }
}
