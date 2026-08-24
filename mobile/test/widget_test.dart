import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/localization/app_languages.dart';
import 'package:labees/core/localization/codegen_loader.g.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/labees_app.dart';

void main() {
  testWidgets('app shell builds without Firebase initialization',
      (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLanguages.supportedLocales,
        path: 'assets/langs',
        fallbackLocale: AppLanguages.english,
        startLocale: AppLanguages.english,
        assetLoader: const CodegenLoader(),
        child: LabeesApp(appRouter: AppRouter()),
      ),
    );
    await tester.pump();

    expect(find.byType(LabeesApp), findsOneWidget);
  });
}
