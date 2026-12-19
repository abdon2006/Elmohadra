import 'package:equatable/equatable.dart';
import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';

class CollegeCubitState extends Equatable {
  final List<CollegeEntity> colleges;

  const CollegeCubitState({this.colleges = const []});

  CollegeCubitState copyWith({List<CollegeEntity>? colleges}) {
    return CollegeCubitState(colleges: colleges ?? this.colleges);
  }

  @override
  List<Object?> get props => [colleges];
}