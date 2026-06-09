import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_widgets.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/branch_provider.dart';
import '../../models/appointment_model.dart';
import 'booking_appointment_modal.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAppointments(refresh: true);
    });
  }

  Future<void> _loadAppointments({bool refresh = false}) async {
    final branchProvider = Provider.of<BranchProvider>(context, listen: false);
    final appProvider = Provider.of<AppointmentProvider>(context, listen: false);
    await appProvider.fetchAppointments(branchProvider.selectedBranchId, refresh: refresh);
  }

  void _openBookingModal() {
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
          child: BookingAppointmentModal(
            onSaved: () {
              _loadAppointments(refresh: true);
            },
          ),
        );
      },
    );
  }

  void _showStatusUpdateDialog(AppointmentModel app) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cập nhật trạng thái lịch hẹn'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Chờ khám (PENDING)'),
              leading: const Icon(Icons.hourglass_empty, color: AppTheme.warning),
              onTap: () => _updateStatus(app.id, 'PENDING'),
            ),
            ListTile(
              title: const Text('Đã khám xong (COMPLETED)'),
              leading: const Icon(Icons.check_circle_outline, color: AppTheme.success),
              onTap: () => _updateStatus(app.id, 'COMPLETED'),
            ),
            ListTile(
              title: const Text('Hủy lịch hẹn (CANCELLED)'),
              leading: const Icon(Icons.cancel_outlined, color: AppTheme.danger),
              onTap: () => _updateStatus(app.id, 'CANCELLED'),
            ),
            ListTile(
              title: const Text('Vắng mặt (NO_SHOW)'),
              leading: const Icon(Icons.remove_moderator_outlined, color: Colors.grey),
              onTap: () => _updateStatus(app.id, 'NO_SHOW'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(String id, String status) async {
    Navigator.pop(context);
    final appProvider = Provider.of<AppointmentProvider>(context, listen: false);
    final success = await appProvider.updateAppointment(id, {'status': status});
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật trạng thái thành công')),
      );
      _loadAppointments(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppointmentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch hẹn khám bệnh'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task, color: AppTheme.primary, size: 28),
            onPressed: _openBookingModal,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadAppointments(refresh: true),
        child: appProvider.isLoading && appProvider.appointments.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : appProvider.appointments.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'Không có lịch hẹn nào.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    itemCount: appProvider.appointments.length,
                    separatorBuilder: (c, i) => const Divider(height: 1, color: AppTheme.border),
                    itemBuilder: (context, index) {
                      final app = appProvider.appointments[index];
                      DateTime? parsedTime;
                      try {
                        parsedTime = DateTime.parse(app.dateTime).toLocal();
                      } catch (_) {}

                      return InkWell(
                        onTap: () => _showStatusUpdateDialog(app),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Date indicator box
                              Container(
                                width: 54,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      parsedTime != null ? DateFormat('dd').format(parsedTime) : '--',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primary),
                                    ),
                                    Text(
                                      parsedTime != null ? DateFormat('MMM').format(parsedTime) : '--',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Text detail
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          parsedTime != null ? DateFormat('HH:mm').format(parsedTime) : '',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                                        ),
                                        StatusBadge(status: app.status),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Bệnh nhân: ${app.pet?.name ?? 'Không rõ'} (${app.pet?.species == "Cat" ? "Mèo" : "Chó"})',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Chủ nuôi: ${app.customer?.fullName ?? 'Không rõ'} (${app.customer?.phone ?? ''})',
                                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      width: double.infinity,
                                      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(6)),
                                      child: Text(
                                        'Lý do khám: ${app.purpose.isNotEmpty ? app.purpose : "Khám tổng quát"}',
                                        style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
