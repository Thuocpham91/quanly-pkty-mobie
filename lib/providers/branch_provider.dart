import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../models/branch_model.dart';
import '../models/user_model.dart';

class BranchProvider extends ChangeNotifier {
  final ApiClient apiClient;

  List<BranchModel> _availableBranches = [];
  String? _selectedBranchId;
  bool _isLoading = false;

  List<BranchModel> get availableBranches => _availableBranches;
  String? get selectedBranchId => _selectedBranchId;
  bool get isLoading => _isLoading;

  BranchProvider(this.apiClient);

  BranchModel? get selectedBranch {
    if (_selectedBranchId == null || _availableBranches.isEmpty) return null;
    try {
      return _availableBranches.firstWhere((element) => element.id == _selectedBranchId);
    } catch (_) {
      return null;
    }
  }

  // Set available branches and auto select active branch
  Future<void> loadBranchContext(UserModel user) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Map userBranchRoles list into Branch models
      _availableBranches = user.userBranchRoles
          .where((role) => role.branch != null)
          .map((role) => role.branch!)
          .toList();

      // Ensure branch uniqueness (deduplication)
      final seenIds = <String>{};
      _availableBranches.retainWhere((branch) => seenIds.add(branch.id));

      final prefs = await SharedPreferences.getInstance();
      final savedBranchId = prefs.getString(AppConstants.keySelectedBranchId);

      if (_availableBranches.isEmpty) {
        _selectedBranchId = null;
      } else if (_availableBranches.length == 1) {
        _selectedBranchId = _availableBranches.first.id;
        await prefs.setString(AppConstants.keySelectedBranchId, _selectedBranchId!);
      } else {
        if (savedBranchId != null && _availableBranches.any((b) => b.id == savedBranchId)) {
          _selectedBranchId = savedBranchId;
        } else {
          // If no matching previously selected branch, select none (will force selector popup)
          _selectedBranchId = null;
        }
      }
    } catch (e) {
      _selectedBranchId = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Switch branch
  Future<void> selectBranch(String branchId) async {
    _selectedBranchId = branchId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keySelectedBranchId, branchId);
    notifyListeners();
  }

  // Clear branch selection
  Future<void> clearBranch() async {
    _selectedBranchId = null;
    _availableBranches = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keySelectedBranchId);
    notifyListeners();
  }
}
