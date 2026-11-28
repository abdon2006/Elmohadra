import 'package:elmohadra/features/files/domain/entities/file_entity.dart';

class FileModel extends FileEntity {
  const FileModel({
    required super.id,
    required super.title,
    required super.isCompleted,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'] as String,
      title: json['file_title'] as String,
      isCompleted: (json['user_file_progress'] as List?)?.isNotEmpty ?? false,
    );
  }
}
