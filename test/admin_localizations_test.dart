import 'package:fashion_business_app/admin/web/theme/admin_localizations.dart';
import 'package:flutter/material.dart';
import 'package:fashion_business_app/features/shop/models/shipping_route_helper.dart';
import 'package:fashion_business_app/utils/constants/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('portal UI dictionary has complete English copy', () {
    expect(adminEnglish.length, greaterThan(650));
    for (final entry in adminEnglish.entries) {
      expect(adminTranslate(entry.key, language: 'en'), entry.value);
      expect(RegExp('[À-ỹĐđ]').hasMatch(entry.value), isFalse, reason: entry.key);
    }
  });

  test('dynamic labels translate without changing quantities or amounts', () {
    expect(adminTranslate('Đơn hàng (27)', language: 'en'), 'Orders (27)');
    expect(adminTranslate('Tồn kho: 230 đôi', language: 'en'), 'Stock: 230 pairs');
    expect(adminTranslate('VELORA AeroPulse R1', language: 'en'), 'VELORA AeroPulse R1');
    expect(adminTranslate('2.477.952 ₫', language: 'en'), '2.477.952 ₫');
    expect(
        adminTranslate('Đã duyệt • Shipper đang lấy hàng', language: 'en'), 'Courier collection');
  });

  testWidgets('locale change updates labels and preserves customer content', (tester) async {
    var language = 'vi';
    late StateSetter change;
    await tester.pumpWidget(MaterialApp(home: StatefulBuilder(builder: (context, setState) {
      change = setState;
      return Localizations.override(
          context: context,
          locale: Locale(language),
          child: const Column(
              children: [AdminText('Nhập kho'), AdminText('Nhập kho', verbatim: true)]));
    })));
    expect(find.text('Nhập kho'), findsNWidgets(2));
    change(() => language = 'en');
    await tester.pumpAndSettle();
    expect(find.text('Add stock'), findsOneWidget);
    expect(find.text('Nhập kho'), findsOneWidget);
  });
  testWidgets('shipping labels support portal English without changing the default map',
      (tester) async {
    for (final english in [false, true]) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SingleChildScrollView(
        child: VeloraOrderTrackingMap(
            status: OrderStatus.received,
            address: null,
            orderDate: DateTime(2026, 11, 27),
            deliveryDate: DateTime(2026, 11, 30),
            onAutoSetDeliveryDate: (_) {},
            translate: english ? (text) => adminTranslate(text, language: 'en') : null),
      ))));
      await tester.pumpAndSettle();
      expect(
          find.textContaining(english ? 'Dispatch warehouse:' : 'Kho xuất phát:'), findsOneWidget);
      expect(find.textContaining(english ? 'Set automatically' : 'Set tự động'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
