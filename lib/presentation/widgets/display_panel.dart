import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

///   Display panel showing calculation result and hint
///   DisplayPanel 是計算機的顯示螢幕區域，
///   負責顯示計算結果和提示文字。
///
///
///   資料流向
///
///  1. 使用者按按鈕 (例如: 按 "7")
///     ↓
///  2. Keypad 觸發 notifier.inputDigit('7')
///     ↓
///  3. CalcNotifier 更新 state.display = "7"
///     ↓
///  4. Riverpod 通知 CalculatorPage
///     ↓
///  5. CalculatorPage 重新建構 DisplayPanel
///     ↓
///  6. DisplayPanel 顯示新的 display 值 "7"
///
class DisplayPanel extends StatelessWidget {
  final String display;  // 外部傳入
  final String hint;     // 外部傳入

  //   - ✅ 不需要內部狀態
  //   - ✅ 只負責顯示，不管理邏輯
  //   - ✅ 資料來自父 widget (CalculatorPage)
  const DisplayPanel({
    super.key,
    required this.display,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calcTheme = theme.extension<CalcThemeExtension>()!;

    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.centerRight, // 容器右對齊
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,  // Column 右對齊
        mainAxisAlignment: MainAxisAlignment.end, // 文字右對齊
        mainAxisSize: MainAxisSize.min,
        children: [
          // Hint text (expression)
          if (hint.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  hint,
                  style: TextStyle(
                    fontSize: 24,
                    color: calcTheme.hintText,
                    fontWeight: FontWeight.w300,
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          // Main display
          SizedBox(
            width: double.infinity,
            child: Semantics(
              label: 'Display: $display',
              liveRegion: true,
              child: FittedBox(
                //→ 當數字很長時 (如 123456789012345)，會自動縮小字體以適應螢幕
                //自動縮放
                fit: BoxFit.scaleDown,// 數字太長時自動縮小
                alignment: Alignment.centerRight, // 保持右對齊
                child: Text(
                  display,
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    color: calcTheme.displayText,
                    fontFeatures: const [
                      FontFeature.tabularFigures(), // 數字等寬對齊
                    ],
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// 視覺範例
//
//   ┌─────────────────────────┐
//   │                         │ ← DisplayPanel (flex: 2)
//   │    123 + 456            │ ← hint (小字，上方)
//   │                         │
//   │         579             │ ← display (大字，下方)
//   │                         │
//   ├─────────────────────────┤
//   │  AC   ±    %    ÷       │
//   │  7    8    9    ×       │
//   │  4    5    6    −       │ ← Keypad (flex: 3)
//   │  1    2    3    +       │
//   │  ⌫    0    .    =       │
//   └─────────────────────────┘
//
//   ---