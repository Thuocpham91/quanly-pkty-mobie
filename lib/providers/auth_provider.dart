import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient apiClient;

  UserModel? _currentUser;
  String? _token;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider(this.apiClient);

  // Checks stored token at startup
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(AppConstants.keyToken);
      final savedUserData = prefs.getString(AppConstants.keyUser);

      if (savedToken != null && savedToken.isNotEmpty && savedUserData != null) {
        _token = savedToken;
        _currentUser = UserModel.fromJson(jsonDecode(savedUserData));
        _isAuthenticated = true;
      }
    } catch (e) {
      _token = null;
      _currentUser = null;
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login action
  Future<bool> login(String email, String password, bool rememberMe) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      if (data != null && data['access_token'] != null) {
        _token = data['access_token'];
        _currentUser = UserModel.fromJson(data['user'] ?? {});
        _isAuthenticated = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, _token!);
        await prefs.setString(AppConstants.keyUser, jsonEncode(_currentUser!.toJson()));

        if (rememberMe) {
          await prefs.setString(AppConstants.keyRememberedEmail, email);
          await prefs.setString(AppConstants.keyRememberedPassword, password);
        } else {
          await prefs.remove(AppConstants.keyRememberedEmail);
          await prefs.remove(AppConstants.keyRememberedPassword);
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Đăng nhập thất bại. Máy chủ trả về dữ liệu không hợp lệ.';
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Sai tài khoản hoặc mật khẩu';
    } catch (e) {
      _errorMessage = 'Có lỗi xảy ra: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Logout action
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyToken);
      await prefs.remove(AppConstants.keyUser);
      await prefs.remove(AppConstants.keySelectedBranchId);

      _token = null;
      _currentUser = null;
      _isAuthenticated = false;
    } catch (e) {
      // Ignored
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear errors
  void clearErrors() {
    _errorMessage = null;
    notifyListeners();
  }
}
