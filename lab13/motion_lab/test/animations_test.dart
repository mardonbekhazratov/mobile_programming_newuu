import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  testWidgets('ImplicitDemo box animates width between 100 and 220 then settles at 220',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midSize = tester.getSize(find.byType(AnimatedContainer));
    expect(midSize.width, greaterThan(100));
    expect(midSize.width, lessThan(220));

    await tester.pumpAndSettle();
    final finalSize = tester.getSize(find.byType(AnimatedContainer));
    expect(finalSize.width, 220);
  });

  testWidgets('ImplicitDemo AnimatedOpacity FadeTransition reaches 1.0 after tap',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('ExplicitDemo reaches 50 % at 1 second after tapping Forward',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('StaggeredDemo container settles at width 200', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final container = find.descendant(
      of: find.byType(Opacity),
      matching: find.byType(Container),
    );
    expect(tester.getSize(container).width, 200);
  });

  testWidgets('AnimatedListDemo adds Item 4 and removes it on delete',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('HeroDemo opens HeroDetail with box-0 app bar on first tile tap',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  test('RingPainter shouldRepaint compares progress values', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo pumps for 1 second and contains WavePainter',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    expect(paints.any((p) => p.painter is WavePainter), isTrue);
  });
}
