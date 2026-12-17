import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/params/start_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/repositories/solo_battle_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class StartQuestionUsecase extends BaseUsecase<Unit, StartQuestionParams> {
  final SoloBattleRepository soloBattleRepository;

  StartQuestionUsecase({required this.soloBattleRepository});

  @override
  Future<Either<Failure, Unit>> call(StartQuestionParams params) =>
      soloBattleRepository.startQuestion(params);
}
