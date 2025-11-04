import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum ButtonType {
  number,
  function,
  operator,
}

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
  bool _isPressed = false;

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

    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onPressed,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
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
