import 'package:flutter/material.dart';

class InputForm extends StatelessWidget {
  final Function(String) onMassChanged;
  final Function(String) onVelocityChanged;
  final Function(bool) onAgreementChanged;
  final VoidCallback onCalculate;
  final String? massError;
  final String? velocityError;
  final bool isAgreed;
  final bool isFormValid;
  final double mass;
  final double velocity;

  const InputForm({
    super.key,
    required this.onMassChanged,
    required this.onVelocityChanged,
    required this.onAgreementChanged,
    required this.onCalculate,
    this.massError,
    this.velocityError,
    required this.isAgreed,
    required this.isFormValid,
    required this.mass,
    required this.velocity,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Поле ввода массы
          TextFormField(
            initialValue: mass > 0 ? mass.toString() : '',
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Масса тела (кг)',
              hintText: 'Введите массу в килограммах',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              errorText: massError,
              prefixIcon: const Icon(Icons.scale),
            ),
            onChanged: onMassChanged,
          ),

          const SizedBox(height: 20),

          // Поле ввода скорости
          TextFormField(
            initialValue: velocity > 0 ? velocity.toString() : '',
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Скорость (м/с)',
              hintText: 'Введите скорость в метрах в секунду',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              errorText: velocityError,
              prefixIcon: const Icon(Icons.speed),
            ),
            onChanged: onVelocityChanged,
          ),

          const SizedBox(height: 20),

          // Чекбокс согласия
          CheckboxListTile(
            title: const Text(
              'Я согласен на обработку персональных данных',
              style: TextStyle(fontSize: 16),
            ),
            subtitle: const Text(
              'Необходимо для выполнения расчетов',
              style: TextStyle(fontSize: 14),
            ),
            value: isAgreed,
            onChanged: (value) => onAgreementChanged(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Colors.blue,
          ),

          const SizedBox(height: 30),

          // Кнопка расчета
          Center(
            child: ElevatedButton.icon(
              onPressed: isFormValid && isAgreed ? onCalculate : null,
              icon: const Icon(Icons.calculate),
              label: const Text(
                'Рассчитать кинетическую энергию',
                style: TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Информация о формуле
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Формула кинетической энергии:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'E = (m × v²) / 2',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.blue[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'где:',
                    style: TextStyle(fontSize: 14),
                  ),
                  const Text('E - кинетическая энергия (Дж)'),
                  const Text('m - масса тела (кг)'),
                  const Text('v - скорость тела (м/с)'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
