import 'package:shared_preferences/shared_preferences.dart';
import 'package:lab5/models/calculation_model.dart'; // Добавьте этот импорт!
import 'dart:convert'; // Добавьте для работы с JSON

class AppPreferences {
  static const String _agreementKey = 'user_agreement';
  static const String _lastMassKey = 'last_mass';
  static const String _lastVelocityKey = 'last_velocity';
  static const String _historyKey = 'calculations_history'; // Для истории

  static Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }

  static Future<void> saveAgreement(bool agreed) async {
    final prefs = await _prefs;
    await prefs.setBool(_agreementKey, agreed);
  }

  static Future<bool> getAgreement() async {
    final prefs = await _prefs;
    return prefs.getBool(_agreementKey) ?? false;
  }

  static Future<void> saveLastInputs(double mass, double velocity) async {
    final prefs = await _prefs;
    await prefs.setDouble(_lastMassKey, mass);
    await prefs.setDouble(_lastVelocityKey, velocity);
  }

  static Future<Map<String, double>> getLastInputs() async {
    final prefs = await _prefs;
    return {
      'mass': prefs.getDouble(_lastMassKey) ?? 0,
      'velocity': prefs.getDouble(_lastVelocityKey) ?? 0,
    };
  }

  // Методы для хранения истории
  static Future<void> saveCalculation(Calculation calculation) async {
    final prefs = await _prefs;
    final history = await getHistory();
    history.add(calculation);

    final historyJson = json.encode(history.map((c) => c.toMap()).toList());
    await prefs.setString(_historyKey, historyJson);
  }

  static Future<List<Calculation>> getHistory() async {
    final prefs = await _prefs;
    final historyJson = prefs.getString(_historyKey);

    if (historyJson == null) return [];

    try {
      final List<dynamic> parsed = json.decode(historyJson);
      return parsed.map((map) => Calculation.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> clearHistory() async {
    final prefs = await _prefs;
    await prefs.remove(_historyKey);
  }

  static Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
