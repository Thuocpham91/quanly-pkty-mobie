import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/pos_provider.dart';
import '../../providers/branch_provider.dart';
import '../../models/product_model.dart';
import '../../models/customer_model.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({Key? key}) : super(key: key);

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');
  final _searchProductController = TextEditingController();
  final _searchClientController = TextEditingController();
  final _discountController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isCartMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<POSProvider>(context, listen: false).searchProducts('');
    });
  }

  @override
  void dispose() {
    _searchProductController.dispose();
    _searchClientController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onProductSearchChanged(String query) {
    Provider.of<POSProvider>(context, listen: false).searchProducts(query);
  }

  void _onClientSearchChanged(String query) {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    Provider.of<POSProvider>(context, listen: false).searchCustomers(query, branchProvider.selectedBranchId);
  }

  Future<void> _handleCheckout(POSProvider pos) async {
    final success = await pos.checkout();
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tạo đơn hàng và thanh toán thành công')),
      );
      _discountController.clear();
      _notesController.clear();
      _searchClientController.clear();
      setState(() {
        _isCartMode = false;
      });
      pos.searchProducts(''); // Refresh products
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pos.errorMessage ?? 'Có lỗi xảy ra')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final posProvider = Provider.of<POSProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bán hàng nhanh (POS)'),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(_isCartMode ? Icons.grid_view : Icons.shopping_cart, color: AppTheme.primary),
                onPressed: () {
                  setState(() {
                    _isCartMode = !_isCartMode;
                  });
                },
              ),
              if (posProvider.cart.isNotEmpty && !_isCartMode)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${posProvider.cart.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
            ],
          )
        ],
      ),
      body: LoadingOverlay(
        isLoading: posProvider.isLoading,
        child: _isCartMode ? _buildCartView(posProvider, branchProvider) : _buildCatalogView(posProvider),
      ),
    );
  }

  // POS Catalog Selector View
  Widget _buildCatalogView(POSProvider pos) {
    return Column(
      children: [
        // Product Search Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchProductController,
            onChanged: _onProductSearchChanged,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sản phẩm, dịch vụ...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchProductController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchProductController.clear();
                        _onProductSearchChanged('');
                      },
                    )
                  : null,
            ),
          ),
        ),

        // Product Catalog Grid
        Expanded(
          child: pos.products.isEmpty
              ? const Center(child: Text('Không tìm thấy sản phẩm nào.', style: TextStyle(color: AppTheme.textSecondary)))
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: pos.products.length,
                  itemBuilder: (context, idx) {
                    final prod = pos.products[idx];
                    final hasStock = prod.remaining > 0;

                    return Card(
                      child: InkWell(
                        onTap: () {
                          pos.addToCart(prod);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã thêm ${prod.name} vào giỏ'),
                              duration: const Duration(milliseconds: 600),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Paw avatar or badge
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.local_pharmacy, color: AppTheme.primary, size: 20),
                              ),
                              const Spacer(),
                              Text(
                                prod.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormat.format(prod.basePrice),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    hasStock ? Icons.check_circle : Icons.warning,
                                    size: 12,
                                    color: hasStock ? Colors.green : Colors.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    hasStock ? 'Còn ${prod.remaining} ${prod.unit?.name ?? "đv"}' : 'Hết hàng',
                                    style: TextStyle(fontSize: 11, color: hasStock ? Colors.green : Colors.amber, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Go to cart button if cart is not empty
        if (pos.cart.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PrimaryButton(
              text: 'Xem giỏ hàng (${pos.cart.length} món) - ${currencyFormat.format(pos.subtotal)}',
              onPressed: () {
                setState(() {
                  _isCartMode = true;
                });
              },
            ),
          )
      ],
    );
  }

  // Cart View & Checkout Summary
  Widget _buildCartView(POSProvider pos, BranchProvider branch) {
    if (pos.cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Giỏ hàng trống', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _isCartMode = false),
              child: const Text('Tiếp tục mua sắm'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Cart Items list
        const Text('Chi tiết giỏ hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...pos.cart.map((item) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(currencyFormat.format(item.product.basePrice)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                      onPressed: () => pos.updateQuantity(item.product, item.quantity - 1),
                    ),
                    Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Colors.grey),
                      onPressed: () => pos.updateQuantity(item.product, item.quantity + 1),
                    ),
                  ],
                ),
              ),
            )),

        const Divider(height: 32),

        // Select Customer
        const Text('Khách hàng sở hữu đơn hàng', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        const SizedBox(height: 6),
        TextField(
          controller: _searchClientController,
          onChanged: _onClientSearchChanged,
          decoration: const InputDecoration(hintText: 'Nhập SĐT / tên khách hàng...', prefixIcon: Icon(Icons.person_outline)),
        ),
        const SizedBox(height: 8),

        // Client search results
          if (pos.customers.isNotEmpty && pos.selectedCustomer == null)
          Container(
            constraints: const BoxConstraints(maxHeight: 120),
            decoration: BoxDecoration(border: Border.all(color: AppTheme.border), borderRadius: BorderRadius.circular(8)),
            child: ListView.builder(
              itemCount: pos.customers.length,
              itemBuilder: (context, idx) {
                final c = pos.customers[idx];
                return ListTile(
                  dense: true,
                  title: Text(c.fullName),
                  subtitle: Text('SĐT: ${c.phone}'),
                  onTap: () {
                    setState(() {
                      pos.selectCustomer(c);
                      _searchClientController.text = c.fullName;
                      pos.searchCustomers('', null); // Clear search list
                    });
                  },
                );
              },
            ),
          ),

        if (pos.selectedCustomer != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Chip(
              label: Text('Khách hàng: ${pos.selectedCustomer!.fullName}'),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() {
                  pos.selectCustomer(null);
                  _searchClientController.clear();
                });
              },
            ),
          ),

        const SizedBox(height: 16),

        // Discount
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _discountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Giảm giá (VND)', hintText: '0'),
                onChanged: (val) {
                  final discountVal = double.tryParse(val) ?? 0.0;
                  pos.setDiscount(discountVal);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Payment Method Selector
        const Text('Phương thức thanh toán', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('Tiền mặt'),
                selected: pos.paymentMethod == 'CASH',
                onSelected: (val) => pos.setPaymentMethod('CASH'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Text('Chuyển khoản'),
                selected: pos.paymentMethod == 'TRANSFER',
                onSelected: (val) => pos.setPaymentMethod('TRANSFER'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Text('Quẹt thẻ'),
                selected: pos.paymentMethod == 'CARD',
                onSelected: (val) => pos.setPaymentMethod('CARD'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Notes
        CustomTextField(
          controller: _notesController,
          label: 'Ghi chú đơn hàng',
          hint: 'Giao hàng sau 5h chiều...',
          validator: (_) => null,
        ),

        const SizedBox(height: 24),
        // Totals Card
        Card(
          color: AppTheme.primary.withOpacity(0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppTheme.primary, width: 0.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng tiền hàng:', style: TextStyle(color: AppTheme.textSecondary)),
                    Text(currencyFormat.format(pos.subtotal), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Giảm giá:', style: TextStyle(color: AppTheme.textSecondary)),
                    Text('-${currencyFormat.format(pos.discount)}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.danger)),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng thanh toán:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
                    Text(
                      currencyFormat.format(pos.total),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        PrimaryButton(
          text: 'Thanh toán & Đóng đơn',
          onPressed: () => _handleCheckout(pos),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
