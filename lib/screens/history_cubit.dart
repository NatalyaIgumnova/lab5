import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab5/models/calculation_model.dart';
import 'package:lab5/data/database_provider.dart';

// Состояния
abstract class HistoryState {}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<Calculation> calculations;

  HistoryLoaded(this.calculations);
}

class HistoryError extends HistoryState {
  final String message;

  HistoryError(this.message);
}

// Cubit
class HistoryCubit extends Cubit<HistoryState> {
  final DatabaseProvider _databaseProvider;

  HistoryCubit()
      : _databaseProvider = DatabaseProvider.instance,
        super(HistoryInitial());

  // Загрузка истории
  Future<void> loadHistory() async {
    try {
      emit(HistoryLoading());

      final calculations = await _databaseProvider.getAllCalculations();

      emit(HistoryLoaded(calculations));
    } catch (e) {
      emit(HistoryError('Ошибка загрузки истории: $e'));
    }
  }

  // Добавление расчета в историю
  Future<void> addToHistory(Calculation calculation) async {
    try {
      await _databaseProvider.insertCalculation(calculation);

      // Перезагружаем историю
      await loadHistory();
    } catch (e) {
      emit(HistoryError('Ошибка сохранения: $e'));
    }
  }

  // Удаление расчета
  Future<void> deleteCalculation(int id) async {
    try {
      await _databaseProvider.deleteCalculation(id);
      await loadHistory();
    } catch (e) {
      emit(HistoryError('Ошибка удаления: $e'));
    }
  }

  // Очистка всей истории
  Future<void> clearHistory() async {
    try {
      await _databaseProvider.deleteAllCalculations();
      emit(HistoryLoaded([]));
    } catch (e) {
      emit(HistoryError('Ошибка очистки истории: $e'));
    }
  }
}
