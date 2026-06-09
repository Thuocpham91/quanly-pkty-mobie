import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../models/pet_model.dart';
import '../../models/medical_record_model.dart';
import '../../providers/pet_provider.dart';

class MedicalRecordsModal extends StatefulWidget {
  final PetModel pet;
  final VoidCallback onUpdate;

  const MedicalRecordsModal({
    Key? key,
    required this.pet,
    required this.onUpdate,
  }) : super(key: key);

  @override
  State<MedicalRecordsModal> createState() => _MedicalRecordsModalState();
}

class _MedicalRecordsModalState extends State<MedicalRecordsModal> {
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

  List<MedicalExamRecord> _records = [];
  MedicalExamRecord? _selectedRecord;
  bool _isCreatingNew = false;

  // Form fields for creating/editing a visit
  final _vetNameController = TextEditingController();
  final _branchController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _tempController = TextEditingController();
  final _weightController = TextEditingController();
  final _bloodPressureController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _clinicalManifestationController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _adviceController = TextEditingController();

  // Prescriptions list
  List<PrescriptionItem> _tempPrescriptions = [];
  // Services list
  List<ServiceItem> _tempServices = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    _records = MedicalExamRecord.parseFromNotes(
      widget.pet.notes,
      fallbackDate: widget.pet.dateOfBirth ?? '',
      fallbackWeight: widget.pet.weight?.toString() ?? '',
    );
    if (_records.isNotEmpty) {
      _selectedRecord = _records.first;
    } else {
      _selectedRecord = null;
    }
  }

  @override
  void dispose() {
    _vetNameController.dispose();
    _branchController.dispose();
    _symptomsController.dispose();
    _tempController.dispose();
    _weightController.dispose();
    _bloodPressureController.dispose();
    _heartRateController.dispose();
    _clinicalManifestationController.dispose();
    _diagnosisController.dispose();
    _adviceController.dispose();
    super.dispose();
  }

  void _initNewRecordForm() {
    _vetNameController.text = 'Bs Nghi';
    _branchController.text = 'Bệnh viện thú y pet 24h- Cầu Giấy';
    _symptomsController.clear();
    _tempController.clear();
    _weightController.text = widget.pet.weight?.toString() ?? '';
    _bloodPressureController.clear();
    _heartRateController.clear();
    _clinicalManifestationController.clear();
    _diagnosisController.clear();
    _adviceController.clear();
    _tempPrescriptions = [];
    _tempServices = [];
    setState(() {
      _isCreatingNew = true;
    });
  }

  Future<void> _handleSave() async {
    final petProvider = Provider.of<PetProvider>(context, listen: false);

    // Form record model
    final record = MedicalExamRecord(
      id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now().toIso8601String().split('T')[0],
      branch: _branchController.text.trim(),
      vetName: _vetNameController.text.trim(),
      customerSymptoms: _symptomsController.text.trim(),
      clinicalSigns: ClinicalSigns(
        temperature: _tempController.text.trim(),
        weight: _weightController.text.trim(),
        bloodPressure: _bloodPressureController.text.trim(),
        heartRate: _heartRateController.text.trim(),
        clinicalManifestation: _clinicalManifestationController.text.trim(),
      ),
      examinationPackage: ExaminationPackage(),
      prescriptions: _tempPrescriptions,
      services: _tempServices,
      summary: RecordSummary(
        diagnosis: _diagnosisController.text.trim(),
        advice: _adviceController.text.trim(),
      ),
    );

    final success = await petProvider.saveMedicalRecord(widget.pet, record);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lưu bệnh án khám bệnh thành công')),
      );
      widget.onUpdate();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Hồ sơ bệnh án: ${widget.pet.name}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          const Divider(),

          Expanded(
            child: _isCreatingNew ? _buildNewRecordForm() : _buildRecordHistory(),
          ),
        ],
      ),
    );
  }

  // Record History Screen
  Widget _buildRecordHistory() {
    if (_records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.description_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Chưa có thông tin bệnh án', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _initNewRecordForm,
              icon: const Icon(Icons.add),
              label: const Text('Thêm khám bệnh mới'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Horizontal list of dates
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _records.length + 1,
            itemBuilder: (context, idx) {
              if (idx == 0) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ActionChip(
                    avatar: const Icon(Icons.add, color: Colors.white, size: 16),
                    backgroundColor: AppTheme.primary,
                    label: const Text('Thêm mới', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: _initNewRecordForm,
                  ),
                );
              }

              final record = _records[idx - 1];
              final isSelected = _selectedRecord?.id == record.id;

              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(record.date),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      _selectedRecord = record;
                    });
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Record Detail Card
        if (_selectedRecord != null)
          Expanded(
            child: ListView(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Khám ngày ${_selectedRecord!.date}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                              onPressed: () => _confirmDeleteRecord(_selectedRecord!.id),
                            )
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Bác sĩ điều trị: ${_selectedRecord!.vetName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Nơi khám: ${_selectedRecord!.branch}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        const Divider(height: 24),

                        // Symptoms
                        const Text('Triệu chứng / Bệnh lý', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text(_selectedRecord!.customerSymptoms.isNotEmpty ? _selectedRecord!.customerSymptoms : 'Không ghi nhận'),
                        const SizedBox(height: 12),

                        // Clinical parameters
                        const Text('Chỉ số lâm sàng', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                        const SizedBox(height: 6),
                        _buildClinicalSignsTable(_selectedRecord!.clinicalSigns),
                        const SizedBox(height: 12),

                        // Prescriptions
                        if (_selectedRecord!.prescriptions.isNotEmpty) ...[
                          const Text('Đơn thuốc kê', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                          const SizedBox(height: 6),
                          ..._selectedRecord!.prescriptions.map((pres) => Card(
                                color: Colors.grey[50],
                                child: ListTile(
                                  dense: true,
                                  title: Text('${pres.name} (SL: ${pres.qty} ${pres.unit})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('Liều: ${pres.dosage} | Dùng: ${pres.usage}'),
                                ),
                              )),
                          const SizedBox(height: 12),
                        ],

                        // Diagnosis
                        if (_selectedRecord!.summary != null) ...[
                          const Text('Chẩn đoán & Dặn dò', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                          const SizedBox(height: 4),
                          Text('Chẩn đoán: ${_selectedRecord!.summary!.diagnosis.isNotEmpty ? _selectedRecord!.summary!.diagnosis : "Không có"}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('Dặn dò: ${_selectedRecord!.summary!.advice.isNotEmpty ? _selectedRecord!.summary!.advice : "Không có"}'),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
      ],
    );
  }

  // Clinical signs table
  Widget _buildClinicalSignsTable(ClinicalSigns signs) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cân nặng: ${signs.weight.isNotEmpty ? "${signs.weight} kg" : "Chưa cân"}'),
              Text('Nhiệt độ: ${signs.temperature.isNotEmpty ? "${signs.temperature} °C" : "Chưa đo"}'),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Huyết áp: ${signs.bloodPressure.isNotEmpty ? signs.bloodPressure : "Chưa đo"}'),
              Text('Nhịp tim: ${signs.heartRate.isNotEmpty ? "${signs.heartRate} bpm" : "Chưa đo"}'),
            ],
          ),
          if (signs.clinicalManifestation.isNotEmpty) ...[
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Manifestation: ${signs.clinicalManifestation}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            )
          ]
        ],
      ),
    );
  }

  // Create New Record Entry Form
  Widget _buildNewRecordForm() {
    return ListView(
      children: [
        const Text(
          'Đăng ký bệnh án khám bệnh mới',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary),
        ),
        const SizedBox(height: 16),

        CustomTextField(controller: _vetNameController, label: 'Tên Bác sĩ điều trị'),
        const SizedBox(height: 12),
        CustomTextField(controller: _branchController, label: 'Chi nhánh khám'),
        const SizedBox(height: 16),

        const Divider(height: 24),
        const Text('Triệu chứng bệnh lý', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),
        CustomTextField(controller: _symptomsController, label: 'Mô tả triệu chứng khách kể', hint: 'Bé mệt mỏi, bỏ ăn 2 ngày...'),
        const SizedBox(height: 12),
        CustomTextField(controller: _clinicalManifestationController, label: 'Biểu hiện lâm sàng khám được'),
        const SizedBox(height: 16),

        // Core Parameters
        Row(
          children: [
            Expanded(child: CustomTextField(controller: _tempController, label: 'Nhiệt độ (°C)', keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: CustomTextField(controller: _weightController, label: 'Cân nặng (kg)', keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: CustomTextField(controller: _bloodPressureController, label: 'Huyết áp')),
            const SizedBox(width: 12),
            Expanded(child: CustomTextField(controller: _heartRateController, label: 'Nhịp tim (bpm)', keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 16),

        // Prescription builder helper
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Đơn thuốc kê thêm', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            TextButton.icon(
              onPressed: _addPrescriptionRow,
              icon: const Icon(Icons.add),
              label: const Text('Thêm thuốc'),
            )
          ],
        ),
        ..._buildPrescriptionEditorRows(),

        const SizedBox(height: 16),
        const Divider(),
        CustomTextField(controller: _diagnosisController, label: 'Chẩn đoán bệnh lý *', hint: 'Viêm ruột cấp...'),
        const SizedBox(height: 12),
        CustomTextField(controller: _adviceController, label: 'Dặn dò của Bác sĩ', hint: 'Cho uống thuốc sau ăn 30p...'),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _isCreatingNew = false),
                child: const Text('Quay lại'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                text: 'Lưu bệnh án',
                onPressed: _handleSave,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  void _addPrescriptionRow() {
    setState(() {
      _tempPrescriptions.add(PrescriptionItem(name: '', qty: 1, unit: 'Viên', dosage: '', usage: ''));
    });
  }

  void _confirmDeleteRecord(String recordId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa bệnh án'),
        content: const Text('Bạn có chắc chắn muốn xóa bệnh án này khỏi lịch sử không? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final petProvider = Provider.of<PetProvider>(context, listen: false);
              final success = await petProvider.deleteMedicalRecord(widget.pet, recordId);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Xóa bệnh án thành công')));
                widget.onUpdate();
                Navigator.pop(context);
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }

  List<Widget> _buildPrescriptionEditorRows() {
    if (_tempPrescriptions.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text('Chưa kê thuốc nào.', style: TextStyle(color: AppTheme.textSecondary, fontStyle: FontStyle.italic)),
        )
      ];
    }

    return List.generate(_tempPrescriptions.length, (idx) {
      final item = _tempPrescriptions[idx];
      return Card(
        color: Colors.grey[50],
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      initialValue: item.name,
                      decoration: const InputDecoration(labelText: 'Tên thuốc *', isDense: true),
                      onChanged: (val) => item.name = val,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: item.qty.toString(),
                      decoration: const InputDecoration(labelText: 'SL', isDense: true),
                      keyboardType: TextInputType.number,
                      onChanged: (val) => item.qty = int.tryParse(val) ?? 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: item.unit,
                      decoration: const InputDecoration(labelText: 'Đơn vị', isDense: true),
                      onChanged: (val) => item.unit = val,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppTheme.danger),
                    onPressed: () {
                      setState(() {
                        _tempPrescriptions.removeAt(idx);
                      });
                    },
                  )
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: item.dosage,
                      decoration: const InputDecoration(labelText: 'Liều dùng', hintText: '1/2 viên', isDense: true),
                      onChanged: (val) => item.dosage = val,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: item.usage,
                      decoration: const InputDecoration(labelText: 'Cách uống', hintText: 'Ngày 2 lần sau ăn', isDense: true),
                      onChanged: (val) => item.usage = val,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      );
    });
  }
}
