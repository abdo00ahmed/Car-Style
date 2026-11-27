import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_management_filters.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_transaction_card.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

void main() {
  OrderEntity buildOrder({String? refundStatus}) => OrderEntity(
    id: 'order-1',
    customer: 'Customer',
    type: 'Maintenance',
    totalAmount: 100,
    mechanic: 'Not Assigned',
    status: 'pending',
    refundStatus: refundStatus,
    email: 'customer@example.com',
  );

  Widget buildApp(Widget child) {
    return MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Scaffold(body: child),
    );
  }

  test('identifies active refund requests but not completed refunds', () {
    expect(
      buildOrder(refundStatus: 'requested').isRefundRequestPending,
      isTrue,
    );
    expect(
      buildOrder(refundStatus: 'Refund is Under Review').isRefundRequestPending,
      isTrue,
    );
    expect(
      buildOrder(refundStatus: 'review_required').isRefundRequestPending,
      isFalse,
    );
    expect(
      buildOrder(refundStatus: 'processing').isRefundRequestPending,
      isFalse,
    );
    expect(
      buildOrder(refundStatus: 'refunded').isRefundRequestPending,
      isFalse,
    );
    expect(buildOrder().isRefundRequestPending, isFalse);
  });

  testWidgets('refund request filter displays its count and is selectable', (
    tester,
  ) async {
    String? selectedFilter;
    await tester.pumpWidget(
      buildApp(
        OrderManagementFilters(
          filterOptions: const ['All', 'refund_requests'],
          selectedFilter: 'All',
          refundRequestCount: 2,
          onSearchChanged: (_) {},
          onFilterSelected: (filter) => selectedFilter = filter,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Refund Requests (2)'));
    expect(selectedFilter, 'refund_requests');
  });

  testWidgets('transaction card marks a pending refund request', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        OrderTransactionCard(
          order: buildOrder(refundStatus: 'requested'),
          onTap: () {},
          onAcceptRefund: () {},
          onDeclineRefund: () {},
          isRefundDecisionLoading: false,
          areRefundDecisionsDisabled: false,
          isDecliningRefund: false,
          getStatusColor: (_) => Colors.orange,
          getPaymentStatusColor: (_) => Colors.green,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Refund request under review'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });

  testWidgets('refund decision buttons are hidden when no request is pending', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        OrderTransactionCard(
          order: buildOrder(refundStatus: 'declined'),
          onTap: () {},
          onAcceptRefund: () {},
          onDeclineRefund: () {},
          isRefundDecisionLoading: false,
          areRefundDecisionsDisabled: false,
          isDecliningRefund: false,
          getStatusColor: (_) => Colors.orange,
          getPaymentStatusColor: (_) => Colors.green,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accept'), findsNothing);
    expect(find.text('Decline'), findsNothing);
  });
}
