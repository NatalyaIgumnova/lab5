import 'package:equatable/equatable.dart';
import 'package:lab5/models/calculation_model.dart';

// Базовое абстрактное состояние
abstract class CalculatorState extends Equatable {
  const CalculatorState();

  @override
  List<Object?> get props => [];
}

// Начальное состояние
class CalculatorInitial extends CalculatorState {
  const CalculatorInitial();
}

// Состояние ввода данных
class CalculatorInputState extends CalculatorState {
  final Calculation calculation;
  final String? massError;
  final String? velocityError;
  final bool isFormValid;

  CalculatorInputState({
    required this.calculation,
    this.massError,
    this.velocityError,
    this.isFormValid = false,
  });

  CalculatorInputState copyWith({
    Calculation? calculation,
    String? massError,
    String? velocityError,
    bool? isFormValid,
  }) {
    return CalculatorInputState(
      calculation: calculation ?? this.calculation,
      massError: massError,
      velocityError: velocityError,
      isFormValid: isFormValid ?? this.isFormValid,
    );
  }

  @override
  List<Object?> get props => [
        calculation,
        massError,
        velocityError,
        isFormValid,
      ];
}

// Состояние расчета
class CalculatorCalculatingState extends CalculatorState {
  const CalculatorCalculatingState();
}

// Состояние результата
class CalculatorResultState extends CalculatorState {
  final Calculation calculation;
  final String energyDescription;
  final int colorValue;

  const CalculatorResultState({
    required this.calculation,
    required this.energyDescription,
    required this.colorValue,
  });

  @override
  List<Object?> get props => [calculation, energyDescription, colorValue];
}

// Состояние ошибки
class CalculatorErrorState extends CalculatorState {
  final String errorMessage;

  const CalculatorErrorState(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
