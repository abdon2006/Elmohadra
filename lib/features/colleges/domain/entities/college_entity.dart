import 'package:equatable/equatable.dart';

class CollegeEntity extends Equatable {
  final String id;
  final String name;
  final bool isActive;

  const CollegeEntity({
    required this.id,
    required this.name,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name, isActive];
}