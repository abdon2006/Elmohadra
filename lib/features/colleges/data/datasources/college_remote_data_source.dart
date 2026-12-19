import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';

abstract class CollegeRemoteDataSource {
  Future<List<CollegeEntity>> getActiveColleges();
}