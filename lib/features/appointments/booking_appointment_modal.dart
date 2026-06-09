import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/branch_provider.dart';
import '../../providers/pos_provider.dart';
import '../../models/customer_model.dart';
import '../../models/pet_model.dart';
import '../../core/network/api_client.dart';

class BookingAppointmentModal extends StatefulWidget {
  final VoidCallback onSaved;

  const BookingAppointmentModal({
    Key? key,
    required this.onSaved,
  }) : super(key: key);

  @override
  State<BookingAppointmentModal> createState() => _BookingAppointmentModalState();
}

class _BookingAppointmentModalState extends State<BookingAppointmentModal> {
  final _formKey = GlobalKey<FormState>();
  final _clientSearchController = TextEditingController();
  final _purposeController = TextEditingController();
  final _notesController = TextEditingController();

  CustomerModel? _selectedCustomer;
  PetModel? _selectedPet;
  List<PetModel> _availablePets = [];
  bool _isLoadingPets = false;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _clientSearchController.dispose();
    _purposeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Load pets for selected customer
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
      // Silently fail pet load
    } finally {
      setState(() {
        _isLoadingPets = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _bookAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn khách hàng')),
      );
      return;
    }

    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final appProvider = Provider.of<AppointmentProvider>(context, listen: false);

    // Combine date and time
    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final payload = {
      'customerId': _selectedCustomer!.id,
      'petId': _selectedPet?.id,
      'branchId': branchProvider.selectedBranchId,
      'dateTime': scheduledDateTime.toUtc().toIso8601String(),
      'purpose': _purposeController.text.trim(),
      'notes': _notesController.text.trim(),
      'status': 'PENDING',
    };

    final success = await appProvider.createAppointment(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đặt lịch hẹn thành công')),
      );
      widget.onSaved();
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(appProvider.errorMessage ?? 'Có lỗi xảy ra')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final posProvider = Provider.of<POSProvider>(context);
    final appProvider = Provider.of<AppointmentProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[350], borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 16),
          const Text(
            'Đặt lịch hẹn khám bệnh',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Client search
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

                  // Client search results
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
                                posProvider.searchCustomers('', null); // Clear search results list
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
                        label: Text('Đang chọn: ${_selectedCustomer!.fullName} (${_selectedCustomer!.phone})'),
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

                    // Pet select
                    const Text('Chọn thú cưng liên quan', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    const SizedBox(height: 6),
                    _isLoadingPets
                        ? const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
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
                            decoration: const InputDecoration(hintText: 'Chọn bé thú cưng'),
                          ),
                    const SizedBox(height: 16),
                  ],

                  // Date and Time picker
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _selectDate(context),
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _selectTime(context),
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(_selectedTime.format(context)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Purpose
                  CustomTextField(
                    controller: _purposeController,
                    label: 'Lý do khám bệnh *',
                    hint: 'Khám định kỳ, tiêm vắc xin, bé bị nôn mửa...',
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập lý do khám' : null,
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  CustomTextField(
                    controller: _notesController,
                    label: 'Ghi chú nội bộ',
                    hint: 'Lưu ý bé sợ người lạ...',
                  ),
                  const SizedBox(height: 24),

                  PrimaryButton(
                    text: 'Đặt lịch hẹn',
                    isLoading: appProvider.isLoading,
                    onPressed: _bookAppointment,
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
