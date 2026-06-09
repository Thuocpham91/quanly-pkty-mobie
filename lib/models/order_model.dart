import 'product_model.dart';
import 'customer_model.dart';
import 'pet_model.dart';

class OrderItemModel {
  final String productId;
  final int quantity;
  final double unitPrice;
  final ProductModel? product;

  OrderItemModel({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    this.product,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['productId'] ?? '',
      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
      unitPrice: double.tryParse(json['unitPrice']?.toString() ?? '0') ?? 0.0,
      product: json['product'] != null ? ProductModel.fromJson(json['product']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'product': product?.toJson(),
    };
  }
}

class OrderModel {
  final String id;
  final String orderCode;
  final String? customerId;
  final CustomerModel? customer;
  final String? petId;
  final PetModel? pet;
  final String branchId;
  final double subTotal;
  final double discount;
  final double totalAmount;
  final String status; // 'DRAFT' | 'PENDING' | 'COMPLETED' | 'CANCELLED'
  final String paymentMethod; // 'CASH' | 'TRANSFER' | 'CARD'
  final String? notes;
  final List<OrderItemModel> items;
  final String createdAt;

  OrderModel({
    required this.id,
    required this.orderCode,
    this.customerId,
    this.customer,
    this.petId,
    this.pet,
    required this.branchId,
    required this.subTotal,
    required this.discount,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    this.notes,
    required this.items,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List? ?? [];
    return OrderModel(
      id: json['id'] ?? '',
      orderCode: json['orderCode'] ?? '',
      customerId: json['customerId'],
      customer: json['customer'] != null ? CustomerModel.fromJson(json['customer']) : null,
      petId: json['petId'],
      pet: json['pet'] != null ? PetModel.fromJson(json['pet']) : null,
      branchId: json['branchId'] ?? '',
      subTotal: double.tryParse(json['subTotal']?.toString() ?? '0') ?? 0.0,
      discount: double.tryParse(json['discount']?.toString() ?? '0') ?? 0.0,
      totalAmount: double.tryParse(json['totalAmount']?.toString() ?? '0') ?? 0.0,
      status: json['status'] ?? 'COMPLETED',
      paymentMethod: json['paymentMethod'] ?? 'CASH',
      notes: json['notes'],
      items: itemsList.map((e) => OrderItemModel.fromJson(e)).toList(),
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderCode': orderCode,
      'customerId': customerId,
      'customer': customer?.toJson(),
      'petId': petId,
      'pet': pet?.toJson(),
      'branchId': branchId,
      'subTotal': subTotal,
      'discount': discount,
      'totalAmount': totalAmount,
      'status': status,
      'paymentMethod': paymentMethod,
      'notes': notes,
      'items': items.map((e) => e.toJson()).toList(),
      'createdAt': createdAt,
    };
  }
}
