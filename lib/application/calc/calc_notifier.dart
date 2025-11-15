import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/calc/calc_state.dart';
import '../../domain/calc/calculator_engine.dart';
import '../../domain/calc/operator.dart';

/// 計算機狀態管理器
///
/// CalcNotifier 是應用層的狀態管理類，負責：
/// 1. 接收來自 UI 層的使用者操作
/// 2. 將操作委派給領域層的 CalculatorEngine 處理
/// 3. 更新和發布新的狀態給 UI 層
///
/// 這是 Clean Architecture 中的 Application Layer，
/// 作為 UI（Presentation）與業務邏輯（Domain）之間的橋樑
class CalcNotifier extends StateNotifier<CalcState> {
  /// 計算機引擎實例
  ///
  /// 使用 final 確保引擎實例不會被替換
  /// 所有的計算邏輯都委派給這個引擎處理
  final CalculatorEngine _engine = CalculatorEngine();

  /// 建構子：初始化計算機狀態
  ///
  /// 呼叫父類 StateNotifier 的建構子，
  /// 傳入初始狀態（空白的計算機畫面，顯示 "0"）
  CalcNotifier() : super(const CalcState());

  /// 輸入數字
  ///
  /// 當使用者按下數字鍵（0-9）時呼叫
  /// [digit] 要輸入的數字字串
  ///
  /// 範例：使用者按 "7" → inputDigit("7")
  void inputDigit(String digit) {
    state = _engine.onDigit(state, digit);
  }

  /// 輸入小數點
  ///
  /// 當使用者按下小數點鍵時呼叫
  /// 會在當前數字中加入小數點（如果尚未有小數點的話）
  ///
  /// 範例：輸入 "3" → "." → 顯示 "3."
  void inputDecimal() {
    state = _engine.onDecimal(state);
  }

  /// 輸入運算子
  ///
  /// 當使用者按下運算子鍵（+、-、×、÷）時呼叫
  /// [op] 要執行的運算子類型
  ///
  /// 範例：輸入 "5" → "+" → 準備加法運算
  void inputOperator(Operator op) {
    state = _engine.onOperator(state, op);
  }

  /// 計算結果
  ///
  /// 當使用者按下等號鍵時呼叫
  /// 執行先前設定的運算並顯示結果
  ///
  /// 範例：輸入 "5" → "+" → "3" → "=" → 顯示 "8"
  void calculate() {
    state = _engine.onEquals(state);
  }

  /// 套用百分比
  ///
  /// 當使用者按下百分比鍵時呼叫
  /// 將當前數字除以 100
  ///
  /// 範例：輸入 "50" → "%" → 顯示 "0.5"
  void percentage() {
    state = _engine.onPercent(state);
  }

  /// 切換正負號
  ///
  /// 當使用者按下 +/- 鍵時呼叫
  /// 將當前數字的符號反轉（正變負，負變正）
  ///
  /// 範例：顯示 "5" → "+/-" → 顯示 "-5"
  void toggleSign() {
    state = _engine.onPlusMinus(state);
  }

  /// 退格（刪除最後一個字元）
  ///
  /// 當使用者按下退格鍵時呼叫
  /// 刪除當前輸入的最後一個數字
  ///
  /// 範例：顯示 "123" → backspace → 顯示 "12"
  void backspace() {
    state = _engine.onBackspace(state);
  }

  /// 清除功能
  ///
  /// [longPress] 是否為長按操作
  /// - 短按（longPress = false）：清除當前輸入，保留之前的運算
  /// - 長按（longPress = true）：完全重置計算機，清除所有狀態
  ///
  /// 範例：
  /// - 短按 AC：輸入錯誤時只清除當前數字
  /// - 長按 AC：重新開始，清除所有計算
  void clear({bool longPress = false}) {
    state = _engine.onClear(state, longPress);
  }
}

/// 計算機狀態的全域 Provider
///
/// 這是 Riverpod 的 StateNotifierProvider，用於：
/// 1. 在整個應用程式中提供單一的 CalcNotifier 實例
/// 2. 讓任何 Widget 都能透過 ref.watch(calcProvider) 監聽狀態變化
/// 3. 讓任何 Widget 都能透過 ref.read(calcProvider.notifier) 呼叫方法
///
/// 使用方式：
/// ```dart
/// // 在 Widget 中監聽狀態
/// final state = ref.watch(calcProvider);
///
/// // 在 Widget 中呼叫方法
/// ref.read(calcProvider.notifier).inputDigit("5");
/// ```
final calcProvider = StateNotifierProvider<CalcNotifier, CalcState>((ref) {
  return CalcNotifier();
});
