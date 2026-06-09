import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/branch_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    await dashboardProvider.fetchDashboardStatistics(branchProvider.selectedBranchId);
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);
    final data = dashboardProvider.dashboardData;

    return Scaffold(
      appBar: AppBar(
        title: Text(branchProvider.selectedBranch?.name ?? 'Tổng quan phòng khám'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primary),
            onPressed: _loadData,
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: dashboardProvider.isLoading && data == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Selector Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bảng điều khiển',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kỳ báo cáo: ${dashboardProvider.startDateString} đến ${dashboardProvider.endDateString}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () => _selectDateRange(context, dashboardProvider),
                          icon: const Icon(Icons.date_range, size: 16),
                          label: const Text('Lọc ngày'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Financial Stats Cards
                    if (data != null) ...[
                      _buildStatCard(
                        title: 'Doanh thu',
                        value: currencyFormat.format(data.totals.revenue),
                        colors: [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
                        icon: Icons.trending_up,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMiniStatCard(
                              title: 'Giá vốn',
                              value: currencyFormat.format(data.totals.cost),
                              colors: [const Color(0xFFEF4444), const Color(0xFFF97316)],
                              icon: Icons.shopping_cart,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMiniStatCard(
                              title: 'Lợi nhuận',
                              value: currencyFormat.format(data.totals.profit),
                              colors: [const Color(0xFF10B981), const Color(0xFF34D399)],
                              icon: Icons.attach_money,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailCard(
                              title: 'Tổng đơn hàng',
                              value: '${data.totals.orders} đơn',
                              icon: Icons.receipt_long,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDetailCard(
                              title: 'Tổng khách hàng',
                              value: '${data.totals.customers} người',
                              icon: Icons.people,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Low Stock Alerts Section
                    if (data != null && data.lowStock.isNotEmpty) ...[
                      Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppTheme.danger, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            'Cảnh báo hết hàng (${data.lowStock.length})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Card(
                        color: const Color(0xFFFEF2F2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFFECACA)),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: data.lowStock.length > 5 ? 5 : data.lowStock.length,
                          itemBuilder: (context, idx) {
                            final item = data.lowStock[idx];
                            return ListTile(
                              dense: true,
                              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF991B1B))),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: item.remaining == 0 ? AppTheme.danger : AppTheme.warning,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item.remaining == 0 ? 'Hết hàng' : 'Còn ${item.remaining}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Top Products Section
                    const Text(
                      'Sản phẩm bán chạy',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    if (data == null || data.topProducts.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text('Chưa có thông tin bán hàng trong kỳ', style: TextStyle(color: AppTheme.textSecondary)),
                        ),
                      )
                    else
                      Card(
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: data.topProducts.length,
                          separatorBuilder: (c, i) => const Divider(height: 1, color: AppTheme.border),
                          itemBuilder: (context, idx) {
                            final item = data.topProducts[idx];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primary.withOpacity(0.1),
                                foregroundColor: AppTheme.primary,
                                child: Text('${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              subtitle: Text('Đã bán: ${item.sold} sản phẩm', style: const TextStyle(fontSize: 12)),
                              trailing: Text(
                                currencyFormat.format(item.revenue),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 14),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  // Date Range Picker helper
  Future<void> _selectDateRange(BuildContext context, DashboardProvider provider) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: provider.startDate, end: provider.endDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      provider.setDateRange(picked.start, picked.end);
      final branchProvider = Provider.of<BranchProvider>(context, listen: false);
      provider.fetchDashboardStatistics(branchProvider.selectedBranchId);
    }
  }

  // Large Stat Card Widget
  Widget _buildStatCard({
    required String title,
    required String value,
    required List<Color> colors,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          Icon(icon, color: Colors.white.withOpacity(0.25), size: 48),
        ],
      ),
    );
  }

  // Smaller Mini Stat Card Widget
  Widget _buildMiniStatCard({
    required String title,
    required String value,
    required List<Color> colors,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Icon(icon, color: Colors.white.withOpacity(0.2), size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  // White Details Card Widget
  Widget _buildDetailCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
