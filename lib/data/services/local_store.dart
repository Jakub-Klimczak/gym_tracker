import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LocalStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class PreferencesStore implements LocalStore {
  PreferencesStore(this.prefs);
  final SharedPreferences prefs;

  @override
  String? read(String key) => prefs.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await prefs.remove(key);
  }
}
