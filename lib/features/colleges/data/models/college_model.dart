import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';

class CollegeModel extends CollegeEntity {
  const CollegeModel({
    required super.id,
    required super.name,
    required super.isActive,
  });

  factory CollegeModel.fromJson(Map<String, dynamic> json) {
    return CollegeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isActive: json['is_active'] as bool,
    );
  }
}