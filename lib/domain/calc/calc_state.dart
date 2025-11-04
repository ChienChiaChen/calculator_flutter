import 'package:decimal/decimal.dart';
import 'operator.dart';

/// Calculator state model
class CalcState {
  final String display;       // Main display string (formatted)
  final String hint;          // Secondary display (e.g., "12 ×")
  final Decimal? left;        // Left operand
  final Decimal? right;       // Right operand (being input)
  final Operator? op;         // Current operator
  final Decimal? lastRight;   // Right operand for repeated =
  final Operator? lastOp;     // Operator for repeated =
  final bool error;           // Error state (like division by 0)
  final bool isInputting;     // Whether currently inputting a number

  const CalcState({
    this.display = '0',
    this.hint = '',
    this.left,
    this.right,
    this.op,
    this.lastRight,
    this.lastOp,
    this.error = false,
    this.isInputting = false,
  });

  CalcState copyWith({
    String? display,
    String? hint,
    Decimal? left,
    Decimal? Function()? right,
    Operator? Function()? op,
    Decimal? Function()? lastRight,
    Operator? Function()? lastOp,
    bool? error,
    bool? isInputting,
  }) {
    return CalcState(
      display: display ?? this.display,
      hint: hint ?? this.hint,
      left: left ?? this.left,
      right: right != null ? right() : this.right,
      op: op != null ? op() : this.op,
      lastRight: lastRight != null ? lastRight() : this.lastRight,
      lastOp: lastOp != null ? lastOp() : this.lastOp,
      error: error ?? this.error,
      isInputting: isInputting ?? this.isInputting,
    );
  }

  /// Get the current value being displayed as Decimal
  Decimal get currentValue {
    if (error) return Decimal.zero;
    if (right != null) return right!;
    if (left != null) return left!;
    return Decimal.zero;
  }

  @override
  String toString() {
    return 'CalcState(display: $display, hint: $hint, left: $left, right: $right, '
        'op: $op, lastRight: $lastRight, lastOp: $lastOp, error: $error)';
  }
}