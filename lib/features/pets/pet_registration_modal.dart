import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../models/pet_model.dart';
import '../../providers/pet_provider.dart';

class PetRegistrationModal extends StatefulWidget {
  final PetModel? pet;
  final VoidCallback onSaved;

  const PetRegistrationModal({
    Key? key,
    this.pet,
    required this.onSaved,
  }) : super(key: key);

  @override
  State<PetRegistrationModal> createState() => _PetRegistrationModalState();
}

class _PetRegistrationModalState extends State<PetRegistrationModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;
  late final TextEditingController _dobController;
  
  // Owner details (simple direct creation)
  late final TextEditingController _ownerNameController;
  late final TextEditingController _ownerPhoneController;

  String _species = 'Dog'; // Dog | Cat | Other
  String _gender = 'unknown'; // male | female | unknown

  @override
  void initState() {
    super.initState();
    final p = widget.pet;
    _nameController = TextEditingController(text: p?.name ?? '');
    _breedController = TextEditingController(text: p?.breed ?? '');
    _weightController = TextEditingController(text: p?.weight?.toString() ?? '');
    _notesController = TextEditingController(text: p?.notes ?? '');
    _dobController = TextEditingController(
      text: p?.dateOfBirth != null ? p!.dateOfBirth!.split('T')[0] : '',
    );
    _ownerNameController = TextEditingController(text: p?.owner?.fullName ?? '');
    _ownerPhoneController = TextEditingController(text: p?.owner?.phone ?? '');
    
    if (p != null) {
      _species = p.species;
      _gender = p.gender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _dobController.dispose();
    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    super.dispose();
  }

  Future<void> _savePet() async {
    if (!_formKey.currentState!.validate()) return;

    final petProvider = Provider.of<PetProvider>(context, listen: false);

    final payload = {
      'name': _nameController.text.trim(),
      'species': _species,
      'breed': _breedController.text.trim(),
      'gender': _gender,
      'dateOfBirth': _dobController.text.isNotEmpty ? '${_dobController.text}T00:00:00.000Z' : null,
      'weight': _weightController.text.isNotEmpty ? double.tryParse(_weightController.text) : null,
      'notes': _notesController.text.trim(),
    };

    // Include owner configuration payload
    if (widget.pet == null) {
      // For registration, we can register owner
      payload['owner'] = {
        'fullName': _ownerNameController.text.trim(),
        'phone': _ownerPhoneController.text.trim(),
      };
    }

    bool success;
    if (widget.pet != null) {
      success = await petProvider.updatePet(widget.pet!.id, payload);
    } else {
      // In the api, ownerId is required if owner is not new
      // We send it as a new owner details payload
      success = await petProvider.registerPet(payload);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.pet != null ? 'Cập nhật thành công' : 'Đăng ký thú cưng thành công')),
      );
      widget.onSaved();
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(petProvider.errorMessage ?? 'Có lỗi xảy ra')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final isEdit = widget.pet != null;

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isEdit ? 'Chỉnh sửa thông tin thú cưng' : 'Đăng ký thú cưng mới',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Name
                  CustomTextField(
                    controller: _nameController,
                    label: 'Tên thú cưng *',
                    hint: 'Nhập tên bé',
                    validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập tên' : null,
                  ),
                  const SizedBox(height: 16),

                  // Species Dropdown
                  const Text('Loài *', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _species,
                    items: const [
                      DropdownMenuItem(value: 'Dog', child: Text('Chó')),
                      DropdownMenuItem(value: 'Cat', child: Text('Mèo')),
                      DropdownMenuItem(value: 'Other', child: Text('Khác')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _species = val;
                        });
                      }
                    },
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
                  ),
                  const SizedBox(height: 16),

                  // Breed
                  CustomTextField(
                    controller: _breedController,
                    label: 'Giống',
                    hint: 'Poodle, Corgi, Mèo Ta...',
                  ),
                  const SizedBox(height: 16),

                  // Gender
                  const Text('Giới tính', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'male',
                        groupValue: _gender,
                        onChanged: (val) => setState(() => _gender = val!),
                      ),
                      const Text('Đực'),
                      const SizedBox(width: 20),
                      Radio<String>(
                        value: 'female',
                        groupValue: _gender,
                        onChanged: (val) => setState(() => _gender = val!),
                      ),
                      const Text('Cái'),
                      const SizedBox(width: 20),
                      Radio<String>(
                        value: 'unknown',
                        groupValue: _gender,
                        onChanged: (val) => setState(() => _gender = val!),
                      ),
                      const Text('Khác'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Date of Birth
                  CustomTextField(
                    controller: _dobController,
                    label: 'Ngày sinh (YYYY-MM-DD)',
                    hint: '2023-05-15',
                    keyboardType: TextInputType.datetime,
                  ),
                  const SizedBox(height: 16),

                  // Weight
                  CustomTextField(
                    controller: _weightController,
                    label: 'Cân nặng (kg)',
                    hint: '4.5',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),

                  // Owner Details (only for creation)
                  if (!isEdit) ...[
                    const Divider(height: 32, thickness: 1),
                    const Text('Thông tin chủ nuôi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
                    const SizedBox(height: 12),
                    CustomTextField(
                      controller: _ownerNameController,
                      label: 'Họ và tên chủ nuôi *',
                      hint: 'Nguyễn Văn A',
                      validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập tên chủ nuôi' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _ownerPhoneController,
                      label: 'Số điện thoại *',
                      hint: '0987654321',
                      keyboardType: TextInputType.phone,
                      validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập SĐT' : null,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Notes
                  CustomTextField(
                    controller: _notesController,
                    label: 'Ghi chú thêm',
                    hint: 'Bé bị dị ứng hải sản...',
                  ),
                  const SizedBox(height: 24),

                  PrimaryButton(
                    text: isEdit ? 'Cập nhật' : 'Đăng ký',
                    isLoading: petProvider.isLoading,
                    onPressed: _savePet,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
