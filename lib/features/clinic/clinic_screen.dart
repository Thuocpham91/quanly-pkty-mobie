import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../appointments/appointments_screen.dart';
import '../pets/pets_screen.dart';

class ClinicScreen extends StatelessWidget {
  const ClinicScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Phòng khám lâm sàng'),
          bottom: const TabBar(
            indicatorColor: AppTheme.primary,
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textSecondary,
            tabs: [
              Tab(icon: Icon(Icons.calendar_today), text: 'Lịch hẹn hôm nay'),
              Tab(icon: Icon(Icons.pets), text: 'Danh sách Thú cưng'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AppointmentsScreen(),
            PetsScreen(),
          ],
        ),
      ),
    );
  }
}
