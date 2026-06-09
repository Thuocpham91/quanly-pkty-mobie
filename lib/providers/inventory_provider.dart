import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/inventory_model.dart';

class InventoryProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<InventorySummaryModel> _inventoryItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<InventorySummaryModel> get inventoryItems => _inventoryItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  InventoryProvider(this.apiClient);

  // Fetch current inventory summary
  Future<void> fetchInventorySummary(String? branchId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = branchId != null && branchId.isNotEmpty && branchId != 'undefined'
          ? '/inventory/summary?branchId=$branchId'
          : '/inventory/summary';

      final response = await apiClient.get(url);
      final responseData = response.data;

      List<dynamic> rawList = [];
      if (responseData is Map && responseData['data'] is List) {
        rawList = responseData['data'];
      } else if (responseData is List) {
        rawList = responseData;
      }

      _inventoryItems = rawList.map((e) => InventorySummaryModel.fromJson(e)).toList();
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải thông tin kho hàng';
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Submit a stocktake count report
  Future<bool> submitStocktake({
    required String branchId,
    required String note,
    required List<Map<String, dynamic>> items,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = {
        'branchId': branchId,
        'note': note,
        'items': items, // contains { productId, systemQuantity, actualQuantity, difference, reason }
      };

      final response = await apiClient.post('/inventory/stocktakes', data: payload);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi gửi yêu cầu kiểm kho';
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
