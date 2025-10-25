import 'package:shared_preferences/shared_preferences.dart';

class DataManager {
  static const String _sensitiveKey = 'mi_dato_secreto';

  // Guarda un dato sensible
  Future<void> saveSensitiveData(String data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sensitiveKey, data);
    print('DataManager: Dato guardado.');
  }

  // Carga el dato sensible
  Future<String?> loadSensitiveData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sensitiveKey);
  }

  // ¡La función clave! Borra todos los datos.
  Future<void> wipeAllSensitiveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('***********************************');
    print('DataManager: ¡DATOS SENSIBLES BORRADOS!');
    print('***********************************');
  }
}
