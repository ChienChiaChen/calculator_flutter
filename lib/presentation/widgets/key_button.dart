import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum ButtonType {
  number,
  function,
  operator,
}
//   // StatelessWidget - 只負責佈局，不管理狀態
//   class Display extends StatelessWidget {
//     final String text;  // 外部傳入
//     Widget build(context) => Text(text);
//   }
//
//   // StatefulWidget - 需要追蹤按下狀態
//   class KeyButton extends StatefulWidget {
//     bool _isPressed;  // 內部管理
//     // ...需要 setState()
//   }
//
//   // ConsumerWidget - 需要存取 Riverpod Provider
//   class Keypad extends ConsumerWidget {
//     Widget build(context, ref) {
//       final notifier = ref.read(calcProvider.notifier);
//       // ...
//     }
//   }

/// Calculator button widget
class KeyButton extends StatefulWidget {
  final String label;
  final String? semanticLabel;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final ButtonType type;
  final bool isWide;

  const KeyButton({
    super.key,
    required this.label,
    this.semanticLabel,
    required this.onPressed,
    this.onLongPress,
    this.type = ButtonType.number,
    this.isWide = false,
  });

  @override
  State<KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<KeyButton> {
  bool _isPressed = false; // ← 這是內部狀態，會隨著使用者互動改變

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calcTheme = theme.extension<CalcThemeExtension>()!;

    // Determine button colors
    Color backgroundColor;
    Color textColor;

    switch (widget.type) {
      case ButtonType.number:
        backgroundColor = calcTheme.numberButton;
        textColor = calcTheme.buttonText;
        break;
      case ButtonType.function:
        backgroundColor = calcTheme.functionButton;
        textColor = calcTheme.buttonText;
        break;
      case ButtonType.operator:
        backgroundColor = calcTheme.operatorButton;
        textColor = calcTheme.operatorText;
        break;
    }

    //
    //  為什麼 KeyButton 需要 StatefulWidget？
    //    核心原因：需要追蹤按鈕按下狀態

    //   完整互動流程
    //
    //   1. 使用者手指按下按鈕
    //      ↓
    //   2. onTapDown 觸發 → setState(() => _isPressed = true)
    //      ↓
    //   3. Widget 重新渲染，scale 變成 0.95 (按鈕縮小)
    //      ↓
    //   4. 使用者手指離開按鈕
    //      ↓
    //   5. onTapUp 觸發 → setState(() => _isPressed = false)
    //      ↓
    //   6. Widget 重新渲染，scale 變回 1.0 (按鈕恢復原大小)

    //   ---
    //   StatefulWidget vs StatelessWidget 選擇原則
    //
    //   使用 StatefulWidget 當：
    //
    //   - ✅ Widget 需要追蹤內部狀態 (如按鈕按下狀態、動畫狀態)
    //   - ✅ 需要 setState() 來觸發 UI 更新
    //   - ✅ 需要生命週期方法 (initState, dispose)
    //
    //   使用 StatelessWidget 當：
    //
    //   - ✅ Widget 只依賴外部傳入的參數
    //   - ✅ 不需要追蹤任何內部狀態
    //   - ✅ 純粹的展示型 widget



    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      button: true,
      child: GestureDetector(
        // 狀態如何運作
        onTapDown: (_) => setState(() => _isPressed = true), //按下按鈕時_isPressed = true 呼叫 setState 觸發重新渲染
        onTapUp: (_) => setState(() => _isPressed = false), //釋放按鈕時
        onTapCancel: () => setState(() => _isPressed = false),//釋放按鈕時
        onTap: widget.onPressed,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0, // 根據狀態改變視覺效果
          duration: const Duration(milliseconds: 100),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: widget.isWide ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: widget.isWide ? BorderRadius.circular(40) : null,
            ),
            alignment: Alignment.center,
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: 32,
                fontWeight: widget.type == ButtonType.function
                    ? FontWeight.w400
                    : FontWeight.w300,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
