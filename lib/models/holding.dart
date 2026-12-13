/// Saham yang sedang dimiliki pengguna.
class Holding {
  final int stockId;
  final int lots;
  final double averagePrice;

  const Holding({
    required this.stockId,
    required this.lots,
    required this.averagePrice,
  });

  factory Holding.fromMap(Map<String, Object?> map) {
    return Holding(
      stockId: map['stock_id'] as int,
      lots: map['lots'] as int,
      averagePrice: (map['average_price'] as num).toDouble(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'stock_id': stockId,
      'lots': lots,
      'average_price': averagePrice,
    };
  }
}
