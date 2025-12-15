import 'package:shared_preferences/shared_preferences.dart';
import 'package:lab5/models/calculation_model.dart';
import 'dart:convert';

class DatabaseProvider {
  static final DatabaseProvider instance = DatabaseProvider._internal();

  DatabaseProvider._internal();

  static const String _storageKey = 'calculations_history';

  // Добавление расчета
  Future<int> insertCalculation(Calculation calculation) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await _getHistory(prefs);

      // Генерируем ID
      final newId = history.isEmpty ? 1 : (history.first.id ?? 0) + 1;
      final calcWithId = calculation.copyWith(id: newId);

      // Добавляем в начало
      history.insert(0, calcWithId);

      // Сохраняем
      await _saveHistory(prefs, history);

      return newId;
    } catch (e) {
      return 0;
    }
  }

  // Получение всех расчетов
  Future<List<Calculation>> getAllCalculations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await _getHistory(prefs);
    } catch (e) {
      return [];
    }
  }

  // Удаление расчета
  Future<int> deleteCalculation(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await _getHistory(prefs);

      final initialLength = history.length;
      history.removeWhere((calc) => calc.id == id);

      if (history.length < initialLength) {
        await _saveHistory(prefs, history);
        return 1;
      }

      return 0;
    } catch (e) {
      return 0;
    }
  }

  // Очистка всей истории
  Future<int> deleteAllCalculations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      return 1;
    } catch (e) {
      return 0;
    }
  }

  // Вспомогательные методы

  Future<List<Calculation>> _getHistory(SharedPreferences prefs) async {
    final historyJson = prefs.getString(_storageKey);

    if (historyJson == null || historyJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> parsed = json.decode(historyJson);
      return parsed.map((map) => Calculation.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveHistory(
      SharedPreferences prefs, List<Calculation> history) async {
    try {
      final historyJson = json.encode(history.map((c) => c.toMap()).toList());
      await prefs.setString(_storageKey, historyJson);
      // ignore: empty_catches
    } catch (e) {}
  }
}
