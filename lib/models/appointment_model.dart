import 'pet_model.dart';
import 'customer_model.dart';

class AppointmentModel {
  final String id;
  final String? petId;
  final PetModel? pet;
  final String? customerId;
  final CustomerModel? customer;
  final String? branchId;
  final String? userId;
  final String dateTime;
  final String? endDateTime;
  final String purpose;
  final String status; // 'PENDING' | 'COMPLETED' | 'CANCELLED' | 'NO_SHOW'
  final String? notes;

  AppointmentModel({
    required this.id,
    this.petId,
    this.pet,
    this.customerId,
    this.customer,
    this.branchId,
    this.userId,
    required this.dateTime,
    this.endDateTime,
    required this.purpose,
    required this.status,
    this.notes,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] ?? '',
      petId: json['petId'],
      pet: json['pet'] != null ? PetModel.fromJson(json['pet']) : null,
      customerId: json['customerId'],
      customer: json['customer'] != null ? CustomerModel.fromJson(json['customer']) : null,
      branchId: json['branchId'],
      userId: json['userId'],
      dateTime: json['dateTime'] ?? '',
      endDateTime: json['endDateTime'],
      purpose: json['purpose'] ?? '',
      status: json['status'] ?? 'PENDING',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'petId': petId,
      'pet': pet?.toJson(),
      'customerId': customerId,
      'customer': customer?.toJson(),
      'branchId': branchId,
      'userId': userId,
      'dateTime': dateTime,
      'endDateTime': endDateTime,
      'purpose': purpose,
      'status': status,
      'notes': notes,
    };
  }
}
