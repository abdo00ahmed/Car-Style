import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/customer_order_card.dart';

void main() {
  final paidOrder = OrderEntity(
    id: 'order12345',
    customer: 'Customer',
    type: 'Oil change',
    totalAmount: 75,
    mechanic: 'Not Assigned',
    status: 'pending',
    email: 'customer@example.com',
    paymentStatus: 'Paid',
  );
  final unpaidOrder = OrderEntity(
    id: 'order54321',
    customer: 'Customer',
    type: 'Oil change',
    totalAmount: 75,
    mechanic: 'Not Assigned',
    status: 'pending',
    email: 'customer@example.com',
    paymentStatus: 'Pending (Cash)',
  );
  final orderWithPaidStatus = OrderEntity(
    id: 'order-paid',
    customer: 'Customer',
    type: 'Oil change',
    totalAmount: 75,
    mechanic: 'Not Assigned',
    status: 'paid',
    email: 'customer@example.com',
    paymentStatus: 'Pending',
  );

  Widget buildCard({
    required OrderEntity order,
    RefundRequestStatus refundStatus = RefundRequestStatus.none,
    VoidCallback? onRefundRequest,
  }) {
    return MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Scaffold(
        body: CustomerOrderCard(
          order: order,
          statusColor: Colors.orange,
          statusLabel: 'Pending',
          refundStatus: refundStatus,
          onTap: () {},
          onRefundRequest: onRefundRequest ?? () {},
        ),
      ),
    );
  }

  testWidgets('shows refund request only for a paid order', (tester) async {
    await tester.pumpWidget(buildCard(order: paidOrder));
    await tester.pumpAndSettle();
    expect(find.text('Refund Request'), findsOneWidget);

    await tester.pumpWidget(buildCard(order: unpaidOrder));
    await tester.pumpAndSettle();
    expect(find.text('Refund Request'), findsNothing);

    await tester.pumpWidget(buildCard(order: orderWithPaidStatus));
    await tester.pumpAndSettle();
    expect(find.text('Refund Request'), findsOneWidget);
  });

  testWidgets('submits a refund request and explains the review process', (
    tester,
  ) async {
    var requestCount = 0;
    var refundStatus = RefundRequestStatus.none;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: CustomerOrderCard(
              order: paidOrder,
              statusColor: Colors.orange,
              statusLabel: 'Pending',
              refundStatus: refundStatus,
              onTap: () {},
              onRefundRequest: () {
                requestCount++;
                setState(() {
                  refundStatus = RefundRequestStatus.processing;
                });
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Refund Request'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm refund request'), findsOneWidget);
    expect(
      find.text(
        'Would you like to submit a refund request for this order? Our '
        'administration will review your request. You may cancel this action.',
      ),
      findsOneWidget,
    );
    expect(requestCount, 0);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(requestCount, 0);
    expect(find.text('Refund Request'), findsOneWidget);

    await tester.tap(find.text('Refund Request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(requestCount, 1);
    expect(
      find.textContaining('Refund request is under review'),
      findsOneWidget,
    );
  });

  testWidgets('shows final refund outcomes on the order card', (tester) async {
    await tester.pumpWidget(
      buildCard(order: paidOrder, refundStatus: RefundRequestStatus.approved),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Refund approved'), findsOneWidget);
    expect(find.text('Refund Request'), findsNothing);

    await tester.pumpWidget(
      buildCard(order: paidOrder, refundStatus: RefundRequestStatus.rejected),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Refund request was not approved'),
      findsOneWidget,
    );
  });
}
