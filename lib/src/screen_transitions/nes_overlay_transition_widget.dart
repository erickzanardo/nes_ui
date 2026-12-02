import 'package:flutter/material.dart';
import 'package:nes_ui/nes_ui.dart';

/// {@template nes_overlay_transition_widget}
/// Base widget for all of the Nes UI transition animation.
///
/// It splits the progress of the animation into steps, in order
/// to make it easy to compose the animation.
///
/// {@endtemplate}
abstract class NesOverlayTransitionWidget extends StatelessWidget {
  /// {@macro nes_overlay_transition_widget}
  const NesOverlayTransitionWidget({
    required this.animation,
    required this.child,
    super.key,
  });

  /// Animation.
  final Animation<double> animation;

  /// Child.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final nesTheme = context.nesThemeExtension<NesTheme>();
    final value = animation.value;
    final isCompleted = value == 1;

    // The child must keep the same position in the tree for the whole
    // animation, including after it completes. Otherwise its element (and
    // any state below it) is discarded and recreated when the transition
    // ends.
    return MouseRegion(
      cursor: isCompleted
          ? MouseCursor.defer
          : nesTheme.screenTransitionCursor ?? nesTheme.basicCursor,
      child: Stack(
        children: [
          if (value >= .5)
            Positioned.fill(
              key: const ValueKey('nes_transition_child'),
              child: child,
            ),
          if (!isCompleted)
            Positioned.fill(
              key: const ValueKey('nes_transition_overlay'),
              child: buildOverlay(
                context,
                value <= .5 ? value * 2 : (1 - value) * 2,
              ),
            ),
        ],
      ),
    );
  }

  /// Returns the widget that will be rendered on top of the screen/child.
  Widget buildOverlay(BuildContext context, double value);
}
