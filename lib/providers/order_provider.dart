import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;
  final int _limit = 10;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalItems => _totalItems;

  OrderProvider(this.apiClient);

  // Fetch orders list
  Future<void> fetchOrders(
    String? branchId, {
    bool refresh = false,
    String? search,
    String? customerId,
  }) async {
    if (refresh) {
      _currentPage = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    if (refresh) {
      _orders = [];
    }
    notifyListeners();

    try {
      final Map<String, dynamic> params = {
        'page': _currentPage,
        'limit': _limit,
      };
      
      if (branchId != null && branchId.isNotEmpty) {
        params['branchId'] = branchId;
      }
      if (search != null && search.isNotEmpty) {
        params['search'] = search;
      }
      if (customerId != null && customerId.isNotEmpty) {
        params['customerId'] = customerId;
      }

      final response = await apiClient.get('/orders', queryParameters: params);
      final responseData = response.data;

      if (responseData != null) {
        List<dynamic> rawList = [];
        if (responseData['data'] is List) {
          rawList = responseData['data'];
        } else if (responseData is List) {
          rawList = responseData;
        }

        final parsedOrders = rawList.map((e) => OrderModel.fromJson(e)).toList();

        if (refresh || _currentPage == 1) {
          _orders = parsedOrders;
        } else {
          _orders.addAll(parsedOrders);
        }

        final meta = responseData['meta'];
        if (meta != null) {
          _currentPage = int.tryParse(meta['page']?.toString() ?? '1') ?? 1;
          _totalPages = int.tryParse(meta['totalPages']?.toString() ?? '1') ?? 1;
          _totalItems = int.tryParse(meta['total']?.toString() ?? '0') ?? 0;
        }
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải lịch sử đơn hàng';
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Next page for pagination
  Future<void> nextPage(String? branchId, {String? search, String? customerId}) async {
    if (_currentPage < _totalPages && !_isLoading) {
      _currentPage++;
      await fetchOrders(branchId, search: search, customerId: customerId);
    }
  }
}
