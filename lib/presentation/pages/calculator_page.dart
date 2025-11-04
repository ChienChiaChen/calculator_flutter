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
      body: SafeArea(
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
