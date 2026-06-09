import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/branch_provider.dart';
import '../../models/inventory_model.dart';
import 'stocktake_modal.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
  final _searchController = TextEditingController();
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInventory();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInventory() async {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
    await inventoryProvider.fetchInventorySummary(branchProvider.selectedBranchId);
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchTerm = query;
    });
  }

  void _openStocktakeModal() {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: StocktakeModal(
            inventoryItems: inventoryProvider.inventoryItems,
            branchId: branchProvider.selectedBranchId ?? '',
            onSubmitted: () {
              _loadInventory();
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventoryProvider = Provider.of<InventoryProvider>(context);
    final items = inventoryProvider.inventoryItems;

    final filteredItems = items.where((item) {
      final p = item.product;
      final nameMatch = p.name.toLowerCase().contains(_searchTerm.toLowerCase());
      final codeMatch = p.productCode?.toLowerCase().contains(_searchTerm.toLowerCase()) ?? false;
      return nameMatch || codeMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý kho & sản phẩm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primary),
            onPressed: _loadInventory,
          )
        ],
      ),
      body: Column(
        children: [
          // Search & Stocktake Actions bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm theo tên / mã vạch...',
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
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _openStocktakeModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.inventory, size: 18, color: Colors.white),
                  label: const Text('Kiểm kho', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ],
            ),
          ),

          // Inventory List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadInventory,
              child: inventoryProvider.isLoading && items.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : filteredItems.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(child: Text('Không tìm thấy sản phẩm nào.', style: TextStyle(color: AppTheme.textSecondary))),
                          ],
                        )
                      : ListView.separated(
                          itemCount: filteredItems.length,
                          separatorBuilder: (c, i) => const Divider(height: 1, color: AppTheme.border),
                          itemBuilder: (context, idx) {
                            final item = filteredItems[idx];
                            final prod = item.product;
                            final isLow = item.totalStock <= 5;

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.medication_liquid, color: AppTheme.primary),
                              ),
                              title: Text(
                                prod.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Row(
                                  children: [
                                    Text('Mã: ${prod.productCode ?? "--"}'),
                                    const SizedBox(width: 12),
                                    Text('Giá: ${currencyFormat.format(prod.basePrice)}', style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isLow ? AppTheme.danger.withOpacity(0.12) : AppTheme.success.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Tồn: ${item.totalStock} ${prod.unit?.name ?? "đv"}',
                                      style: TextStyle(
                                        color: isLow ? AppTheme.danger : AppTheme.success,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  if (isLow)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 2.0),
                                      child: Text('Sắp hết!', style: TextStyle(color: AppTheme.danger, fontSize: 10, fontWeight: FontWeight.bold)),
                                    )
                                ],
                              ),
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
