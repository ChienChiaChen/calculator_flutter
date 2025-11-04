import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/calc/calc_state.dart';
import '../../domain/calc/calculator_engine.dart';
import '../../domain/calc/operator.dart';

/// Calculator state notifier
class CalcNotifier extends StateNotifier<CalcState> {
  final CalculatorEngine _engine = CalculatorEngine();

  CalcNotifier() : super(const CalcState());

  /// Input a digit
  void inputDigit(String digit) {
    state = _engine.onDigit(state, digit);
  }

  /// Input decimal point
  void inputDecimal() {
    state = _engine.onDecimal(state);
  }

  /// Input an operator
  void inputOperator(Operator op) {
    state = _engine.onOperator(state, op);
  }

  /// Calculate result
  void calculate() {
    state = _engine.onEquals(state);
  }

  /// Apply percentage
  void percentage() {
    state = _engine.onPercent(state);
  }

  /// Toggle plus/minus
  void toggleSign() {
    state = _engine.onPlusMinus(state);
  }

  /// Backspace
  void backspace() {
    state = _engine.onBackspace(state);
  }

  /// Clear (short press clears current, long press clears all)
  void clear({bool longPress = false}) {
    state = _engine.onClear(state, longPress);
  }
}

/// Provider for calculator state
final calcProvider = StateNotifierProvider<CalcNotifier, CalcState>((ref) {
  return CalcNotifier();
});
