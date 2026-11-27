import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  SharedPrefService([this._preferences]);

  final SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _store => _preferences ?? SharedPreferencesAsync();

  Future<List<String>?> getStringList(String key) {
    return _store.getStringList(key);
  }

  Future<void> setStringList(String key, List<String> value) {
    return _store.setStringList(key, value);
  }
}
