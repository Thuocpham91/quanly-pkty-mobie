import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/order_provider.dart';
import '../../providers/branch_provider.dart';
import '../../models/order_model.dart';

class OrdersHistoryScreen extends StatefulWidget {
  const OrdersHistoryScreen({Key? key}) : super(key: key);

  @override
  State<OrdersHistoryScreen> createState() => _OrdersHistoryScreenState();
}

class _OrdersHistoryScreenState extends State<OrdersHistoryScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
  final _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders({bool refresh = false}) async {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.fetchOrders(
      branchProvider.selectedBranchId,
      refresh: refresh,
      search: _searchTerm.isNotEmpty ? _searchTerm : null,
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchTerm = query;
    });
    _loadOrders(refresh: true);
  }

  void _showOrderDetail(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        String payMethod = 'Tiền mặt';
        if (order.paymentMethod == 'TRANSFER') payMethod = 'Chuyển khoản';
        if (order.paymentMethod == 'CARD') payMethod = 'Quẹt thẻ';

        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Text(
                'Chi tiết hóa đơn: ${order.orderCode}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              Expanded(
                child: ListView(
                  children: [
                    // Summary section
                    Text('Ngày tạo: ${order.createdAt.split("T")[0]}', style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                    Text('Khách hàng: ${order.customer?.fullName ?? "Khách vãng lai"}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    if (order.customer?.phone != null)
                      Text('Số điện thoại: ${order.customer!.phone}', style: const TextStyle(fontSize: 13)),
                    const Divider(height: 24),

                    // Items list
                    const Text('Danh sách mặt hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.product?.name ?? "Sản phẩm ẩn"} x${item.quantity}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              Text(currencyFormat.format(item.unitPrice * item.quantity), style: const TextStyle(fontWeight: FontWeight.w500)),
                            ],
                          ),
                        )),
                    const Divider(height: 24),

                    // Totals
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Cộng tiền hàng:', style: TextStyle(color: AppTheme.textSecondary)),
                        Text(currencyFormat.format(order.subTotal)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Giảm giá:', style: TextStyle(color: AppTheme.textSecondary)),
                        Text('-${currencyFormat.format(order.discount)}', style: const TextStyle(color: Colors.red)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng thanh toán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(currencyFormat.format(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 16)),
                      ],
                    ),
                    const Divider(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Hình thức thanh toán:', style: TextStyle(color: AppTheme.textSecondary)),
                        Chip(label: Text(payMethod), backgroundColor: AppTheme.primary.withOpacity(0.1)),
                      ],
                    ),
                    if (order.notes != null && order.notes!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Ghi chú hóa đơn:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(order.notes!, style: const TextStyle(fontStyle: FontStyle.italic)),
                    ]
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử đơn hàng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primary),
            onPressed: () => _loadOrders(refresh: true),
          )
        ],
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo mã đơn hàng...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Orders List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadOrders(refresh: true),
              child: orderProvider.isLoading && orderProvider.orders.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : orderProvider.orders.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(child: Text('Không tìm thấy đơn hàng nào.', style: TextStyle(color: AppTheme.textSecondary))),
                          ],
                        )
                      : ListView.separated(
                          itemCount: orderProvider.orders.length,
                          separatorBuilder: (c, i) => const Divider(height: 1, color: AppTheme.border),
                          itemBuilder: (context, idx) {
                            final order = orderProvider.orders[idx];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              title: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    order.orderCode,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  Text(
                                    currencyFormat.format(order.totalAmount),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Khách: ${order.customer?.fullName ?? "Khách vãng lai"}'),
                                    Text(order.createdAt.split('T')[0], style: const TextStyle(fontSize: 11)),
                                  ],
                                ),
                              ),
                              onTap: () => _showOrderDetail(order),
                            );
                          },
                        ),
            ),
          )
        ],
      ),
    );
  }
}
