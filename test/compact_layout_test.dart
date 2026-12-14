import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snack_trend_box/screens/qr_scanner_screen.dart';
import 'package:snack_trend_box/screens/shop_screen.dart';
import 'package:snack_trend_box/utils/translations.dart';

void main() {
  testWidgets('Scanner and result fit in a short landscape viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(568, 280));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: QRScannerScreen()));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(T.get('scan_result_title', 'th')), findsOneWidget);
    expect(tester.takeException(), isNull);

    final close = find.text(T.get('close_btn', 'th'));
    await tester.ensureVisible(close);
    await tester.tap(close);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(close, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shop search fits when the keyboard leaves little space', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    tester.view.viewInsets = const FakeViewPadding(bottom: 350);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: ShopScreen(
          onSubscribe: (plan, price) {},
          onAddToCart: (product, price, quantity) {},
          categoryFilter: 'All',
          searchQuery: '',
        ),
      ),
    );
    final search = find.byType(TextField);
    expect(tester.takeException(), isNull);
    await tester.enterText(search, 'zzzz');
    await tester.pump();
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pump();
    expect(find.text(T.get('no_products', 'th')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
