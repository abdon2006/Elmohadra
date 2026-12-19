import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';
import 'package:elmohadra/features/colleges/domain/repositories/college_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetActiveCollegesUsecase
    extends BaseUsecase<List<CollegeEntity>, NoParams> {
  final CollegeRepository collegeRepository;

  GetActiveCollegesUsecase({required this.collegeRepository});

  @override
  Future<Either<Failure, List<CollegeEntity>>> call(params) =>
      collegeRepository.getActiveColleges();
}