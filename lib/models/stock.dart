class Stock {
  final int? id;
  final String code;
  final String name;
  final int price;
  final int previousPrice;

  /// false berarti sudah dihapus admin: tidak bisa dibeli, hanya bisa dijual.
  final bool isActive;

  const Stock({
    this.id,
    required this.code,
    required this.name,
    required this.price,
    required this.previousPrice,
    this.isActive = true,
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
      isActive: map['is_active'] == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'price': price,
      'previous_price': previousPrice,
      'is_active': isActive ? 1 : 0,
    };
  }
}
