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
  //   class CalcState {
  //     final String display;    // "123"      ← 主要顯示
  //     final String hint;       // "123 +"    ← 提示文字
  //     final Decimal? left;     // 123.0      ← 左運算元
  //     final Decimal? right;    // null       ← 右運算元
  //     final Operator? op;      // Operator.add ← 運算符
  //     final bool error;        // false      ← 錯誤狀態
  //     final bool isInputting;  // true       ← 是否正在輸入
  //   }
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