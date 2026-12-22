import 'package:equatable/equatable.dart';

/// بيانات الملف اللي كان آخر ما شاهده المستخدم (users.last_file_id).
class HomeLastFileEntity extends Equatable {
  final String subjectTitle;
  final int questionCount;
  final String subjectId;

  const HomeLastFileEntity({
    required this.subjectTitle,
    required this.questionCount,
    required this.subjectId,
  });

  const HomeLastFileEntity.dummy({
    this.subjectTitle = '',
    this.questionCount = 1,
    this.subjectId = '',
  });

  @override
  List<Object?> get props => [subjectTitle, questionCount, subjectId];
}
