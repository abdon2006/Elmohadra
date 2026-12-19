import 'package:equatable/equatable.dart';

class SignupCubitState extends Equatable {
  final String email;
  final String? password;
  final String name;
  final String nickName;
  final int academicYear;
  final String avatarKey;
  final String collegeId;

  const SignupCubitState({
    this.email = '',
    this.password,
    this.name = '',
    this.nickName = '',
    this.collegeId = '',
    this.academicYear = 1,
    this.avatarKey = '',
  });

  SignupCubitState copyWith({
    String? email,
    String? password,
    String? name,
    String? nickName,
    String? collegeId,
    int? academicYear,
    String? avatarKey,
  }) {
    return SignupCubitState(
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      nickName: nickName ?? this.nickName,
      collegeId: collegeId ?? this.collegeId,
      academicYear: academicYear ?? this.academicYear,
      avatarKey: avatarKey ?? this.avatarKey,
    );
  }

  @override
  List<Object?> get props => [
    email,
    password,
    name,
    nickName,
    collegeId,
    academicYear,
    avatarKey,
  ];
}
