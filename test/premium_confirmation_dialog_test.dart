import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/widgets/premium_confirmation_dialog.dart';

void main() {
  Widget buildTestApp(ValueChanged<bool> onResult) {
    return MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await showPremiumConfirmationDialog(
                context: context,
                title: 'Confirm action',
                message: 'Continue with this action?',
                confirmLabel: 'Continue',
                cancelLabel: 'Cancel',
                icon: Icons.info_outline,
              );
              onResult(result);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }

  testWidgets('returns false when the user cancels', (tester) async {
    bool? result;
    await tester.pumpWidget(buildTestApp((value) => result = value));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm action'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('returns true when the user confirms', (tester) async {
    bool? result;
    await tester.pumpWidget(buildTestApp((value) => result = value));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('refund confirmation shows translated text in premium dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPremiumConfirmationDialog(
                context: context,
                title: context.localizedText(
                  english: 'Issue this refund?',
                  arabic: 'تنفيذ عملية الاسترداد؟',
                ),
                message: context.localizedText(
                  english:
                      'A refund will be sent to the original payment method.',
                  arabic: 'سيتم رد المبلغ إلى وسيلة الدفع الأصلية.',
                ),
                confirmLabel: context.localizedText(
                  english: 'Issue refund',
                  arabic: 'تنفيذ الاسترداد',
                ),
                cancelLabel: context.tr('cancel'),
                icon: Icons.currency_exchange,
                accentColor: Colors.green,
              ),
              child: const Text('Open refund confirmation'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open refund confirmation'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Issue this refund?'), findsOneWidget);
    expect(
      find.text('A refund will be sent to the original payment method.'),
      findsOneWidget,
    );
    expect(find.text('Issue refund'), findsOneWidget);
    expect(find.text('accept_refund_title'), findsNothing);
    expect(find.text('accept_refund_confirmation'), findsNothing);
    expect(find.text('accept_refund'), findsNothing);
  });

  testWidgets('refund decline confirmation shows translated text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPremiumConfirmationDialog(
                context: context,
                title: context.localizedText(
                  english: 'Decline refund request?',
                  arabic: 'رفض طلب الاسترداد؟',
                ),
                message: context.localizedText(
                  english:
                      'The customer will see that this request was declined.',
                  arabic: 'سيتمكن العميل من رؤية أن الطلب قد رُفض.',
                ),
                confirmLabel: context.localizedText(
                  english: 'Decline request',
                  arabic: 'رفض الطلب',
                ),
                cancelLabel: context.tr('cancel'),
                icon: Icons.block_outlined,
                accentColor: Colors.red,
              ),
              child: const Text('Open decline confirmation'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open decline confirmation'));
    await tester.pumpAndSettle();

    expect(find.text('Decline refund request?'), findsOneWidget);
    expect(
      find.text('The customer will see that this request was declined.'),
      findsOneWidget,
    );
    expect(find.text('Decline request'), findsOneWidget);
    expect(find.text('decline_refund_title'), findsNothing);
    expect(find.text('decline_refund_confirmation'), findsNothing);
    expect(find.text('decline_refund'), findsNothing);
  });

  testWidgets('refund confirmation shows Arabic copy for Arabic locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPremiumConfirmationDialog(
                context: context,
                title: context.localizedText(
                  english: 'Issue this refund?',
                  arabic: 'تنفيذ عملية الاسترداد؟',
                ),
                message: context.localizedText(
                  english: 'A refund will be issued.',
                  arabic: 'سيتم تنفيذ عملية الاسترداد.',
                ),
                confirmLabel: context.localizedText(
                  english: 'Issue refund',
                  arabic: 'تنفيذ الاسترداد',
                ),
                cancelLabel: context.tr('cancel'),
                icon: Icons.currency_exchange,
              ),
              child: const Text('Open Arabic refund confirmation'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Arabic refund confirmation'));
    await tester.pumpAndSettle();

    expect(find.text('تنفيذ عملية الاسترداد؟'), findsOneWidget);
    expect(find.text('سيتم تنفيذ عملية الاسترداد.'), findsOneWidget);
    expect(find.text('تنفيذ الاسترداد'), findsOneWidget);
  });
}
