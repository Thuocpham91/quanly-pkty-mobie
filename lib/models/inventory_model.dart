import 'product_model.dart';

class InventorySummaryModel {
  final ProductModel product;
  final int totalImported;
  final int totalStock;
  final double averageCost;

  InventorySummaryModel({
    required this.product,
    required this.totalImported,
    required this.totalStock,
    required this.averageCost,
  });

  factory InventorySummaryModel.fromJson(Map<String, dynamic> json) {
    return InventorySummaryModel(
      product: ProductModel.fromJson(json['product'] ?? {}),
      totalImported: int.tryParse(json['totalImported']?.toString() ?? '0') ?? 0,
      totalStock: int.tryParse(json['totalStock']?.toString() ?? '0') ?? 0,
      averageCost: double.tryParse(json['averageCost']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'totalImported': totalImported,
      'totalStock': totalStock,
      'averageCost': averageCost,
    };
  }
}

class StocktakeItemModel {
  final String id;
  final String stocktakeId;
  final String productId;
  final ProductModel? product;
  final int systemQuantity;
  final int actualQuantity;
  final int difference;
  final String? reason;

  StocktakeItemModel({
    required this.id,
    required this.stocktakeId,
    required this.productId,
    this.product,
    required this.systemQuantity,
    required this.actualQuantity,
    required this.difference,
    this.reason,
  });

  factory StocktakeItemModel.fromJson(Map<String, dynamic> json) {
    return StocktakeItemModel(
      id: json['id'] ?? '',
      stocktakeId: json['stocktakeId'] ?? '',
      productId: json['productId'] ?? '',
      product: json['product'] != null ? ProductModel.fromJson(json['product']) : null,
      systemQuantity: int.tryParse(json['systemQuantity']?.toString() ?? '0') ?? 0,
      actualQuantity: int.tryParse(json['actualQuantity']?.toString() ?? '0') ?? 0,
      difference: int.tryParse(json['difference']?.toString() ?? '0') ?? 0,
      reason: json['reason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stocktakeId': stocktakeId,
      'productId': productId,
      'product': product?.toJson(),
      'systemQuantity': systemQuantity,
      'actualQuantity': actualQuantity,
      'difference': difference,
      'reason': reason,
    };
  }
}

class StocktakeModel {
  final String id;
  final String code;
  final String branchId;
  final String status; // 'PENDING' | 'COMPLETED' | 'CANCELLED'
  final String? note;
  final List<StocktakeItemModel> items;
  final String createdAt;

  StocktakeModel({
    required this.id,
    required this.code,
    required this.branchId,
    required this.status,
    this.note,
    required this.items,
    required this.createdAt,
  });

  factory StocktakeModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List? ?? [];
    return StocktakeModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      branchId: json['branchId'] ?? '',
      status: json['status'] ?? 'PENDING',
      note: json['note'],
      items: itemsList.map((e) => StocktakeItemModel.fromJson(e)).toList(),
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'branchId': branchId,
      'status': status,
      'note': note,
      'items': items.map((e) => e.toJson()).toList(),
      'createdAt': createdAt,
    };
  }
}
