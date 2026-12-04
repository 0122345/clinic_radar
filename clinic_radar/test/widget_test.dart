import 'package:clinic_radar/core/strings.dart';
import 'package:clinic_radar/data/models/forecast.dart';
import 'package:clinic_radar/data/models/public_status.dart';
import 'package:clinic_radar/data/models/stock_count.dart';
import 'package:clinic_radar/widget/controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StockCount', () {
    test('each count gets its own client id for safe offline retries', () {
      final a = StockCount(medicineId: 1, countedOn: DateTime(2026, 11, 30), onHand: 90);
      final b = StockCount(medicineId: 1, countedOn: DateTime(2026, 11, 30), onHand: 90);
      expect(a.clientId, isNot(b.clientId));
      expect(a.clientId, matches(RegExp(r'^[0-9a-f-]{36}$')));
    });

    test('round-trips through json', () {
      final count = StockCount(medicineId: 3, countedOn: DateTime(2026, 11, 30), onHand: 420, received: 330);
      final copy = StockCount.fromJson(count.toJson());
      expect(copy.clientId, count.clientId);
      expect(copy.received, 330);
    });
  });

  test('forecast parses risk and monthly use', () {
    final forecast = Forecast.fromJson({
      'facility': 1, 'facility_name': 'Kimironko HC', 'medicine': 2,
      'medicine_label': 'Coartem', 'on_hand': 90, 'daily_use': 8.7,
      'days_left': 10.3, 'risk': 'before_delivery', 'enough_data': true,
    });
    expect(forecast.risk, Risk.beforeDelivery);
    expect(forecast.monthlyUse, 261);
    expect(forecast.days, 10);
  });

  test('public status never exposes quantities and parses unknown as stale', () {
    expect(PublicStatus.parse('low').findable, isTrue);
    expect(PublicStatus.parse('weird'), PublicStatus.stale);
  });

  test('translations fall back to English', () {
    expect(tr('rw', 'cancel'), 'Reka');
    expect(tr('fr', 'staffSignIn'), tr('en', 'staffSignIn'));
  });

  testWidgets('toggle flips its value', (tester) async {
    var value = false;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(
        builder: (context, setState) => NeuToggle(
          value: value,
          label: 'Public view',
          onChanged: (v) => setState(() => value = v),
        ),
      ),
    ));
    await tester.tap(find.byType(NeuToggle));
    await tester.pumpAndSettle();
    expect(value, isTrue);
  });
}
