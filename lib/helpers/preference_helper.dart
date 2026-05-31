import 'package:shared_preferences/shared_preferences.dart';

class PreferenceHelper {
  static const String keyUserName = 'user_name';
  static const String keyFavoriteSport = 'favorite_sport';

  // Get user name (default: "Pemain Baru")
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUserName) ?? 'Pemain Baru';
  }

  // Set user name
  static Future<bool> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(keyUserName, name);
  }

  // Get favorite sport (default: "Futsal")
  static Future<String> getFavoriteSport() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFavoriteSport) ?? 'Futsal';
  }

  // Set favorite sport
  static Future<bool> setFavoriteSport(String sport) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(keyFavoriteSport, sport);
  }
}
