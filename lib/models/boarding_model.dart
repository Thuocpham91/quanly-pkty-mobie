import 'pet_model.dart';

class CageModel {
  final String id;
  final String name;
  final String status; // 'AVAILABLE' | 'OCCUPIED' | 'MAINTENANCE' | 'CHECKOUT' | 'OVERDUE' | 'DEPOSITED'
  final String? notes;
  final String roomId;
  final String? petId;
  final PetModel? pet;
  final String? updatedAt;

  CageModel({
    required this.id,
    required this.name,
    required this.status,
    this.notes,
    required this.roomId,
    this.petId,
    this.pet,
    this.updatedAt,
  });

  factory CageModel.fromJson(Map<String, dynamic> json) {
    return CageModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      status: json['status'] ?? 'AVAILABLE',
      notes: json['notes'],
      roomId: json['roomId'] ?? '',
      petId: json['petId'],
      pet: json['pet'] != null ? PetModel.fromJson(json['pet']) : null,
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'notes': notes,
      'roomId': roomId,
      'petId': petId,
      'pet': pet?.toJson(),
      'updatedAt': updatedAt,
    };
  }
}

class RoomModel {
  final String id;
  final String name;
  final String? description;
  final String branchId;
  final List<CageModel> cages;

  RoomModel({
    required this.id,
    required this.name,
    this.description,
    required this.branchId,
    required this.cages,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    var cagesList = json['cages'] as List? ?? [];
    return RoomModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      branchId: json['branchId'] ?? '',
      cages: cagesList.map((e) => CageModel.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'branchId': branchId,
      'cages': cages.map((e) => e.toJson()).toList(),
    };
  }
}
