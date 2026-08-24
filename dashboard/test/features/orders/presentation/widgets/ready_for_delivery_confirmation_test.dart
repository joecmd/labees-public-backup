import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/localization/app_languages.dart';
import 'package:labees_dashboard/core/localization/codegen_loader.g.dart';
import 'package:labees_dashboard/features/orders/presentation/widgets/ready_for_delivery_confirmation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('confirmation dispatches once only after Yes', (tester) async {
    var confirmations = 0;

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLanguages.supportedLocales,
        path: 'assets/langs',
        fallbackLocale: AppLanguages.english,
        startLocale: AppLanguages.english,
        assetLoader: const CodegenLoader(),
        child: Builder(
          builder: (context) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    if (await showReadyForDeliveryConfirmation(context)) {
                      confirmations++;
                    }
                  },
                  child: const Text('Ready'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'A driver will come to your store to collect this order. Confirm?',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(confirmations, 0);

    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(confirmations, 1);
  });
}
