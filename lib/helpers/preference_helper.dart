import 'package:shared_preferences/shared_preferences.dart';

class PreferenceHelper {
  static const String keyUserName = 'user_name';
  static const String keyFavoriteSport = 'favorite_sport';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserLevel = 'user_level';

  // 1. Get user name (default: "Pemain Baru")
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUserName) ?? 'Pemain Baru';
  }

  // Set user name
  static Future<bool> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(keyUserName, name);
  }

  // 2. Get favorite sport (default: "Padel")
  static Future<String> getFavoriteSport() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFavoriteSport) ?? 'Padel';
  }

  // Set favorite sport
  static Future<bool> setFavoriteSport(String sport) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(keyFavoriteSport, sport);
  }

  // 3. Get user phone number (default: "081234567890")
  static Future<String> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUserPhone) ?? '081234567890';
  }

  // Set user phone number
  static Future<bool> setUserPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(keyUserPhone, phone);
  }

  // 4. Get user skill level (default: "Pemula")
  static Future<String> getUserLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUserLevel) ?? 'Pemula';
  }

  static const String keyIsDarkMode = 'is_dark_mode';

  // Set user skill level
  static Future<bool> setUserLevel(String level) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(keyUserLevel, level);
  }

  // Get dark mode preference (default: true)
  static Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsDarkMode) ?? true;
  }

  // Set dark mode preference
  static Future<bool> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setBool(keyIsDarkMode, isDark);
  }
}
