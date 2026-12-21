import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';

abstract class HomeRepository {
  Future<Either<Failure, HomeDataEntity>> getHomeData(
    GetHomeParams params,
  );
}
