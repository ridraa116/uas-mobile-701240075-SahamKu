import '../models/stock.dart';
import 'api_client.dart';

/// CRUD data saham di server (MySQL).
class StockService {
  StockService(this.token);

  final String token;

  Future<List<Stock>> getStocks() async {
    final data = await apiRequest('GET', 'stocks.php', token: token);
    return (data['stocks'] as List)
        .map((item) => Stock.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> insertStock(Stock stock) async {
    await apiRequest('POST', 'stocks.php', body: stock.toJson(), token: token);
  }

  Future<void> updateStock(Stock stock) async {
    await apiRequest('PUT', 'stocks.php?id=${stock.id}', body: stock.toJson(), token: token);
  }

  Future<void> deleteStock(int id) async {
    await apiRequest('DELETE', 'stocks.php?id=$id', token: token);
  }
}
