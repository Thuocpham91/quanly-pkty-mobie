import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/product_model.dart';
import '../models/customer_model.dart';

class POSProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<ProductModel> _products = [];
  List<CustomerModel> _customers = [];
  List<CartItem> _cart = [];
  bool _isLoading = false;
  String? _errorMessage;

  CustomerModel? _selectedCustomer;
  double _discount = 0.0;
  String _paymentMethod = 'CASH'; // CASH | TRANSFER | CARD
  String _notes = '';

  List<ProductModel> get products => _products;
  List<CustomerModel> get customers => _customers;
  List<CartItem> get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  CustomerModel? get selectedCustomer => _selectedCustomer;
  double get discount => _discount;
  String get paymentMethod => _paymentMethod;
  String get notes => _notes;

  POSProvider(this.apiClient);

  // Totals
  double get subtotal => _cart.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get total => subtotal - _discount > 0 ? subtotal - _discount : 0.0;

  // Search/fetch products for POS picker
  Future<void> searchProducts(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch products
      final response = await apiClient.get('/products');
      final responseData = response.data;
      
      List<dynamic> rawList = [];
      if (responseData is Map && responseData['data'] is List) {
        rawList = responseData['data'];
      } else if (responseData is List) {
        rawList = responseData;
      }

      final allProducts = rawList.map((e) => ProductModel.fromJson(e)).toList();
      
      if (query.isEmpty) {
        _products = allProducts;
      } else {
        _products = allProducts.where((p) {
          final nameMatch = p.name.toLowerCase().contains(query.toLowerCase());
          final codeMatch = p.productCode?.toLowerCase().contains(query.toLowerCase()) ?? false;
          return nameMatch || codeMatch;
        }).toList();
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Lỗi tải danh sách sản phẩm';
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search customers
  Future<void> searchCustomers(String query, String? branchId) async {
    if (query.isEmpty) {
      _customers = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      String url = '/customers/search?q=$query';
      if (branchId != null && branchId.isNotEmpty) {
        url += '&branchId=$branchId';
      }

      final response = await apiClient.get(url);
      final responseData = response.data;
      
      List<dynamic> rawList = [];
      if (responseData is Map && responseData['data'] is List) {
        rawList = responseData['data'];
      } else if (responseData is List) {
        rawList = responseData;
      }

      _customers = rawList.map((e) => CustomerModel.fromJson(e)).toList();
    } catch (_) {
      // Silently fail customer search
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cart operations
  void addToCart(ProductModel product) {
    final idx = _cart.indexWhere((item) => item.product.id == product.id);
    if (idx > -1) {
      _cart[idx].quantity++;
    } else {
      _cart.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void removeFromCart(ProductModel product) {
    _cart.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void updateQuantity(ProductModel product, int quantity) {
    final idx = _cart.indexWhere((item) => item.product.id == product.id);
    if (idx > -1) {
      if (quantity <= 0) {
        _cart.removeAt(idx);
      } else {
        _cart[idx].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void selectCustomer(CustomerModel? customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  void setDiscount(double value) {
    _discount = value;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void setNotes(String value) {
    _notes = value;
    notifyListeners();
  }

  void clearCart() {
    _cart = [];
    _selectedCustomer = null;
    _discount = 0.0;
    _paymentMethod = 'CASH';
    _notes = '';
    notifyListeners();
  }

  // Checkout order
  Future<bool> checkout() async {
    if (_cart.isEmpty) {
      _errorMessage = 'Giỏ hàng đang trống';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final itemsPayload = _cart.map((item) => {
        'productId': item.product.id,
        'quantity': item.quantity,
        'unitPrice': item.product.basePrice,
      }).toList();

      final Map<String, dynamic> payload = {
        'items': itemsPayload,
        'discount': _discount,
        'paymentMethod': _paymentMethod,
        'status': 'COMPLETED',
        'notes': _notes,
      };

      if (_selectedCustomer != null) {
        payload['customerId'] = _selectedCustomer!.id;
      }

      final response = await apiClient.post('/orders', data: payload);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        clearCart();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['message'];
      _errorMessage = msg is List ? msg.join('; ') : (msg ?? 'Lỗi thanh toán đơn hàng');
    } catch (e) {
      _errorMessage = 'Lỗi kết nối: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
