class SignupParams {
  final String name;
  final String nickName;
  final String? password;
  final String email;
  final int academicYear;
  final String avatarKey;
  final String collegeId;

  const SignupParams({
    required this.name,
    required this.nickName,
    this.password,
    required this.email,
    required this.academicYear,
    required this.avatarKey,
    required this.collegeId,
  });
}