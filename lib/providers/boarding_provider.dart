import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/boarding_model.dart';

class BoardingProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<RoomModel> _rooms = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<RoomModel> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  BoardingProvider(this.apiClient);

  // Fetch rooms with cages
  Future<void> fetchRooms(String? branchId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = branchId != null && branchId.isNotEmpty && branchId != 'undefined'
          ? '/rooms?branchId=$branchId'
          : '/rooms';

      final response = await apiClient.get(url);
      final responseData = response.data;

      if (responseData is List) {
        _rooms = responseData.map((e) => RoomModel.fromJson(e)).toList();
      } else {
        _errorMessage = 'Dữ liệu lưu trú trả về không hợp lệ';
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải danh sách nội trú';
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update cage status (admit pet, check out, clean cage, etc.)
  Future<bool> updateCageStatus(
    String cageId,
    String status, {
    String? notes,
    String? petId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> payload = {
        'status': status,
      };
      
      // Send null to clear values if cage becomes available/maintenance
      payload['notes'] = notes;
      payload['petId'] = petId;

      final response = await apiClient.patch('/cages/$cageId', data: payload);
      
      if (response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi cập nhật trạng thái chuồng';
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
