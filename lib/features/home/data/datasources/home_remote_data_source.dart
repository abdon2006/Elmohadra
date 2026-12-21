import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';

abstract class HomeRemoteDataSource {
  Future<HomeDataEntity> getHomeData(GetHomeParams params);
}
