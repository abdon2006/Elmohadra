import 'package:equatable/equatable.dart';

class FileEntity extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;

  const FileEntity({
    required this.id,
    required this.title,
    required this.isCompleted,
  });

  @override
  List<Object?> get props => [id, title, isCompleted];
}
