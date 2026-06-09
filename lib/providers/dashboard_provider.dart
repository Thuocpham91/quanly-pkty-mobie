import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/dashboard_model.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiClient apiClient;

  DashboardModel? _dashboardData;
  bool _isLoading = false;
  String? _errorMessage;

  // Selected Date Range
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);

  DashboardModel? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get startDate => _startDate;
  DateTime get endDate => _endDate;

  DashboardProvider(this.apiClient);

  String get startDateString => _startDate.toIso8601String().split('T')[0];
  String get endDateString => _endDate.toIso8601String().split('T')[0];

  // Set new date range
  void setDateRange(DateTime start, DateTime end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  // Fetch data
  Future<void> fetchDashboardStatistics(String? branchId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> params = {
        'startDate': startDateString,
        'endDate': endDateString,
      };
      if (branchId != null && branchId.isNotEmpty) {
        params['branchId'] = branchId;
      }

      final response = await apiClient.get('/dashboard/statistics', queryParameters: params);
      
      if (response.data != null) {
        _dashboardData = DashboardModel.fromJson(response.data);
      } else {
        _errorMessage = 'Không có dữ liệu trả về từ máy chủ';
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải thống kê bảng điều khiển';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
