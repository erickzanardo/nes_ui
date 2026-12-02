// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nes_ui/nes_ui.dart';

class _MockAnimation<T> extends Mock implements Animation<T> {}

class _StatefulChild extends StatefulWidget {
  const _StatefulChild();

  static int createdStates = 0;

  @override
  State<_StatefulChild> createState() => _StatefulChildState();
}

class _StatefulChildState extends State<_StatefulChild> {
  @override
  void initState() {
    super.initState();
    _StatefulChild.createdStates++;
  }

  @override
  Widget build(BuildContext context) => Text('Child');
}

void main() {
  group('NesOverlayTransitionWidget', () {
    late Animation<double> animation;

    setUp(() {
      animation = _MockAnimation();
      _StatefulChild.createdStates = 0;
    });

    Future<void> pumpAt(WidgetTester tester, double value) {
      when(() => animation.value).thenReturn(value);
      return tester.pumpWidget(
        MaterialApp(
          theme: flutterNesTheme(),
          home: NesVerticalGridTransition(
            animation: animation,
            child: const _StatefulChild(),
          ),
        ),
      );
    }

    testWidgets('keeps the child state when the animation completes',
        (tester) async {
      await pumpAt(tester, .6);
      await pumpAt(tester, .9);
      await pumpAt(tester, 1);

      expect(find.text('Child'), findsOneWidget);
      expect(_StatefulChild.createdStates, equals(1));
    });

    testWidgets('keeps the child state when the animation reverses',
        (tester) async {
      await pumpAt(tester, 1);
      await pumpAt(tester, .8);
      await pumpAt(tester, .5);

      expect(find.text('Child'), findsOneWidget);
      expect(_StatefulChild.createdStates, equals(1));
    });

    testWidgets('does not render the overlay once completed', (tester) async {
      await pumpAt(tester, 1);

      expect(
        find.descendant(
          of: find.byType(NesVerticalGridTransition),
          matching: find.byType(ColoredBox),
        ),
        findsNothing,
      );
    });
  });
}
