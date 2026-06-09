class PetOwner {
  final String id;
  final String fullName;
  final String phone;

  PetOwner({
    required this.id,
    required this.fullName,
    required this.phone,
  });

  factory PetOwner.fromJson(Map<String, dynamic> json) {
    return PetOwner(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? 'Chưa rõ',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
    };
  }
}

class PetModel {
  final String id;
  final String name;
  final String species;
  final String? breed;
  final String gender; // 'male' | 'female' | 'unknown'
  final String? dateOfBirth;
  final double? weight;
  final String? notes;
  final String? ownerId;
  final PetOwner? owner;
  final String? branchId;

  PetModel({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    required this.gender,
    this.dateOfBirth,
    this.weight,
    this.notes,
    this.ownerId,
    this.owner,
    this.branchId,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) {
    double? parsedWeight;
    if (json['weight'] != null) {
      parsedWeight = double.tryParse(json['weight'].toString());
    }

    return PetModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      species: json['species'] ?? 'Dog',
      breed: json['breed'],
      gender: json['gender'] ?? 'unknown',
      dateOfBirth: json['dateOfBirth'],
      weight: parsedWeight,
      notes: json['notes'],
      ownerId: json['ownerId'],
      owner: json['owner'] != null ? PetOwner.fromJson(json['owner']) : null,
      branchId: json['branchId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'breed': breed,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
      'weight': weight,
      'notes': notes,
      'ownerId': ownerId,
      'owner': owner?.toJson(),
      'branchId': branchId,
    };
  }
}
