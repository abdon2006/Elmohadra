import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/repositories/home_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetHomeUsecase
    extends BaseUsecase<HomeDataEntity, GetHomeParams> {
  final HomeRepository homeRepository;

  GetHomeUsecase({required this.homeRepository});

  @override
  Future<Either<Failure, HomeDataEntity>> call(GetHomeParams params) =>
      homeRepository.getHomeData(params);
}

class GetHomeParams {
  final String userId;

  const GetHomeParams({required this.userId});
}
