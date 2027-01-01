import 'package:checkly/core/error/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SettingsLocalDataSource {
  String getInspectorName();
  Future<void> setInspectorName(String name);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  const SettingsLocalDataSourceImpl(this._prefs);

  static const _inspectorKey = 'inspector';

  final SharedPreferences _prefs;

  @override
  String getInspectorName() => _prefs.getString(_inspectorKey) ?? '';

  @override
  Future<void> setInspectorName(String name) async {
    final saved = await _prefs.setString(_inspectorKey, name.trim());
    if (!saved) throw const StorageException('Réglage non enregistré');
  }
}
