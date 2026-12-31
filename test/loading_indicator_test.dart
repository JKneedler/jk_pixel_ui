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

void main() {
  test('each block hops in turn, then all rest', () {
    expect([for (int f = 0; f < 8; f++) QvLoadingIndicator.raisedBlock(f)],
        [0, 1, 2, null, 0, 1, 2, null]);
  });

  testWidgets('sized on the pixel grid and keeps animating', (tester) async {
    await tester.pumpWidget(BlocProvider(
      create: (_) => ThemeCubit(persistence: _MemoryPersistence()),
      child: const MaterialApp(
        home: Scaffold(body: Center(child: QvLoadingIndicator())),
      ),
    ));
    expect(tester.getSize(find.byType(QvLoadingIndicator)),
        const Size(18 * 2, 7 * 2));
    // It repeats forever, so step frames rather than settle.
    await tester.pump(const Duration(milliseconds: 130));
    await tester.pump(const Duration(milliseconds: 130));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('takes explicit colours without a theme', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(
          child: QvLoadingIndicator(colors: QvPixelColors.silver, px: 3)),
    ));
    expect(tester.getSize(find.byType(QvLoadingIndicator)).width, 18 * 3);
    await tester.pumpWidget(const SizedBox());
  });
}
