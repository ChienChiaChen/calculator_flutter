import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/calc/calc_notifier.dart';
import '../widgets/display_panel.dart';
import '../widgets/keypad.dart';

/// Main calculator page
class CalculatorPage extends ConsumerWidget {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calcProvider);

    return Scaffold(
      body: SafeArea(//  // 避開系統 UI (瀏海、Home Indicator)
      child: Column(
          children: [
            // Display panel (flex 2)
            Expanded(
              flex: 2,
              child: DisplayPanel(
                display: state.display,
                hint: state.hint,
              ),
            ),
            // Keypad (flex 3)
            const Expanded(
              flex: 3,
              child: Keypad(),
            ),
          ],
        ),
      ),
    );
  }
}
//  比例計算
//
//   總份數 = 2 + 3 = 5
//
//   | Widget       | flex 值 | 佔螢幕比例 | 計算方式        |
//   |--------------|---------|-------|-------------|
//   | DisplayPanel | flex: 2 | 40%   | 2 ÷ 5 = 0.4 |
//   | Keypad       | flex: 3 | 60%   | 3 ÷ 5 = 0.6 |

// ---
//  CalculatorPage 的完整運作機制
//
//   ---
//   1. 核心職責
//
//   CalculatorPage 是計算機的主頁面容器，負責：
//
//   1. 監聽狀態 (calculator_page.dart:13)
//   2. 組合 UI (顯示區 + 按鈕區)
//   3. 狀態傳遞 (將資料傳給 DisplayPanel)
//   4. 響應式更新 (狀態改變時自動重繪)
// ---
//   2. 使用 ConsumerWidget 的原因 (calculator_page.dart:8)
//
//   class CalculatorPage extends ConsumerWidget {
//     @override
//     Widget build(BuildContext context, WidgetRef ref) {
//       final state = ref.watch(calcProvider);  // ← 監聽狀態變化
//       //                ^^^^^
//       //             關鍵！使用 watch 而非 read
//
//   ref.watch() vs ref.read() 差異
//
//   | 方法          | 用途   | 行為        | 使用場景                    |
//   |-------------|------|-----------|-------------------------|
//   | ref.watch() | 監聽狀態 | 狀態改變時自動重繪 | CalculatorPage (需要響應狀態) |
//   | ref.read()  | 讀取一次 | 狀態改變時不重繪  | Keypad (只需呼叫方法)         |


// 6. 關鍵設計決策
//
//   為什麼 DisplayPanel 不直接監聽 Provider？
//
//   // ❌ 不好的設計
//   class DisplayPanel extends ConsumerWidget {
//     Widget build(BuildContext context, WidgetRef ref) {
//       final state = ref.watch(calcProvider);  // 直接監聽
//       return Text(state.display);
//     }
//   }
//
//   // ✅ 好的設計 (你的程式碼)
//   class DisplayPanel extends StatelessWidget {
//     final String display;  // 父 widget 傳入
//     final String hint;
//
//     Widget build(BuildContext context) {
//       return Text(display);
//     }
//   }
//
//   原因:
//   1. 單一職責: CalculatorPage 負責狀態，DisplayPanel 只負責顯示
//   2. 可重用性: DisplayPanel 可用於其他地方 (例如: widget 預覽)
//   3. 測試簡單: 不需要 Riverpod 環境就能測試 DisplayPanel
//   4. 清晰架構: 資料流向清楚 (Page → Panel)


//  7. 與其他 Widget 的協作
//
//   ┌─────────────────────────────────────────┐
//   │         CalculatorPage                  │  ← 監聽狀態 (ref.watch)
//   │  ┌───────────────────────────────────┐  │
//   │  │      DisplayPanel                 │  │  ← 接收資料 (StatelessWidget)
//   │  │  display: state.display           │  │
//   │  │  hint: state.hint                 │  │
//   │  └───────────────────────────────────┘  │
//   │  ┌───────────────────────────────────┐  │
//   │  │         Keypad                    │  │  ← 呼叫方法 (ref.read)
//   │  │  ┌────────┐ ┌────────┐          │  │
//   │  │  │KeyButton│ │KeyButton│ ...     │  │  ← 追蹤按下狀態
//   │  │  └────────┘ └────────┘          │  │
//   │  └───────────────────────────────────┘  │
//   └─────────────────────────────────────────┘
//               ↕
//        ┌─────────────┐
//        │ calcProvider │  ← Riverpod 狀態管理
//        └─────────────┘
//
//   ---

//  ---
//   9. 完整互動範例
//
//   場景: 計算 "5 + 3 = 8"
//
//   // 初始狀態
//   state = CalcState(display: '0', hint: '')
//
//   // 1. 按 "5"
//   Keypad → notifier.inputDigit('5')
//   state = CalcState(display: '5', hint: '')
//   CalculatorPage 重繪 → DisplayPanel 顯示 "5"
//
//   // 2. 按 "+"
//   Keypad → notifier.inputOperator(Operator.add)
//   state = CalcState(display: '5', hint: '5 +', left: 5, op: add)
//   CalculatorPage 重繪 → DisplayPanel 顯示 "5" + hint "5 +"
//
//   // 3. 按 "3"
//   Keypad → notifier.inputDigit('3')
//   state = CalcState(display: '3', hint: '5 +', left: 5, right: 3, op: add)
//   CalculatorPage 重繪 → DisplayPanel 顯示 "3" + hint "5 +"
//
//   // 4. 按 "="
//   Keypad → notifier.calculate()
//   state = CalcState(display: '8', hint: '', left: 8, op: null)
//   CalculatorPage 重繪 → DisplayPanel 顯示 "8"