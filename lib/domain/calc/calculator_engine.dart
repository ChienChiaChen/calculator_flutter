import 'package:decimal/decimal.dart';
import 'calc_state.dart';
import 'operator.dart';
import 'number_formatter.dart';

/// 核心計算器引擎，實作所有計算邏輯
/// Core calculator engine implementing the calculation logic
class CalculatorEngine {
  final NumberFormatter _formatter = NumberFormatter();

  /// 處理數字輸入 (0-9)
  /// Handle digit input
  CalcState onDigit(CalcState state, String digit) {
    // 如果處於錯誤狀態，清除錯誤並開始新輸入
    if (state.error) {
      // Reset on new input after error
      return _resetState().copyWith(
        display: digit,
        right: () => Decimal.parse(digit),
        isInputting: true,
      );
    }

    String newInput;
    // 如果沒有右運算元或未在輸入狀態，開始新數字
    if (state.right == null || !state.isInputting) {
      // Start new number
      newInput = digit;
    } else {
      // 附加到現有數字
      // Append to existing number
      final current = state.display;
      if (current == '0' && digit != '0') {
        // 如果當前是 "0" 且輸入非 0，直接替換
        newInput = digit;
      } else if (current.length >= 12) {
        // 最多 12 位數字
        // Max 12 digits
        return state;
      } else {
        // 附加數字
        newInput = current + digit;
      }
    }

    return state.copyWith(
      display: newInput,
      right: () => Decimal.parse(newInput),
      isInputting: true,
    );
  }

  /// 處理小數點輸入
  /// Handle decimal point input
  CalcState onDecimal(CalcState state) {
    // 如果處於錯誤狀態，清除錯誤並開始新的小數輸入
    if (state.error) {
      return _resetState().copyWith(
        display: '0.',
        right: () => Decimal.zero,
        isInputting: true,
      );
    }

    // 如果未在輸入狀態或沒有右運算元，開始新的小數
    if (!state.isInputting || state.right == null) {
      // Start new decimal number
      return state.copyWith(
        display: '0.',
        right: () => Decimal.zero,
        isInputting: true,
      );
    }

    // 檢查是否已經有小數點
    // Check if already has decimal point
    if (state.display.contains('.')) {
      return state;
    }

    // 在當前數字後加上小數點
    return state.copyWith(
      display: '${state.display}.',
      isInputting: true,
    );
  }


  /// 處理運算符輸入 (+, -, ×, ÷)
  /// Handle operator input
  CalcState onOperator(CalcState state, Operator newOp) {
    // 如果處於錯誤狀態，忽略運算符輸入
    if (state.error) return state;

    Decimal leftValue;

    if (state.left == null) {
      // 第一次運算：將當前值作為左運算元
      // First operation
      leftValue = state.right ?? Decimal.zero;
    } else if (state.op != null && state.right != null && state.isInputting) {
      // 連續運算：先計算前一個運算 (例如: 5 + 3 [按下 ×] → 先計算 5+3=8)
      // Calculate previous operation
      try {
        leftValue = _compute(state.left!, state.op!, state.right!);
      } catch (e) {
        return _errorState();
      }
    } else {
      // 保持現有的左運算元 (例如: 5 + [按下 ×] → 左運算元仍是 5)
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

  /// 處理等號 (=)
  /// Handle equals
  CalcState onEquals(CalcState state) {
    // 如果處於錯誤狀態，忽略等號輸入
    if (state.error) return state;

    Decimal result;

    if (state.op != null && state.right != null && state.isInputting) {
      // 正常計算：left op right (例如: 5 + 3 = 8)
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
        lastOp: () => state.op,      // 儲存運算符供連續等號使用
        lastRight: () => state.right, // 儲存右運算元供連續等號使用
        op: () => null,
        isInputting: false,
      );
    } else if (state.lastOp != null && state.lastRight != null) {
      // 連續等號：重複最後一次運算 (例如: 5 + 3 = 8 [再按 =] → 8 + 3 = 11)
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

    // 沒有運算可執行，直接返回當前值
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

  /// 處理百分比 (%)
  /// Handle percentage
  CalcState onPercent(CalcState state) {
    if (state.error) return state;

    if (state.left != null && state.op != null && state.right != null && state.isInputting) {
      // 套用 iOS 風格的百分比規則
      // Apply iOS-style percentage rules
      final percentValue = _applyPercent(state.left!, state.op!, state.right!);
      return state.copyWith(
        display: _formatter.format(percentValue),
        right: () => percentValue,
        isInputting: true,
      );
    } else {
      // 將當前值轉換為百分比 (除以 100)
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

  /// 處理正負號切換 (±)
  /// Handle plus/minus toggle
  CalcState onPlusMinus(CalcState state) {
    if (state.error) return state;

    if (state.right != null && state.isInputting) {
      // 如果正在輸入右運算元，切換其正負號
      final negated = -state.right!;
      return state.copyWith(
        display: _formatter.format(negated),
        right: () => negated,
        isInputting: true,
      );
    } else if (state.left != null) {
      // 否則切換左運算元的正負號
      final negated = -state.left!;
      return state.copyWith(
        display: _formatter.format(negated),
        left: negated,
        isInputting: false,
      );
    }

    return state;
  }

  /// 處理退格 (⌫)
  /// Handle backspace
  CalcState onBackspace(CalcState state) {
    // 只有在正在輸入狀態且有右運算元時才能退格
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

    // 移除最後一個字元
    // Remove last character
    String newDisplay = current.substring(0, current.length - 1);
    if (newDisplay.isEmpty || newDisplay == '-') {
      newDisplay = '0';
    }

    // 處理移除小數點後唯一數字的情況 (例如: "5." → "5")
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

  /// 處理清除 (AC/C)
  /// Handle clear (short press: C, long press: AC)
  CalcState onClear(CalcState state, bool longPress) {
    if (longPress || state.error) {
      // 長按或錯誤狀態：全部清除 (AC)
      // All clear
      return _resetState();
    }

    if (state.right != null && state.isInputting) {
      // 短按且正在輸入：清除當前輸入 (C)
      // Clear current input
      return state.copyWith(
        display: '0',
        right: () => null,
        isInputting: false,
      );
    } else {
      // 否則：全部清除 (AC)
      // Clear everything
      return _resetState();
    }
  }

  /// 執行運算 (私有方法)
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

  /// 套用 iOS 風格的百分比規則 (私有方法)
  /// Apply iOS-style percentage rules
  ///
  /// 規則：
  /// - 加法/減法：A + B% = A + (A × B / 100)
  ///   例如：100 + 50% = 100 + 50 = 150
  /// - 乘法/除法：A × B% = A × (B / 100)
  ///   例如：100 × 50% = 100 × 0.5 = 50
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

  /// 建立重置狀態 (私有方法)
  /// Create reset state
  CalcState _resetState() {
    return const CalcState(
      display: '0',
      hint: '',
      error: false,
      isInputting: false,
    );
  }

  /// 建立錯誤狀態 (私有方法)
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
