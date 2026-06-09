class UnitModel {
  final String id;
  final String name;

  UnitModel({
    required this.id,
    required this.name,
  });

  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class ProductModel {
  final String id;
  final String name;
  final String? productCode;
  final double basePrice;
  final UnitModel? unit;
  final int remaining;

  ProductModel({
    required this.id,
    required this.name,
    this.productCode,
    required this.basePrice,
    this.unit,
    this.remaining = 0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      productCode: json['productCode'],
      basePrice: double.tryParse(json['basePrice']?.toString() ?? '0') ?? 0.0,
      unit: json['unit'] != null ? UnitModel.fromJson(json['unit']) : null,
      remaining: int.tryParse(json['remaining']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'productCode': productCode,
      'basePrice': basePrice,
      'unit': unit?.toJson(),
      'remaining': remaining,
    };
  }
}

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.basePrice * quantity;
}
