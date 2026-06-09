import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/appointment_model.dart';

class AppointmentProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _errorMessage;

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  final int _limit = 15;

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;

  AppointmentProvider(this.apiClient);

  // Load appointments
  Future<void> fetchAppointments(String? branchId, {bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    if (refresh) {
      _appointments = [];
    }
    notifyListeners();

    try {
      String url = '/appointments?page=$_currentPage&limit=$_limit';
      if (branchId != null && branchId.isNotEmpty) {
        url += '&branchId=$branchId';
      }

      final response = await apiClient.get(url);
      final responseData = response.data;

      if (responseData != null) {
        final List<dynamic> dataList = responseData['data'] ?? [];
        final parsedAppointments = dataList.map((e) => AppointmentModel.fromJson(e)).toList();

        if (refresh || _currentPage == 1) {
          _appointments = parsedAppointments;
        } else {
          _appointments.addAll(parsedAppointments);
        }

        final meta = responseData['meta'];
        if (meta != null) {
          _currentPage = int.tryParse(meta['page']?.toString() ?? '1') ?? 1;
          _totalPages = int.tryParse(meta['totalPages']?.toString() ?? '1') ?? 1;
          _totalItems = int.tryParse(meta['total']?.toString() ?? '0') ?? 0;
        }
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải danh sách lịch hẹn';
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
      await fetchAppointments(branchId);
    }
  }

  // Schedule an appointment
  Future<bool> createAppointment(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post('/appointments', data: data);
      if (response.statusCode == 201 || response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi đặt lịch hẹn';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Update appointment details or status
  Future<bool> updateAppointment(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.patch('/appointments/$id', data: data);
      if (response.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi cập nhật lịch hẹn';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Delete/Cancel an appointment
  Future<bool> deleteAppointment(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.delete('/appointments/$id');
      if (response.statusCode == 200 || response.statusCode == 204) {
        _appointments.removeWhere((app) => app.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi xóa lịch hẹn';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
