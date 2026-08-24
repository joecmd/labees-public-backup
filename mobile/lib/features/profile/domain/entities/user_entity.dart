import 'package:labees/core/helpers/constants.dart';

class UserEntity {
  final String id;
  final String fullName;
  final String email;
  final Gender gender;
  final String phoneNumber;
  final DateTime dateOfBirth;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.gender,
    required this.phoneNumber,
    required this.dateOfBirth,
  });

  factory UserEntity.empty() {
    return UserEntity(
      id: '',
      fullName: '',
      email: '',
      gender: Gender.male,
      phoneNumber: '',
      dateOfBirth: DateTime.now(),
    );
  }
}