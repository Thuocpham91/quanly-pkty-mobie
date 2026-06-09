import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/inventory_provider.dart';
import '../../models/inventory_model.dart';

class StocktakeModal extends StatefulWidget {
  final List<InventorySummaryModel> inventoryItems;
  final String branchId;
  final VoidCallback onSubmitted;

  const StocktakeModal({
    Key? key,
    required this.inventoryItems,
    required this.branchId,
    required this.onSubmitted,
  }) : super(key: key);

  @override
  State<StocktakeModal> createState() => _StocktakeModalState();
}

class _StocktakeModalState extends State<StocktakeModal> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  
  // Track counts: maps productId -> actual count
  final Map<String, int> _actualQuantities = {};
  // Track reason: maps productId -> reason string
  final Map<String, String> _reasons = {};

  @override
  void initState() {
    super.initState();
    // Initialize actual counts to match system counts as default
    for (var item in widget.inventoryItems) {
      _actualQuantities[item.product.id] = item.totalStock;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitStocktake() async {
    if (widget.branchId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không tìm thấy chi nhánh hợp lệ')));
      return;
    }

    final inventoryProvider = Provider.of<InventoryProvider>(context, listen: false);

    // Form items payload list
    final List<Map<String, dynamic>> itemsPayload = [];
    for (var item in widget.inventoryItems) {
      final actual = _actualQuantities[item.product.id] ?? item.totalStock;
      final diff = actual - item.totalStock;
      final reason = _reasons[item.product.id] ?? '';

      // Only include if count differs (or include everything; usually stocktake submits count of items checked)
      itemsPayload.add({
        'productId': item.product.id,
        'systemQuantity': item.totalStock,
        'actualQuantity': actual,
        'difference': diff,
        'reason': reason.isNotEmpty ? reason : null,
      });
    }

    final success = await inventoryProvider.submitStocktake(
      branchId: widget.branchId,
      note: _noteController.text.trim(),
      items: itemsPayload,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gửi phiếu kiểm kho thành công')));
      widget.onSubmitted();
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(inventoryProvider.errorMessage ?? 'Có lỗi xảy ra')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventoryProvider = Provider.of<InventoryProvider>(context);

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 16),
          const Text(
            'Phiếu kiểm kho nhanh',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  CustomTextField(
                    controller: _noteController,
                    label: 'Ghi chú đợt kiểm kho',
                    hint: 'Kiểm kho định kỳ tuần đầu tháng...',
                  ),
                  const SizedBox(height: 20),
                  
                  const Text(
                    'Số lượng hàng thực tế kiểm đếm',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 8),

                  ...widget.inventoryItems.map((item) {
                    final prod = item.product;
                    final systemStock = item.totalStock;
                    final actualStock = _actualQuantities[prod.id] ?? systemStock;
                    final diff = actualStock - systemStock;

                    return Card(
                      color: Colors.grey[50],
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text('Hệ thống: $systemStock'),
                                const Spacer(),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outlined, size: 20, color: Colors.grey),
                                      onPressed: () {
                                        setState(() {
                                          _actualQuantities[prod.id] = (actualStock - 1) >= 0 ? actualStock - 1 : 0;
                                        });
                                      },
                                    ),
                                    SizedBox(
                                      width: 48,
                                      child: Text(
                                        '$actualStock',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.grey),
                                      onPressed: () {
                                        setState(() {
                                          _actualQuantities[prod.id] = actualStock + 1;
                                        });
                                      },
                                    ),
                                  ],
                                )
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Text('Chênh lệch: ', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                Text(
                                  diff == 0
                                      ? 'Không khớp chênh lệch'
                                      : diff > 0
                                          ? '+$diff (Dư)'
                                          : '$diff (Thiếu)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: diff == 0
                                        ? Colors.green
                                        : diff > 0
                                            ? Colors.blue
                                            : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            if (diff != 0) ...[
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: _reasons[prod.id] ?? '',
                                decoration: const InputDecoration(
                                  labelText: 'Lý do chênh lệch',
                                  hintText: 'Hết hạn, mất mát...',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                ),
                                onChanged: (val) {
                                  _reasons[prod.id] = val;
                                },
                              ),
                            ]
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 24),

                  PrimaryButton(
                    text: 'Gửi kết quả kiểm kho',
                    isLoading: inventoryProvider.isLoading,
                    onPressed: _submitStocktake,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
