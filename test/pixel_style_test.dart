import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jk_pixel_ui/jk_pixel_ui.dart';

class _MemoryPersistence implements ThemePersistence {
  @override
  Future<String?> loadThemeId() async => null;
  @override
  Future<void> saveThemeId(String themeId) async {}
}

Widget _host({required QvPixelStyle? style, required Widget child}) {
  return BlocProvider(
    create: (_) => ThemeCubit(persistence: _MemoryPersistence()),
    child: MaterialApp(
      home: Scaffold(
        body: QvPixelStyleScope(
          style: style,
          child: Center(child: child),
        ),
      ),
    ),
  );
}

// Every converted widget, squeezed to an exact size.
List<Widget> _widgetsAt(Size size) {
  Widget box(Widget child) => SizedBox.fromSize(size: size, child: child);
  return [
    box(QvButton(onTap: () {}, child: const SizedBox.shrink())),
    box(const QvButton(
        darkened: true,
        buttonColor: ButtonColor.fireRed,
        child: SizedBox.shrink())),
    box(const QvCardBorder(
      rarityColors: QvPixelColors.rarityRare,
      padding: EdgeInsets.zero,
      bgColor: Colors.black,
      child: SizedBox.shrink(),
    )),
    box(const QvCardBorder(
      type: QvCardBorderType.primary,
      padding: EdgeInsets.zero,
      child: SizedBox.shrink(),
    )),
    box(const QvInsetBackground(
        padding: EdgeInsets.zero, child: SizedBox.shrink())),
    box(QvBar(
      currentValue: 1,
      maxValue: 160,
      height: size.height,
      child: const SizedBox.shrink(),
    )),
    box(QvBar(
      currentValue: 160,
      maxValue: 160,
      height: size.height,
      resource: const QvBarResource(assetPrefix: 'custom'),
      child: const SizedBox.shrink(),
    )),
    QvCheckBox(width: size.width, height: size.height, isChecked: true),
    QvCheckBox(width: size.width, height: size.height, isChecked: false),
  ];
}

void main() {
  test('corner rows step inward like a quarter circle', () {
    expect(QvPixelBoxPainter.cornerInsets(0), isEmpty);
    expect(QvPixelBoxPainter.cornerInsets(4), [2, 1]);
    expect(QvPixelBoxPainter.cornerInsets(5), [3, 1, 1]);
    expect(QvPixelBoxPainter.cornerInsets(6), [4, 2, 1, 1]);
  });

  test('style lookup falls back to classic (null)', () {
    expect(qvPixelStyleById(null), isNull);
    expect(qvPixelStyleById('no-such-style'), isNull);
    expect(qvPixelStyleById('soft-bubble')?.displayName, 'Soft Bubble');
  });

  const sizes = [
    Size(1, 1),
    Size(4, 4),
    Size(10, 37),
    Size(37, 10),
    Size(101, 23),
    Size(300, 61),
  ];

  for (final style in QV_PIXEL_STYLES) {
    testWidgets('${style.displayName} paints at awkward sizes', (tester) async {
      for (final size in sizes) {
        for (final widget in _widgetsAt(size)) {
          await tester.pumpWidget(_host(style: style, child: widget));
          expect(tester.takeException(), isNull,
              reason: '${widget.runtimeType} at $size');
        }
      }
    });
  }

  testWidgets('a pressed button paints', (tester) async {
    for (final style in QV_PIXEL_STYLES) {
      await tester.pumpWidget(_host(
        style: style,
        child: QvButton(
          width: 120,
          height: 48,
          onTap: () {},
          child: const SizedBox.shrink(),
        ),
      ));
      final gesture =
          await tester.startGesture(tester.getCenter(find.byType(QvButton)));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
    }
  });

  testWidgets('sheet backgrounds and glyphs paint', (tester) async {
    for (final type in QvBackgroundType.values) {
      await tester.pumpWidget(_host(
        style: QV_PIXEL_STYLES.first,
        child: QvBackground(
          type: type,
          width: 200,
          height: 9,
          child: const SizedBox.shrink(),
        ),
      ));
      expect(tester.takeException(), isNull, reason: '$type');
    }
    for (final type in QvPixelGlyphType.values) {
      await tester.pumpWidget(_host(
        style: QV_PIXEL_STYLES.first,
        child:
            QvPixelGlyph(type: type, size: 18, color: const Color(0xFFFFFFFF)),
      ));
      expect(tester.takeException(), isNull, reason: '$type');
    }
  });

  testWidgets('no style in scope keeps the classic texture', (tester) async {
    Finder painted() => find.descendant(
        of: find.byType(QvButton), matching: find.byType(QvPixelBox));

    await tester.pumpWidget(_host(
      style: null,
      child: QvButton(
          width: 120, height: 48, onTap: () {}, child: const SizedBox.shrink()),
    ));
    expect(painted(), findsNothing);

    await tester.pumpWidget(_host(
      style: QV_PIXEL_STYLES.first,
      child: QvButton(
          width: 120, height: 48, onTap: () {}, child: const SizedBox.shrink()),
    ));
    expect(painted(), findsOneWidget);
  });

  testWidgets('week-only calendar shows the selected week and steps by it',
      (tester) async {
    final steps = <int>[];
    await tester.pumpWidget(_host(
      style: QV_PIXEL_STYLES.first,
      child: SizedBox(
        width: 360,
        child: QvMonthCalendar(
          displayedMonth: DateTime(2026, 12, 1),
          // A Friday; its week runs Sun 13 to Sat 19.
          selectedDate: DateTime(2026, 12, 18),
          weekOnly: true,
          cellAspectRatio: 1.25,
          onHeaderTap: () {},
          onMonthChanged: steps.add,
          onDateSelected: (_) {},
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('13'), findsOneWidget);
    expect(find.text('19'), findsOneWidget);
    expect(find.text('12'), findsNothing);
    expect(find.text('20'), findsNothing);
    await tester.tap(find.byType(QvButton).first);
    expect(steps, [-1]);
  });

  testWidgets('bubble confirmation is a sheet with both actions',
      (tester) async {
    var confirmed = false;
    late BuildContext scoped;
    await tester.pumpWidget(_host(
      style: QV_PIXEL_STYLES.first,
      child: Builder(builder: (context) {
        scoped = context;
        return const SizedBox.shrink();
      }),
    ));
    QvConfirmationModal.showModal(
      scoped,
      title: 'Delete task',
      description: 'This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
      onConfirm: () async => confirmed = true,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });
}
