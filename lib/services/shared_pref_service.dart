import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  static const String _themeKey = 'theme_mode';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _keyUserImage = 'user_image'; // Menggunakan key yang konsisten

  // --- Theme Settings ---
  Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode);
  }

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeKey) ?? 'system';
  }

  // --- User Profile (Nama & Email) ---
  Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey) ?? 'Pengguna HijabKu';
  }

  Future<void> setUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEmailKey, email);
  }

  Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey) ?? 'user@hijabku.com';
  }

  // --- User Profile (Foto Profil) ---

  // Fungsi yang Anda minta (setUserProfile) disesuaikan dengan key internal
  Future<void> setUserProfile(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserImage, path);
  }

  // Fungsi yang Anda minta (getUserProfile) disesuaikan dengan key internal
  Future<String?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserImage);
  }

  // Alias untuk setUserImage agar kode lama tidak error jika ada yang memanggilnya
  Future<void> setUserImage(String path) => setUserProfile(path);

  // Alias untuk getUserImage agar tetap kompatibel dengan string kosong sebagai default
  Future<String> getUserImage() async {
    return (await getUserProfile()) ?? '';
  }

  // --- Clear Data ---
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}