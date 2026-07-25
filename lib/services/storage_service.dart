import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  factory StorageService() {
    return _instance;
  }

  StorageService._internal();

  Future<void> init() async {
    if (_isInitialized) return;
    _prefs = await SharedPreferences.getInstance();
    _isInitialized = true;

    // Set default password if not exists
    if (_prefs.getString(_keyAdminPassword) == null) {
      await _prefs.setString(_keyAdminPassword, '1234');
    }
  }

  static const String _keyDestinationNumber = 'destination_number';
  static const String _keyAdminPassword = 'admin_password';

  // Get destination phone number
  String getDestinationNumber() {
    return _prefs.getString(_keyDestinationNumber) ?? '';
  }

  // Set destination phone number
  Future<bool> setDestinationNumber(String number) async {
    return await _prefs.setString(_keyDestinationNumber, number);
  }

  // Verify PIN/password
  bool verifyPassword(String password) {
    final savedPassword = _prefs.getString(_keyAdminPassword);
    return savedPassword == password;
  }

  // Set new PIN/password
  Future<bool> setAdminPassword(String newPassword) async {
    if (newPassword.isEmpty) return false;
    return await _prefs.setString(_keyAdminPassword, newPassword);
  }
  
  static const String _keyThemeMode = 'theme_mode';

  // Get theme mode (0: system, 1: light, 2: dark)
  int getThemeMode() {
    return _prefs.getInt(_keyThemeMode) ?? 1; // Default to Light
  }

  // Set theme mode
  Future<bool> setThemeMode(int mode) async {
    return await _prefs.setInt(_keyThemeMode, mode);
  }
}
