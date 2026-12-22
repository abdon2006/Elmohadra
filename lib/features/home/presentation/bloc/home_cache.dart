import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:injectable/injectable.dart';

@singleton
class HomeCache {
  String? _userId;
  HomeDataEntity? _data;

  HomeDataEntity? read(String userId) => _userId == userId ? _data : null;

  void write(String userId, HomeDataEntity homeDataEntity) {
    _data = homeDataEntity;
    _userId = userId;
    print('=========== data Cached =================');
  }

  void clear() {
    _data = null;
    _userId = null;
    print('=========== data cleared =================');
  }
}
