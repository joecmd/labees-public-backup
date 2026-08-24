import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/signup/data/models/signup_request_body_model.dart';

void main() {
  test('verified-phone signup sends the required customer profile', () {
    final json = SignupRequestBodyModel(
      firstName: 'Aisha',
      lastName: 'Al Thani',
      email: 'aisha@example.com',
      phoneNumber: '+97455555555',
      password: 'StrongPass1!',
      confirmPassword: 'StrongPass1!',
      firebaseIdToken: 'verified-token',
    ).toJson();

    expect(json, {
      'firstName': 'Aisha',
      'lastName': 'Al Thani',
      'email': 'aisha@example.com',
      'phoneNumber': '+97455555555',
      'password': 'StrongPass1!',
      'confirmPassword': 'StrongPass1!',
      'firebaseIdToken': 'verified-token',
    });
    expect(json, isNot(contains('gender')));
    expect(json, isNot(contains('dob')));
  });
}
