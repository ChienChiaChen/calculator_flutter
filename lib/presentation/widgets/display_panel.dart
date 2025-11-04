import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Display panel showing calculation result and hint
class DisplayPanel extends StatelessWidget {
  final String display;
  final String hint;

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
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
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
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  display,
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    color: calcTheme.displayText,
                    fontFeatures: const [
                      FontFeature.tabularFigures(),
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
