import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/calc/calc_notifier.dart';
import '../../domain/calc/operator.dart';
import 'key_button.dart';

/// Calculator keypad with all buttons
class Keypad extends ConsumerWidget {
  const Keypad({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(calcProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // Row 1: AC, ±, %, ÷
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: KeyButton(
                    label: 'AC',
                    semanticLabel: 'All Clear',
                    type: ButtonType.function,
                    onPressed: () => notifier.clear(longPress: false),
                    onLongPress: () => notifier.clear(longPress: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '±',
                    semanticLabel: 'Plus Minus',
                    type: ButtonType.function,
                    onPressed: () => notifier.toggleSign(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '%',
                    semanticLabel: 'Percent',
                    type: ButtonType.function,
                    onPressed: () => notifier.percentage(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '÷',
                    semanticLabel: 'Divide',
                    type: ButtonType.operator,
                    onPressed: () => notifier.inputOperator(Operator.divide),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Row 2: 7, 8, 9, ×
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: KeyButton(
                    label: '7',
                    onPressed: () => notifier.inputDigit('7'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '8',
                    onPressed: () => notifier.inputDigit('8'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '9',
                    onPressed: () => notifier.inputDigit('9'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '×',
                    semanticLabel: 'Multiply',
                    type: ButtonType.operator,
                    onPressed: () => notifier.inputOperator(Operator.multiply),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Row 3: 4, 5, 6, −
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: KeyButton(
                    label: '4',
                    onPressed: () => notifier.inputDigit('4'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '5',
                    onPressed: () => notifier.inputDigit('5'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '6',
                    onPressed: () => notifier.inputDigit('6'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '−',
                    semanticLabel: 'Subtract',
                    type: ButtonType.operator,
                    onPressed: () => notifier.inputOperator(Operator.subtract),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Row 4: 1, 2, 3, +
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: KeyButton(
                    label: '1',
                    onPressed: () => notifier.inputDigit('1'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '2',
                    onPressed: () => notifier.inputDigit('2'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '3',
                    onPressed: () => notifier.inputDigit('3'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '+',
                    semanticLabel: 'Add',
                    type: ButtonType.operator,
                    onPressed: () => notifier.inputOperator(Operator.add),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Row 5: ⌫, 0, ., =
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: KeyButton(
                    label: '⌫',
                    semanticLabel: 'Backspace',
                    type: ButtonType.function,
                    onPressed: () => notifier.backspace(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '0',
                    onPressed: () => notifier.inputDigit('0'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '.',
                    semanticLabel: 'Decimal',
                    onPressed: () => notifier.inputDecimal(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KeyButton(
                    label: '=',
                    semanticLabel: 'Equals',
                    type: ButtonType.operator,
                    onPressed: () => notifier.calculate(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
