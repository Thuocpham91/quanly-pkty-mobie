class BranchModel {
  final String id;
  final String name;
  final String? address;
  final String? phone;
  final String? email;
  final bool isActive;

  BranchModel({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.email,
    this.isActive = true,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'],
      phone: json['phone'],
      email: json['email'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'isActive': isActive,
    };
  }
}
