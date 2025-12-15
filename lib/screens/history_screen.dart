import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lab5/models/calculation_model.dart';
import 'package:lab5/screens/history_cubit.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryCubit()..loadHistory(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('История расчетов'),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Очистить историю'),
                    content: const Text(
                        'Вы уверены, что хотите удалить всю историю расчетов?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Отмена'),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<HistoryCubit>().clearHistory();
                          Navigator.pop(context);
                        },
                        child: const Text('Очистить'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            if (state is HistoryLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is HistoryError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<HistoryCubit>().loadHistory(),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              );
            }

            if (state is HistoryLoaded) {
              final calculations = state.calculations;

              if (calculations.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'История расчетов пуста',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: calculations.length,
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final calculation = calculations[index];
                  return _buildCalculationCard(context, calculation);
                },
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _buildCalculationCard(BuildContext context, Calculation calculation) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    final color = _getEnergyColor(calculation.kineticEnergy);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${calculation.kineticEnergy.toStringAsFixed(2)} Дж',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    if (calculation.id != null) {
                      context
                          .read<HistoryCubit>()
                          .deleteCalculation(calculation.id!);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Масса: ${calculation.mass.toStringAsFixed(2)} кг',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Скорость: ${calculation.velocity.toStringAsFixed(2)} м/с',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              dateFormat.format(calculation.timestamp),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.check_circle, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Text(
                  calculation.isAgreed ? 'Согласие получено' : 'Без согласия',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getEnergyColor(double energy) {
    if (energy < 10) return Colors.green;
    if (energy < 100) return Colors.blue;
    if (energy < 1000) return Colors.orange;
    return Colors.red;
  }
}
