import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/boarding_provider.dart';
import '../../providers/branch_provider.dart';
import '../../providers/pos_provider.dart';
import '../../models/customer_model.dart';
import '../../models/pet_model.dart';
import '../../models/boarding_model.dart';
import '../../core/network/api_client.dart';

class AdmitPetModal extends StatefulWidget {
  final CageModel cage;
  final VoidCallback onAdmitted;

  const AdmitPetModal({
    Key? key,
    required this.cage,
    required this.onAdmitted,
  }) : super(key: key);

  @override
  State<AdmitPetModal> createState() => _AdmitPetModalState();
}

class _AdmitPetModalState extends State<AdmitPetModal> {
  final _formKey = GlobalKey<FormState>();
  final _clientSearchController = TextEditingController();
  final _notesController = TextEditingController();

  CustomerModel? _selectedCustomer;
  PetModel? _selectedPet;
  List<PetModel> _availablePets = [];
  bool _isLoadingPets = false;

  @override
  void dispose() {
    _clientSearchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadPets(String ownerId) async {
    setState(() {
      _isLoadingPets = true;
      _availablePets = [];
      _selectedPet = null;
    });

    try {
      final apiClient = Provider.of<ApiClient>(context, listen: false);
      final response = await apiClient.get('/pets/owner/$ownerId');
      final responseData = response.data;
      if (responseData is List) {
        setState(() {
          _availablePets = responseData.map((e) => PetModel.fromJson(e)).toList();
        });
      }
    } catch (_) {
    } finally {
      setState(() {
        _isLoadingPets = false;
      });
    }
  }

  Future<void> _admitPet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null || _selectedPet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn khách hàng và thú cưng')),
      );
      return;
    }

    final boardingProvider = Provider.of<BoardingProvider>(context, listen: false);
    final success = await boardingProvider.updateCageStatus(
      widget.cage.id,
      'OCCUPIED',
      petId: _selectedPet!.id,
      notes: _notesController.text.trim(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập chuồng thành công')),
      );
      widget.onAdmitted();
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(boardingProvider.errorMessage ?? 'Có lỗi xảy ra')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final posProvider = Provider.of<POSProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);
    final boardingProvider = Provider.of<BoardingProvider>(context);

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 16),
          Text(
            'Nhập chuồng lồng: ${widget.cage.name}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  const Text('Chọn khách hàng *', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _clientSearchController,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tên hoặc số điện thoại...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (val) {
                      posProvider.searchCustomers(val, branchProvider.selectedBranchId);
                    },
                  ),
                  const SizedBox(height: 8),

                  if (posProvider.customers.isNotEmpty && _selectedCustomer == null)
                    Container(
                      constraints: const BoxConstraints(maxHeight: 120),
                      decoration: BoxDecoration(border: Border.all(color: AppTheme.border), borderRadius: BorderRadius.circular(8)),
                      child: ListView.builder(
                        itemCount: posProvider.customers.length,
                        itemBuilder: (context, idx) {
                          final c = posProvider.customers[idx];
                          return ListTile(
                            dense: true,
                            title: Text(c.fullName),
                            subtitle: Text('SĐT: ${c.phone}'),
                            onTap: () {
                              setState(() {
                                _selectedCustomer = c;
                                _clientSearchController.text = c.fullName;
                                posProvider.searchCustomers('', null); // Clear search
                              });
                              _loadPets(c.id);
                            },
                          );
                        },
                      ),
                    ),

                  if (_selectedCustomer != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Chip(
                        label: Text('Đang chọn: ${_selectedCustomer!.fullName}'),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () {
                          setState(() {
                            _selectedCustomer = null;
                            _clientSearchController.clear();
                            _availablePets = [];
                            _selectedPet = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text('Chọn thú cưng *', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    const SizedBox(height: 6),
                    _isLoadingPets
                        ? const Center(child: CircularProgressIndicator())
                        : DropdownButtonFormField<PetModel>(
                            value: _selectedPet,
                            items: _availablePets.map((p) {
                              return DropdownMenuItem<PetModel>(
                                value: p,
                                child: Text('${p.name} (${p.species == "Cat" ? "Mèo" : "Chó"})'),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedPet = val;
                              });
                            },
                            decoration: const InputDecoration(hintText: 'Chọn thú cưng cần gửi'),
                            validator: (v) => v == null ? 'Vui lòng chọn thú cưng' : null,
                          ),
                    const SizedBox(height: 16),
                  ],

                  CustomTextField(
                    controller: _notesController,
                    label: 'Ghi chú gửi chuồng',
                    hint: 'Bé ăn hạt 2 lần/ngày, cần dắt đi dạo tối...',
                  ),
                  const SizedBox(height: 24),

                  PrimaryButton(
                    text: 'Xác nhận nhập chuồng',
                    isLoading: boardingProvider.isLoading,
                    onPressed: _admitPet,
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
