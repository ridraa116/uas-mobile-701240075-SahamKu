enum TradeType { buy, sell }

/// Satu catatan transaksi beli atau jual.
class Trade {
  final int? id;
  final String code;
  final TradeType type;
  final int lots;
  final int price;
  final int total;
  final DateTime createdAt;

  const Trade({
    this.id,
    required this.code,
    required this.type,
    required this.lots,
    required this.price,
    required this.total,
    required this.createdAt,
  });

  factory Trade.fromMap(Map<String, Object?> map) {
    return Trade(
      id: map['id'] as int?,
      code: map['code'] as String,
      type: TradeType.values.byName(map['type'] as String),
      lots: map['lots'] as int,
      price: map['price'] as int,
      total: map['total'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'code': code,
      'type': type.name,
      'lots': lots,
      'price': price,
      'total': total,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
