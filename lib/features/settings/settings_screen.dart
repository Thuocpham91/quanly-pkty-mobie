import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/branch_provider.dart';
import '../inventory/inventory_screen.dart';
import '../orders/orders_history_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);
    final user = authProvider.currentUser;
    final branch = branchProvider.selectedBranch;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt tài khoản'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Profile Details Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primary.withOpacity(0.1),
                    child: Text(
                      user?.fullName.isNotEmpty == true ? user!.fullName.substring(0, 1).toUpperCase() : 'U',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppTheme.primary),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Người dùng',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'Không có email',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Clinic details Section
          const Text('Chi nhánh làm việc', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storefront, color: AppTheme.primary),
              title: Text(branch?.name ?? 'Chưa chọn chi nhánh', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(branch?.address ?? 'Chọn chi nhánh làm việc chính của bạn'),
              trailing: TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.branchSelection);
                },
                child: const Text('Thay đổi'),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // System Management
          const Text('Quản lý hệ thống', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: Colors.teal),
                  title: const Text('Quản lý Kho & Kiểm hàng'),
                  subtitle: const Text('Xem tồn kho, thực hiện đợt kiểm kho'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const InventoryScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined, color: Colors.blueAccent),
                  title: const Text('Lịch sử đơn hàng & Hóa đơn'),
                  subtitle: const Text('Xem danh sách hóa đơn thanh toán'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OrdersHistoryScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Logout actions Section
          const Text('Tùy chọn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.blue),
                  title: const Text('Phiên bản phần mềm'),
                  trailing: const Text('1.0.0 (SIT)', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppTheme.danger),
                  title: const Text('Đăng xuất tài khoản', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.bold)),
                  onTap: () => _confirmLogout(context, authProvider, branchProvider),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth, BranchProvider branch) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng không? Các phiên làm việc sẽ được đóng.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await branch.clearBranch();
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
