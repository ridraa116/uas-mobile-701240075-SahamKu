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

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: json['id'] as int?,
      code: json['code'] as String,
      name: json['name'] as String,
      price: json['price'] as int,
      previousPrice: json['previous_price'] as int,
      isActive: json['is_active'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'price': price,
      'previous_price': previousPrice,
      'is_active': isActive,
    };
  }
}
