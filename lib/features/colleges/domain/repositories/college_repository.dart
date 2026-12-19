import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';

abstract class CollegeRepository {
  Future<Either<Failure, List<CollegeEntity>>> getActiveColleges();
}