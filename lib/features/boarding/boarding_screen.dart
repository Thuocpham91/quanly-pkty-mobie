import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/boarding_provider.dart';
import '../../providers/branch_provider.dart';
import '../../models/boarding_model.dart';
import 'admit_pet_modal.dart';

class BoardingScreen extends StatefulWidget {
  const BoardingScreen({Key? key}) : super(key: key);

  @override
  State<BoardingScreen> createState() => _BoardingScreenState();
}

class _BoardingScreenState extends State<BoardingScreen> {
  String _filterMode = 'all'; // all | empty | occupied | overdue | dirty | checkout | deposited
  String _selectedRoomId = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBoarding();
    });
  }

  Future<void> _loadBoarding() async {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final boardingProvider = Provider.of<BoardingProvider>(context, listen: false);
    await boardingProvider.fetchRooms(branchProvider.selectedBranchId);
  }

  @override
  Widget build(BuildContext context) {
    final boardingProvider = Provider.of<BoardingProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);
    final rooms = boardingProvider.rooms;

    // Filter cages based on selected room and status chip
    List<CageModel> allCages = [];
    for (var r in rooms) {
      if (_selectedRoomId == 'all' || r.id == _selectedRoomId) {
        allCages.addAll(r.cages);
      }
    }

    List<CageModel> filteredCages = allCages.where((cage) {
      if (_filterMode == 'all') return true;
      if (_filterMode == 'empty') return cage.status == 'AVAILABLE';
      if (_filterMode == 'occupied') return cage.status == 'OCCUPIED';
      if (_filterMode == 'overdue') return cage.status == 'OVERDUE';
      if (_filterMode == 'dirty') return cage.status == 'MAINTENANCE';
      if (_filterMode == 'checkout') return cage.status == 'CHECKOUT';
      if (_filterMode == 'deposited') return cage.status == 'DEPOSITED';
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý lưu trú'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primary),
            onPressed: _loadBoarding,
          )
        ],
      ),
      body: Column(
        children: [
          // Room select dropdown
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Text('Phòng:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedRoomId,
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('Tất cả phòng')),
                      ...rooms.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedRoomId = val;
                        });
                      }
                    },
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
                  ),
                ),
              ],
            ),
          ),

          // Horizontal status chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('Tất cả', 'all', Colors.grey),
                _buildFilterChip('Trống', 'empty', Colors.grey[600]!),
                _buildFilterChip('Đang ở', 'occupied', Colors.green),
                _buildFilterChip('Quá hạn', 'overdue', Colors.red),
                _buildFilterChip('Cần dọn', 'dirty', Colors.grey[600]!),
                _buildFilterChip('Xuất chuồng', 'checkout', Colors.amber),
                _buildFilterChip('Đã cọc', 'deposited', Colors.blue),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Cages Grid
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadBoarding,
              child: boardingProvider.isLoading && rooms.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : filteredCages.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(child: Text('Không tìm thấy chuồng nào khớp', style: TextStyle(color: AppTheme.textSecondary))),
                          ],
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.35,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: filteredCages.length,
                          itemBuilder: (context, idx) {
                            final cage = filteredCages[idx];
                            return _buildCageCard(cage);
                          },
                        ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, Color color) {
    final isSelected = _filterMode == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: color.withOpacity(0.15),
        labelStyle: TextStyle(
          color: isSelected ? color : AppTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _filterMode = value;
            });
          }
        },
      ),
    );
  }

  Widget _buildCageCard(CageModel cage) {
    Color headerColor;
    String statusLabel = 'Trống';

    switch (cage.status) {
      case 'OCCUPIED':
        headerColor = Colors.green;
        statusLabel = 'Đang ở';
        break;
      case 'OVERDUE':
        headerColor = Colors.red;
        statusLabel = 'Quá hạn!';
        break;
      case 'MAINTENANCE':
        headerColor = Colors.grey[600]!;
        statusLabel = 'Bảo trì';
        break;
      case 'CHECKOUT':
        headerColor = Colors.amber;
        statusLabel = 'Xuất chuồng';
        break;
      case 'DEPOSITED':
        headerColor = Colors.blue;
        statusLabel = 'Đã cọc';
        break;
      case 'AVAILABLE':
      default:
        headerColor = Colors.grey;
        statusLabel = 'Trống';
        break;
    }

    final hasPet = cage.status != 'AVAILABLE' && cage.status != 'MAINTENANCE' && cage.pet != null;

    return Card(
      child: InkWell(
        onTap: () => _showCageActions(cage),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // Card Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      cage.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    statusLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            // Card Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: hasPet
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            cage.pet!.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Chủ: ${cage.pet!.owner?.fullName ?? "Ẩn"}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      )
                    : Center(
                        child: Text(
                          cage.status == 'MAINTENANCE' ? '🔧 Cần dọn lồng' : '🏠 Trống',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCageActions(CageModel cage) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Thao tác cho lồng: ${cage.name}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const Divider(height: 1),
              if (cage.status == 'AVAILABLE') ...[
                ListTile(
                  leading: const Icon(Icons.input, color: Colors.green),
                  title: const Text('Nhập chuồng / Nhận thú cưng'),
                  onTap: () {
                    Navigator.pop(context);
                    _openAdmitPetModal(cage);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.build, color: Colors.orange),
                  title: const Text('Báo lồng bẩn / Bảo trì'),
                  onTap: () => _updateCage(cage.id, 'MAINTENANCE'),
                ),
              ],
              if (cage.status == 'MAINTENANCE') ...[
                ListTile(
                  leading: const Icon(Icons.cleaning_services, color: Colors.green),
                  title: const Text('Dọn chuồng xong (Đặt Trống)'),
                  onTap: () => _updateCage(cage.id, 'AVAILABLE'),
                ),
              ],
              if (cage.status == 'OCCUPIED' || cage.status == 'OVERDUE' || cage.status == 'DEPOSITED') ...[
                ListTile(
                  leading: const Icon(Icons.outbox, color: Colors.orange),
                  title: const Text('Cập nhật chuẩn bị xuất chuồng'),
                  onTap: () => _updateCage(cage.id, 'CHECKOUT', petId: cage.petId, notes: cage.notes),
                ),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline, color: Colors.green),
                  title: const Text('Hoàn tất lưu trú / Xuất chuồng (Đặt Trống)'),
                  onTap: () => _updateCage(cage.id, 'MAINTENANCE'), // sets to maintenance/cleaning on checkout
                ),
              ],
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateCage(String cageId, String status, {String? petId, String? notes}) async {
    Navigator.pop(context);
    final boardingProvider = Provider.of<BoardingProvider>(context, listen: false);
    final success = await boardingProvider.updateCageStatus(cageId, status, petId: petId, notes: notes);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật trạng thái lồng thành công')));
      _loadBoarding();
    }
  }

  void _openAdmitPetModal(CageModel cage) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: AdmitPetModal(
            cage: cage,
            onAdmitted: () {
              _loadBoarding();
            },
          ),
        );
      },
    );
  }
}
