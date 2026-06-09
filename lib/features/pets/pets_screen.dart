import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/pet_provider.dart';
import '../../providers/branch_provider.dart';
import '../../models/pet_model.dart';
import 'medical_records_modal.dart';
import 'pet_registration_modal.dart';

class PetsScreen extends StatefulWidget {
  const PetsScreen({Key? key}) : super(key: key);

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

// removed stray placeholder state class

class _PetsScreenState extends State<PetsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPets(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPets({bool refresh = false}) async {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    await petProvider.fetchPets(branchProvider.selectedBranchId, refresh: refresh);
  }

  void _onSearchChanged(String query) {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    petProvider.setSearchTerm(query);
    _loadPets(refresh: true);
  }

  void _openPetRegistrationModal([PetModel? pet]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: PetRegistrationModal(
            pet: pet,
            onSaved: () {
              _loadPets(refresh: true);
            },
          ),
        );
      },
    );
  }

  void _openMedicalRecordsModal(PetModel pet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return MedicalRecordsModal(
          pet: pet,
          onUpdate: () {
            _loadPets(refresh: true);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final branchProvider = Provider.of<BranchProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý thú cưng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.primary, size: 28),
            onPressed: () => _openPetRegistrationModal(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm thú cưng hoặc chủ nuôi...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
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

          // Pets List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadPets(refresh: true),
              child: petProvider.isLoading && petProvider.pets.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : petProvider.pets.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(
                              child: Text(
                                'Không tìm thấy thú cưng nào.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          itemCount: petProvider.pets.length,
                          separatorBuilder: (c, i) => const Divider(height: 1, color: AppTheme.border),
                          itemBuilder: (context, index) {
                            final pet = petProvider.pets[index];
                            final isCat = pet.species.toLowerCase() == 'cat' || pet.species.toLowerCase() == 'mèo';
                            final genderText = pet.gender == 'male'
                                ? 'Đực'
                                : pet.gender == 'female'
                                    ? 'Cái'
                                    : 'Chưa rõ';

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: isCat ? AppTheme.success.withOpacity(0.1) : AppTheme.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.pets,
                                  color: isCat ? AppTheme.success : AppTheme.primary,
                                  size: 24,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Text(
                                    pet.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '($genderText)',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Loài: ${isCat ? 'Mèo' : 'Chó'} | Giống: ${pet.breed ?? 'Chưa rõ'}'),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Chủ nuôi: ${pet.owner?.fullName ?? 'Chưa rõ'} (${pet.owner?.phone ?? 'Không có SĐT'})',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.file_copy_outlined, color: Colors.orange, size: 20),
                                    onPressed: () => _openMedicalRecordsModal(pet),
                                    tooltip: 'Bệnh án',
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (val) {
                                      if (val == 'edit') {
                                        _openPetRegistrationModal(pet);
                                      } else if (val == 'delete') {
                                        _confirmDelete(pet.id, pet.name);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Chỉnh sửa'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Xóa thú cưng', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa thú cưng $name không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final petProvider = Provider.of<PetProvider>(context, listen: false);
              final success = await petProvider.deletePet(id);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã xóa thú cưng thành công')),
                );
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
