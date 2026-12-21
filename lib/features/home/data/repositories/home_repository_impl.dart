import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/errors/repository_guard.dart';
import 'package:elmohadra/features/home/data/datasources/home_remote_data_source.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/repositories/home_repository.dart';
import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource homeRemoteDataSource;

  HomeRepositoryImpl({required this.homeRemoteDataSource});

  @override
  Future<Either<Failure, HomeDataEntity>> getHomeData(
    GetHomeParams params,
  ) => guard(() => homeRemoteDataSource.getHomeData(params));
}
