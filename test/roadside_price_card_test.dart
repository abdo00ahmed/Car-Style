import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_price_card.dart';

void main() {
  testWidgets('long estimate text fits a narrow roadside price card', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 345,
              child: const RoadsidePriceCard(
                title: 'Estimated price',
                amount: 'Provided after pricing is configured',
                subtitle:
                    'The estimate will appear before the request is submitted.',
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
