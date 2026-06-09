import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/pet_model.dart';
import '../models/medical_record_model.dart';

class PetProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<PetModel> _pets = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Pagination state
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  final int _limit = 10;
  String _searchTerm = '';

  List<PetModel> get pets => _pets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;
  String get searchTerm => _searchTerm;

  PetProvider(this.apiClient);

  void setSearchTerm(String term) {
    _searchTerm = term;
    _currentPage = 1; // Reset to page 1 on new search
    notifyListeners();
  }

  // Load pets
  Future<void> fetchPets(String? branchId, {bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    if (refresh) {
      _pets = [];
    }
    notifyListeners();

    try {
      String url = '/pets?page=$_currentPage&limit=$_limit';
      if (branchId != null && branchId.isNotEmpty) {
        url += '&branchId=$branchId';
      }

      final response = await apiClient.get(url);
      final responseData = response.data;

      if (responseData != null) {
        final List<dynamic> dataList = responseData['data'] ?? [];
        final parsedPets = dataList.map((e) => PetModel.fromJson(e)).toList();

        // Local search filtering similar to frontend locally if search text is active
        List<PetModel> filtered = parsedPets;
        if (_searchTerm.isNotEmpty) {
          filtered = parsedPets.where((pet) {
            final nameMatch = pet.name.toLowerCase().contains(_searchTerm.toLowerCase());
            final ownerMatch = pet.owner?.fullName.toLowerCase().contains(_searchTerm.toLowerCase()) ?? false;
            return nameMatch || ownerMatch;
          }).toList();
        }

        if (refresh || _currentPage == 1) {
          _pets = filtered;
        } else {
          _pets.addAll(filtered);
        }

        final meta = responseData['meta'];
        if (meta != null) {
          _currentPage = int.tryParse(meta['page']?.toString() ?? '1') ?? 1;
          _totalPages = int.tryParse(meta['totalPages']?.toString() ?? '1') ?? 1;
          _totalItems = int.tryParse(meta['total']?.toString() ?? '0') ?? 0;
        }
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải danh sách thú cưng';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Next page for pagination
  Future<void> nextPage(String? branchId) async {
    if (_currentPage < _totalPages && !_isLoading) {
      _currentPage++;
      await fetchPets(branchId);
    }
  }

  // Register a pet
  Future<bool> registerPet(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post('/pets', data: data);
      if (response.statusCode == 201 || response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi đăng ký thú cưng';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Update a pet
  Future<bool> updatePet(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.patch('/pets/$id', data: data);
      if (response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi cập nhật thú cưng';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Delete a pet
  Future<bool> deletePet(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.delete('/pets/$id');
      if (response.statusCode == 200 || response.statusCode == 204) {
        _pets.removeWhere((pet) => pet.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi xóa thú cưng';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Save medical records (Append or Edit) inside the notes column
  Future<bool> saveMedicalRecord(PetModel pet, MedicalExamRecord record) async {
    // Parse current records
    final currentRecords = MedicalExamRecord.parseFromNotes(
      pet.notes,
      fallbackDate: pet.dateOfBirth ?? '',
      fallbackWeight: pet.weight?.toString() ?? '',
    );

    final exists = currentRecords.any((r) => r.id == record.id);
    List<MedicalExamRecord> updatedRecords;
    if (exists) {
      updatedRecords = currentRecords.map((r) => r.id == record.id ? record : r).toList();
    } else {
      updatedRecords = [record, ...currentRecords];
    }

    final String serializedNotes = MedicalExamRecord.serializeToNotes(updatedRecords);

    final Map<String, dynamic> updatePayload = {
      'notes': serializedNotes,
    };

    // If clinical weight was updated, update core pet weight as well
    if (record.clinicalSigns.weight.isNotEmpty) {
      final newWeight = double.tryParse(record.clinicalSigns.weight);
      if (newWeight != null) {
        updatePayload['weight'] = newWeight;
      }
    }

    return await updatePet(pet.id, updatePayload);
  }

  // Delete medical record from notes column
  Future<bool> deleteMedicalRecord(PetModel pet, String recordId) async {
    final currentRecords = MedicalExamRecord.parseFromNotes(
      pet.notes,
      fallbackDate: pet.dateOfBirth ?? '',
      fallbackWeight: pet.weight?.toString() ?? '',
    );

    final updatedRecords = currentRecords.where((r) => r.id != recordId).toList();
    final String serializedNotes = MedicalExamRecord.serializeToNotes(updatedRecords);

    return await updatePet(pet.id, {
      'notes': serializedNotes,
    });
  }
}
