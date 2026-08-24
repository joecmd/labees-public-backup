import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/services/auth_intent_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'pending login action resumes once and refreshes protected screens',
    () async {
      SharedPreferences.setMockInitialValues({});
      await SharedPrefHelper.initialiseSharedPreferences();
      final service = AuthIntentService.instance;
      var calls = 0;
      final before = service.revision;

      service.remember(() => calls += 1);
      await service.completeLogin();
      await service.completeLogin();

      expect(calls, 1);
      expect(service.revision, before + 2);
    },
  );
}
