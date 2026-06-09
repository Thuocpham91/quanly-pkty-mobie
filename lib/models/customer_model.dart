class CustomerModel {
  final String id;
  final String fullName;
  final String phone;
  final String? email;
  final String? address;
  final String? notes;
  final String? customerType;
  final double walletBalance;
  final String? createdAt;

  CustomerModel({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email,
    this.address,
    this.notes,
    this.customerType,
    this.walletBalance = 0.0,
    this.createdAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      address: json['address'],
      notes: json['notes'],
      customerType: json['customerType'],
      walletBalance: double.tryParse(json['walletBalance']?.toString() ?? '0') ?? 0.0,
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'address': address,
      'notes': notes,
      'customerType': customerType,
      'walletBalance': walletBalance,
      'createdAt': createdAt,
    };
  }
}
