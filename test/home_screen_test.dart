import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snack_trend_box/screens/home_screen.dart';
import 'package:snack_trend_box/utils/translations.dart';

void main() {
  testWidgets('Home categories fit on a narrow screen with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    String? selectedCategory;

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home: HomeScreen(
          onChangePage: (index, {category, search}) {
            selectedCategory = category;
          },
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    for (final width in [360.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 600));
      await tester.pump();
      expect(tester.takeException(), isNull);
      for (final category in ['healthy', 'trendy']) {
        final description = find.text(T.get('${category}_desc', 'th'));
        final card = find.ancestor(
          of: description,
          matching: find.byType(InkWell),
        );
        expect(
          tester.getRect(description).bottom,
          lessThan(tester.getRect(card).bottom),
        );
      }
    }

    final surprise = find.text('Surprise');
    await tester.ensureVisible(surprise);
    await tester.tap(surprise);
    expect(selectedCategory, 'Surprise');
  });
}
