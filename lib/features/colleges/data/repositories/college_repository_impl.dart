import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/errors/repository_guard.dart';
import 'package:elmohadra/features/colleges/data/datasources/college_remote_data_source.dart';
import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';
import 'package:elmohadra/features/colleges/domain/repositories/college_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CollegeRepository)
class CollegeRepositoryImpl implements CollegeRepository {
  final CollegeRemoteDataSource collegeRemoteDataSource;

  CollegeRepositoryImpl({required this.collegeRemoteDataSource});

  @override
  Future<Either<Failure, List<CollegeEntity>>> getActiveColleges() =>
      guard(() => collegeRemoteDataSource.getActiveColleges());
}