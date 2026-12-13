class Stock {
  final int? id;
  final String code;
  final String name;
  final int price;
  final int previousPrice;

  const Stock({
    this.id,
    required this.code,
    required this.name,
    required this.price,
    required this.previousPrice,
  });

  /// Perubahan harga dalam persen dibanding harga sebelumnya.
  double get changePercent {
    if (previousPrice == 0) return 0;
    return (price - previousPrice) / previousPrice * 100;
  }

  factory Stock.fromMap(Map<String, Object?> map) {
    return Stock(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      price: map['price'] as int,
      previousPrice: map['previous_price'] as int,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'price': price,
      'previous_price': previousPrice,
    };
  }
}
