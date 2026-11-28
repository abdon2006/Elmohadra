import 'package:elmohadra/features/files/domain/entities/file_entity.dart';
import 'package:equatable/equatable.dart';

class ChapterDetailsEntity extends Equatable {
  final String id;
  final String title;
  final String subjectTitle;
  final int winConditionPercentage;
  final List<FileEntity> files;

  const ChapterDetailsEntity({
    required this.id,
    required this.title,
    required this.subjectTitle,
    required this.winConditionPercentage,
    required this.files,
  });

  int get completedCount => files.where((f) => f.isCompleted).length;

  bool get isBossUnlocked => files.isEmpty || files.every((f) => f.isCompleted);

  @override
  List<Object?> get props => [
    id,
    title,
    subjectTitle,
    winConditionPercentage,
    files,
  ];
}
