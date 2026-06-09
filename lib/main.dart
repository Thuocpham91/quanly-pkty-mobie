import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/branch_selection_screen.dart';
import 'features/home/home_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/branch_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/pet_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/pos_provider.dart';
import 'providers/boarding_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/order_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (error) {
    debugPrint('Warning: Could not load .env file: $error');
  }

  // If BE_URL provided in .env, override AppConstants.baseUrl
  final be = dotenv.env['BE_URL'];
  if (be != null && be.isNotEmpty) {
    AppConstants.baseUrl = be;
  }

  final apiClient = ApiClient();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider(create: (_) => AuthProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => BranchProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => DashboardProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => PetProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => AppointmentProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => POSProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => BoardingProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => InventoryProvider(apiClient)),
        ChangeNotifierProvider(create: (_) => OrderProvider(apiClient)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.branchSelection: (context) => const BranchSelectionScreen(),
        AppRoutes.home: (context) => const HomeScreen(),
      },
    );
  }
}
