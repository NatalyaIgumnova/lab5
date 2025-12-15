import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab5/data/database_provider.dart';
import 'package:lab5/data/shared_preferences.dart';
import 'package:lab5/models/calculation_model.dart';
import 'package:lab5/screens/calculator_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  final DatabaseProvider _databaseProvider;
  StreamSubscription? _calculationSubscription;

  CalculatorCubit()
      : _databaseProvider = DatabaseProvider.instance,
        super(const CalculatorInitial()) {
    // Добавьте const
    _loadLastInputs();
  }

  @override
  Future<void> close() {
    _calculationSubscription?.cancel();
    return super.close();
  }

  Future<void> _loadLastInputs() async {
    try {
      final lastInputs = await AppPreferences.getLastInputs();
      final agreement = await AppPreferences.getAgreement();

      final calculation = Calculation(
        mass: lastInputs['mass'] ?? 0,
        velocity: lastInputs['velocity'] ?? 0,
        isAgreed: agreement,
      );

      emit(CalculatorInputState(
        calculation: calculation,
        isFormValid: _isFormValid(calculation, null, null),
      ));
    } catch (e) {
      emit(CalculatorInputState(calculation: Calculation.empty()));
    }
  }

  // Обновление массы
  void updateMass(String value) {
    final currentState = state;
    if (currentState is CalculatorInputState) {
      double? mass = double.tryParse(value);
      String? massError = _validateMass(value);

      final newCalculation = currentState.calculation.copyWith(mass: mass ?? 0);

      // Сохраняем в SharedPreferences
      _saveToPreferences(newCalculation.mass, newCalculation.velocity);

      emit(currentState.copyWith(
        calculation: newCalculation,
        massError: massError,
        isFormValid: _isFormValid(
          newCalculation,
          massError,
          currentState.velocityError,
        ),
      ));
    }
  }

  // Обновление скорости
  void updateVelocity(String value) {
    final currentState = state;
    if (currentState is CalculatorInputState) {
      double? velocity = double.tryParse(value);
      String? velocityError = _validateVelocity(value);

      final newCalculation =
          currentState.calculation.copyWith(velocity: velocity ?? 0);

      // Сохраняем в SharedPreferences
      _saveToPreferences(newCalculation.mass, newCalculation.velocity);

      emit(currentState.copyWith(
        calculation: newCalculation,
        velocityError: velocityError,
        isFormValid: _isFormValid(
          newCalculation,
          currentState.massError,
          velocityError,
        ),
      ));
    }
  }

  // Обновление согласия
  void updateAgreement(bool value) {
    final currentState = state;
    if (currentState is CalculatorInputState) {
      final newCalculation = currentState.calculation.copyWith(isAgreed: value);

      // Сохраняем в SharedPreferences
      AppPreferences.saveAgreement(value);

      emit(currentState.copyWith(
        calculation: newCalculation,
        isFormValid: _isFormValid(
          newCalculation,
          currentState.massError,
          currentState.velocityError,
        ),
      ));
    }
  }

  // Выполнение расчета
  Future<void> calculate() async {
    final currentState = state;
    if (currentState is CalculatorInputState) {
      // Проверка валидности формы
      if (!currentState.isFormValid || !currentState.calculation.isAgreed) {
        emit(const CalculatorErrorState(
          // Добавьте const
          'Пожалуйста, заполните все поля правильно и согласитесь на обработку данных',
        ));
        return;
      }

      // Переход в состояние расчета
      emit(const CalculatorCalculatingState()); // Добавьте const

      // Имитация задержки расчета
      await Future.delayed(const Duration(milliseconds: 500));

      try {
        final calculation = currentState.calculation;
        final energy =
            _calculateKineticEnergy(calculation.mass, calculation.velocity);
        final description = _getEnergyDescription(energy);
        final colorValue = _getEnergyColor(energy);

        final resultCalculation = calculation.copyWith(
          kineticEnergy: energy,
          timestamp: DateTime.now(),
        );

        // Сохраняем в базу данных
        await _databaseProvider.insertCalculation(resultCalculation);

        // Сохраняем в SharedPreferences
        await _saveToPreferences(calculation.mass, calculation.velocity);

        emit(CalculatorResultState(
          calculation: resultCalculation,
          energyDescription: description,
          colorValue: colorValue,
        ));
      } catch (e) {
        emit(CalculatorErrorState('Ошибка расчета: $e'));
      }
    }
  }

  // Возврат к вводу данных
  void resetToInput() {
    final currentState = state;
    if (currentState is CalculatorInputState) {
      emit(currentState.copyWith(
        calculation: Calculation.empty(),
        massError: null,
        velocityError: null,
        isFormValid: false,
      ));
    } else {
      emit(CalculatorInputState(calculation: Calculation.empty()));
    }
  }

  // Валидация массы
  String? _validateMass(String? value) {
    if (value == null || value.isEmpty) {
      return 'Пожалуйста, введите массу';
    }

    final mass = double.tryParse(value);
    if (mass == null) {
      return 'Пожалуйста, введите корректное число';
    }

    if (mass <= 0) {
      return 'Масса должна быть больше 0';
    }

    if (mass > 1000000) {
      return 'Масса слишком большая';
    }

    return null;
  }

  // Валидация скорости
  String? _validateVelocity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Пожалуйста, введите скорость';
    }

    final velocity = double.tryParse(value);
    if (velocity == null) {
      return 'Пожалуйста, введите корректное число';
    }

    if (velocity < 0) {
      return 'Скорость не может быть отрицательной';
    }

    if (velocity > 300000) {
      return 'Скорость слишком большая';
    }

    return null;
  }

  // Проверка валидности формы
  bool _isFormValid(
    Calculation calculation,
    String? massError,
    String? velocityError,
  ) {
    return calculation.mass > 0 &&
        calculation.velocity >= 0 &&
        massError == null &&
        velocityError == null;
  }

  // Расчет кинетической энергии
  double _calculateKineticEnergy(double mass, double velocity) {
    return (mass * velocity * velocity) / 2;
  }

  // Получение описания энергии
  String _getEnergyDescription(double energy) {
    if (energy < 1) return 'Практически нулевая энергия';
    if (energy < 10) return 'Очень маленькая энергия';
    if (energy < 100) return 'Небольшая энергия';
    if (energy < 1000) return 'Средняя энергия';
    if (energy < 10000) return 'Большая энергия';
    if (energy < 100000) return 'Очень большая энергия';
    return 'Колоссальная энергия! Будьте осторожны!';
  }

  // Получение цвета энергии
  int _getEnergyColor(double energy) {
    if (energy < 10) return 0xFF4CAF50; // Green
    if (energy < 100) return 0xFF2196F3; // Blue
    if (energy < 1000) return 0xFFFF9800; // Orange
    return 0xFFF44336; // Red
  }

  // Сохранение в SharedPreferences
  Future<void> _saveToPreferences(double mass, double velocity) async {
    await AppPreferences.saveLastInputs(mass, velocity);
  }

  // Получение истории расчетов
  Future<List<Calculation>> getHistory() async {
    return await _databaseProvider.getAllCalculations();
  }

  // Очистка истории
  Future<void> clearHistory() async {
    await _databaseProvider.deleteAllCalculations();
  }
}
