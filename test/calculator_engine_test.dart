import 'package:calculator_flutter/domain/calc/calculator_engine.dart';
import 'package:calculator_flutter/domain/calc/calc_state.dart';
import 'package:calculator_flutter/domain/calc/operator.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculatorEngine', () {
    late CalculatorEngine engine;
    late CalcState state;

    setUp(() {
      engine = CalculatorEngine();
      state = const CalcState();
    });

    group('Basic Operations', () {
      test('2 + 3 = 5', () {
        state = engine.onDigit(state, '2');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '3');
        state = engine.onEquals(state);
        expect(state.display, '5');
      });

      test('10 - 3 = 7', () {
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '0');
        state = engine.onOperator(state, Operator.subtract);
        state = engine.onDigit(state, '3');
        state = engine.onEquals(state);
        expect(state.display, '7');
      });

      test('4 × 5 = 20', () {
        state = engine.onDigit(state, '4');
        state = engine.onOperator(state, Operator.multiply);
        state = engine.onDigit(state, '5');
        state = engine.onEquals(state);
        expect(state.display, '20');
      });

      test('20 ÷ 4 = 5', () {
        state = engine.onDigit(state, '2');
        state = engine.onDigit(state, '0');
        state = engine.onOperator(state, Operator.divide);
        state = engine.onDigit(state, '4');
        state = engine.onEquals(state);
        expect(state.display, '5');
      });
    });

    group('Immediate Calculation Mode', () {
      test('2 + 3 × 4 = 20 (immediate calculation)', () {
        // 2 + 3 = 5, then 5 × 4 = 20
        state = engine.onDigit(state, '2');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '3');
        state = engine.onOperator(state, Operator.multiply); // Triggers calculation of 2+3
        expect(state.display, '5');
        state = engine.onDigit(state, '4');
        state = engine.onEquals(state);
        expect(state.display, '20');
      });
    });

    group('Percentage Operations', () {
      test('200 + 10% = 220', () {
        state = engine.onDigit(state, '2');
        state = engine.onDigit(state, '0');
        state = engine.onDigit(state, '0');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '0');
        state = engine.onPercent(state);
        state = engine.onEquals(state);
        expect(state.display, '220');
      });

      test('200 - 10% = 180', () {
        state = engine.onDigit(state, '2');
        state = engine.onDigit(state, '0');
        state = engine.onDigit(state, '0');
        state = engine.onOperator(state, Operator.subtract);
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '0');
        state = engine.onPercent(state);
        state = engine.onEquals(state);
        expect(state.display, '180');
      });

      test('50 × 10% = 5', () {
        state = engine.onDigit(state, '5');
        state = engine.onDigit(state, '0');
        state = engine.onOperator(state, Operator.multiply);
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '0');
        state = engine.onPercent(state);
        state = engine.onEquals(state);
        expect(state.display, '5');
      });

      test('50 ÷ 10% = 500', () {
        state = engine.onDigit(state, '5');
        state = engine.onDigit(state, '0');
        state = engine.onOperator(state, Operator.divide);
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '0');
        state = engine.onPercent(state);
        state = engine.onEquals(state);
        expect(state.display, '500');
      });
    });

    group('Consecutive Equals', () {
      test('5 + 3 = = = gives 8, 11, 14', () {
        state = engine.onDigit(state, '5');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '3');
        state = engine.onEquals(state);
        expect(state.display, '8');

        state = engine.onEquals(state);
        expect(state.display, '11');

        state = engine.onEquals(state);
        expect(state.display, '14');
      });
    });

    group('Floating Point Precision', () {
      test('0.1 + 0.2 = 0.3 (no floating point error)', () {
        state = engine.onDigit(state, '0');
        state = engine.onDecimal(state);
        state = engine.onDigit(state, '1');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '0');
        state = engine.onDecimal(state);
        state = engine.onDigit(state, '2');
        state = engine.onEquals(state);
        expect(state.display, '0.3');
        expect(state.left, Decimal.parse('0.3'));
      });
    });

    group('Error Handling', () {
      test('1 ÷ 0 = Error', () {
        state = engine.onDigit(state, '1');
        state = engine.onOperator(state, Operator.divide);
        state = engine.onDigit(state, '0');
        state = engine.onEquals(state);
        expect(state.display, 'Error');
        expect(state.error, true);
      });

      test('After error, new digit input resets', () {
        state = engine.onDigit(state, '1');
        state = engine.onOperator(state, Operator.divide);
        state = engine.onDigit(state, '0');
        state = engine.onEquals(state);
        expect(state.error, true);

        // New input should reset
        state = engine.onDigit(state, '5');
        expect(state.error, false);
        expect(state.display, '5');
      });
    });

    group('Plus/Minus Toggle', () {
      test('Toggle sign on input', () {
        state = engine.onDigit(state, '5');
        state = engine.onPlusMinus(state);
        expect(state.display, '-5');

        state = engine.onPlusMinus(state);
        expect(state.display, '5');
      });

      test('Toggle sign on result', () {
        state = engine.onDigit(state, '2');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '3');
        state = engine.onEquals(state);
        expect(state.display, '5');

        state = engine.onPlusMinus(state);
        expect(state.display, '-5');
      });
    });

    group('Clear Operations', () {
      test('Clear during input clears current number', () {
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '2');
        state = engine.onDigit(state, '3');
        state = engine.onClear(state, false);
        expect(state.display, '0');
        expect(state.right, null);
      });

      test('Long press clear resets everything', () {
        state = engine.onDigit(state, '5');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '3');
        state = engine.onClear(state, true);
        expect(state.display, '0');
        expect(state.left, null);
        expect(state.right, null);
        expect(state.op, null);
      });
    });

    group('Decimal Point', () {
      test('Input decimal creates 0.', () {
        state = engine.onDecimal(state);
        expect(state.display, '0.');
      });

      test('Cannot input multiple decimal points', () {
        state = engine.onDigit(state, '1');
        state = engine.onDecimal(state);
        state = engine.onDigit(state, '5');
        state = engine.onDecimal(state); // Should be ignored
        expect(state.display, '1.5');
      });

      test('Decimal operations work correctly', () {
        state = engine.onDigit(state, '1');
        state = engine.onDecimal(state);
        state = engine.onDigit(state, '5');
        state = engine.onOperator(state, Operator.add);
        state = engine.onDigit(state, '2');
        state = engine.onDecimal(state);
        state = engine.onDigit(state, '5');
        state = engine.onEquals(state);
        expect(state.display, '4');
      });
    });

    group('Backspace', () {
      test('Backspace removes last digit', () {
        state = engine.onDigit(state, '1');
        state = engine.onDigit(state, '2');
        state = engine.onDigit(state, '3');
        state = engine.onBackspace(state);
        expect(state.display, '12');
      });

      test('Backspace on single digit gives 0', () {
        state = engine.onDigit(state, '5');
        state = engine.onBackspace(state);
        expect(state.display, '0');
      });
    });
  });
}
