import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab5/models/calculation_model.dart';
import 'package:lab5/screens/calculator_cubit.dart';
import 'package:lab5/screens/calculator_state.dart';
import 'package:lab5/screens/history_screen.dart';
import 'package:lab5/widgets/input_form.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор кинетической энергии (Cubit)'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.history),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HistoryScreen(),
              ),
            );
          },
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text(
                'Игумнова Наталья Романовна',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocConsumer<CalculatorCubit, CalculatorState>(
        listener: (context, state) {
          // Обработка ошибок
          if (state is CalculatorErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return _buildBody(context, state);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, CalculatorState state) {
    final cubit = context.read<CalculatorCubit>();

    if (state is CalculatorInitial || state is CalculatorInputState) {
      final inputState = state is CalculatorInputState
          ? state
          : CalculatorInputState(
              calculation: Calculation.empty()); // Теперь работает!

      return SingleChildScrollView(
        child: InputForm(
          onMassChanged: cubit.updateMass,
          onVelocityChanged: cubit.updateVelocity,
          onAgreementChanged: cubit.updateAgreement,
          onCalculate: cubit.calculate,
          massError: inputState.massError,
          velocityError: inputState.velocityError,
          isAgreed: inputState.calculation.isAgreed,
          isFormValid: inputState.isFormValid,
          mass: inputState.calculation.mass,
          velocity: inputState.calculation.velocity,
        ),
      );
    }

    if (state is CalculatorCalculatingState) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              'Выполняется расчет...',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      );
    }

    if (state is CalculatorResultState) {
      final calculation = state.calculation;
      final color = Color(state.colorValue);

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Карточка с результатом
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              color: color.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  children: [
                    const Text(
                      'Кинетическая энергия:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Основной результат
                    Text(
                      '${calculation.kineticEnergy.toStringAsFixed(2)} Дж',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10),

                    // Описание энергии
                    Text(
                      state.energyDescription,
                      style: TextStyle(
                        fontSize: 18,
                        color: color,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Входные данные
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Входные данные:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text('Масса: ${calculation.mass.toStringAsFixed(2)} кг'),
                    Text(
                        'Скорость: ${calculation.velocity.toStringAsFixed(2)} м/с'),
                    const SizedBox(height: 10),
                    Text(
                      'Рассчитано: ${calculation.timestamp.hour}:${calculation.timestamp.minute}:${calculation.timestamp.second}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Детали расчета
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Детали расчета:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'E = (${calculation.mass.toStringAsFixed(2)} × ${calculation.velocity.toStringAsFixed(2)}²) / 2',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'E = (${calculation.mass.toStringAsFixed(2)} × ${(calculation.velocity * calculation.velocity).toStringAsFixed(4)}) / 2',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'E = ${calculation.kineticEnergy.toStringAsFixed(2)} Дж',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Кнопки управления
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: cubit.resetToInput,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Новый расчет'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Показываем сообщение о сохранении
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Результат сохранен в историю'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      cubit.resetToInput();
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Сохранить'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (state is CalculatorErrorState) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 20),
            Text(
              state.errorMessage,
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: cubit.resetToInput,
              child: const Text('Попробовать снова'),
            ),
          ],
        ),
      );
    }

    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
