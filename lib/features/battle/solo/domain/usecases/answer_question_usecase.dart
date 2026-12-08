import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/params/answer_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/repositories/solo_battle_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class AnswerQuestionUsecase
    extends BaseUsecase<AnswerResultEntity, AnswerQuestionParams> {
  final SoloBattleRepository soloBattleRepository;

  AnswerQuestionUsecase({required this.soloBattleRepository});

  @override
  Future<Either<Failure, AnswerResultEntity>> call(
    AnswerQuestionParams params,
  ) => soloBattleRepository.answerQuestion(params);
}
