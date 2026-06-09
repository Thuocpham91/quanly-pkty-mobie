class AppConstants {
  // Base API URL
  // 10.0.2.2 is the IP address pointing to localhost of host machine in Android Emulator.
  // Change to localhost if running on iOS simulator or physical device on the same network.
  // Base URL is mutable so it can be set from runtime environment (.env)
  static String baseUrl = 'http://10.0.2.2:9005/api/v1';

  // Shared Preferences Keys
  static const String keyToken = 'token';
  static const String keyUser = 'user';
  static const String keySelectedBranchId = 'selectedBranchId';
  static const String keyRememberedEmail = 'rememberedEmail';
  static const String keyRememberedPassword = 'rememberedPassword';

  // App Title
  static const String appName = 'Vet Clinic';
}
