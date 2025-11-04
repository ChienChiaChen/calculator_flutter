import 'package:decimal/decimal.dart';
import 'calc_state.dart';
import 'operator.dart';
import 'number_formatter.dart';

/// Core calculator engine implementing the calculation logic
class CalculatorEngine {
  final NumberFormatter _formatter = NumberFormatter();

  /// Handle digit input
  CalcState onDigit(CalcState state, String digit) {
    if (state.error) {
      // Reset on new input after error
      return _resetState().copyWith(
        display: digit,
        right: () => Decimal.parse(digit),
        isInputting: true,
      );
    }

    String newInput;
    if (state.right == null || !state.isInputting) {
      // Start new number
      newInput = digit;
    } else {
      // Append to existing number
      final current = state.display;
      if (current == '0' && digit != '0') {
        newInput = digit;
      } else if (current.length >= 12) {
        // Max 12 digits
        return state;
      } else {
        newInput = current + digit;
      }
    }

    return state.copyWith(
      display: newInput,
      right: () => Decimal.parse(newInput),
      isInputting: true,
    );
  }

  /// Handle decimal point input
  CalcState onDecimal(CalcState state) {
    if (state.error) {
      return _resetState().copyWith(
        display: '0.',
        right: () => Decimal.zero,
        isInputting: true,
      );
    }

    if (!state.isInputting || state.right == null) {
      // Start new decimal number
      return state.copyWith(
        display: '0.',
        right: () => Decimal.zero,
        isInputting: true,
      );
    }

    // Check if already has decimal point
    if (state.display.contains('.')) {
      return state;
    }

    return state.copyWith(
      display: '${state.display}.',
      isInputting: true,
    );
  }

  /// Handle operator input
  CalcState onOperator(CalcState state, Operator newOp) {
    if (state.error) return state;

    Decimal leftValue;

    if (state.left == null) {
      // First operation
      leftValue = state.right ?? Decimal.zero;
    } else if (state.op != null && state.right != null && state.isInputting) {
      // Calculate previous operation
      try {
        leftValue = _compute(state.left!, state.op!, state.right!);
      } catch (e) {
        return _errorState();
      }
    } else {
      // Keep existing left value
      leftValue = state.left!;
    }

    return state.copyWith(
      display: _formatter.format(leftValue),
      hint: '${_formatter.format(leftValue)} ${newOp.symbol}',
      left: leftValue,
      right: () => null,
      op: () => newOp,
      lastOp: () => null,
      lastRight: () => null,
      isInputting: false,
    );
  }

  /// Handle equals
  CalcState onEquals(CalcState state) {
    if (state.error) return state;

    Decimal result;

    if (state.op != null && state.right != null && state.isInputting) {
      // Normal calculation: left op right
      try {
        result = _compute(state.left ?? Decimal.zero, state.op!, state.right!);
      } catch (e) {
        return _errorState();
      }

      return state.copyWith(
        display: _formatter.format(result),
        hint: '',
        left: result,
        right: () => null,
        lastOp: () => state.op,
        lastRight: () => state.right,
        op: () => null,
        isInputting: false,
      );
    } else if (state.lastOp != null && state.lastRight != null) {
      // Consecutive equals: repeat last operation
      final currentLeft = state.left ?? Decimal.zero;
      try {
        result = _compute(currentLeft, state.lastOp!, state.lastRight!);
      } catch (e) {
        return _errorState();
      }

      return state.copyWith(
        display: _formatter.format(result),
        hint: '',
        left: result,
        right: () => null,
        op: () => null,
        isInputting: false,
      );
    }

    // No operation to perform, just return current value
    final value = state.right ?? state.left ?? Decimal.zero;
    return state.copyWith(
      display: _formatter.format(value),
      hint: '',
      left: value,
      right: () => null,
      op: () => null,
      isInputting: false,
    );
  }

  /// Handle percentage
  CalcState onPercent(CalcState state) {
    if (state.error) return state;

    if (state.left != null && state.op != null && state.right != null && state.isInputting) {
      // Apply iOS-style percentage rules
      final percentValue = _applyPercent(state.left!, state.op!, state.right!);
      return state.copyWith(
        display: _formatter.format(percentValue),
        right: () => percentValue,
        isInputting: true,
      );
    } else {
      // Convert current value to percentage
      final target = state.right ?? state.left ?? Decimal.zero;
      final percentValue = (target / Decimal.fromInt(100)).toDecimal();

      if (state.right != null) {
        return state.copyWith(
          display: _formatter.format(percentValue),
          right: () => percentValue,
          isInputting: true,
        );
      } else {
        return state.copyWith(
          display: _formatter.format(percentValue),
          left: percentValue,
          isInputting: false,
        );
      }
    }
  }

  /// Handle plus/minus toggle
  CalcState onPlusMinus(CalcState state) {
    if (state.error) return state;

    if (state.right != null && state.isInputting) {
      final negated = -state.right!;
      return state.copyWith(
        display: _formatter.format(negated),
        right: () => negated,
        isInputting: true,
      );
    } else if (state.left != null) {
      final negated = -state.left!;
      return state.copyWith(
        display: _formatter.format(negated),
        left: negated,
        isInputting: false,
      );
    }

    return state;
  }

  /// Handle backspace
  CalcState onBackspace(CalcState state) {
    if (state.error || !state.isInputting || state.right == null) {
      return state;
    }

    String current = state.display;
    if (current.isEmpty || current == '0') {
      return state.copyWith(
        display: '0',
        right: () => null,
        isInputting: false,
      );
    }

    // Remove last character
    String newDisplay = current.substring(0, current.length - 1);
    if (newDisplay.isEmpty || newDisplay == '-') {
      newDisplay = '0';
    }

    // Handle case where we removed the only digit after decimal point
    if (newDisplay.endsWith('.')) {
      newDisplay = newDisplay.substring(0, newDisplay.length - 1);
    }

    return state.copyWith(
      display: newDisplay,
      right: () => Decimal.parse(newDisplay),
      isInputting: true,
    );
  }

  /// Handle clear (short press)
  CalcState onClear(CalcState state, bool longPress) {
    if (longPress || state.error) {
      // All clear
      return _resetState();
    }

    if (state.right != null && state.isInputting) {
      // Clear current input
      return state.copyWith(
        display: '0',
        right: () => null,
        isInputting: false,
      );
    } else {
      // Clear everything
      return _resetState();
    }
  }

  /// Compute operation
  Decimal _compute(Decimal left, Operator op, Decimal right) {
    try {
      switch (op) {
        case Operator.add:
          return left + right;
        case Operator.subtract:
          return left - right;
        case Operator.multiply:
          return left * right;
        case Operator.divide:
          if (right == Decimal.zero) {
            throw Exception('Division by zero');
          }
          return (left / right).toDecimal();
      }
    } catch (e) {
      throw Exception('Calculation error');
    }
  }

  /// Apply iOS-style percentage rules
  Decimal _applyPercent(Decimal left, Operator op, Decimal right) {
    switch (op) {
      case Operator.add:
      case Operator.subtract:
        // A + B% = A + (A × B / 100)
        return (left * right / Decimal.fromInt(100)).toDecimal();
      case Operator.multiply:
      case Operator.divide:
        // A × B% = A × (B / 100)
        return (right / Decimal.fromInt(100)).toDecimal();
    }
  }

  /// Create reset state
  CalcState _resetState() {
    return const CalcState(
      display: '0',
      hint: '',
      error: false,
      isInputting: false,
    );
  }

  /// Create error state
  CalcState _errorState() {
    return const CalcState(
      display: 'Error',
      hint: '',
      error: true,
      isInputting: false,
    );
  }
}
