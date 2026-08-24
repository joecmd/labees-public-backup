import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/models/user_model.dart';
import 'package:labees/features/signup/data/apis/signup_api_service.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';
import 'package:labees/features/signup/data/models/signup_response_model.dart';
import 'package:labees/features/signup/data/repos/signup_repo_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignupApi implements SignupApiService {
  @override
  Future<SignupResponseModel> signUp(
    SignupRequestBodyModel signupRequestBody,
  ) async => SignupResponseModel(
    success: true,
    responseData: SignupDataModel(
      token: 'new-customer-token',
      userData: UserModel(
        id: 'customer-1',
        fullName: 'Aisha Al Thani',
        email: 'aisha@example.com',
        phoneNumber: '+97455555555',
        gender: 'female',
        dob: DateTime(1995, 1, 1),
        role: 'customer',
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final secureValues = <String, String>{};

  setUp(() async {
    secureValues.clear();
    SharedPreferences.setMockInitialValues({});
    await SharedPrefHelper.initialiseSharedPreferences();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final arguments = Map<String, dynamic>.from(call.arguments as Map);
          final key = arguments['key'] as String?;
          if (call.method == 'write' && key != null) {
            secureValues[key] = arguments['value'] as String;
          }
          if (call.method == 'read' && key != null) return secureValues[key];
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'successful signup persists the authenticated customer session',
    () async {
      final result = await SignupRepoImpl(_SignupApi()).signup(
        SignupRequestBodyModel(
          firstName: 'Aisha',
          lastName: 'Al Thani',
          email: 'aisha@example.com',
          phoneNumber: '+97455555555',
          password: 'StrongPass1!',
          confirmPassword: 'StrongPass1!',
          firebaseIdToken: 'verified-firebase-token',
        ),
      );

      expect(result.isRight(), isTrue);
      expect(secureValues[SharedPrefKeys.userToken], 'new-customer-token');
      expect(SharedPrefHelper.user.id, 'customer-1');
      expect(await SharedPrefHelper.isLoggedIn(), isTrue);
    },
  );
}
