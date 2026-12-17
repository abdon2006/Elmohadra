import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/battle/solo/domain/params/answer_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/params/start_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/finish_result_entity.dart';

abstract class SoloBattleRepository {
  Future<Either<Failure, String>> startBattle(String fileId);

  Future<Either<Failure, Unit>> startQuestion(StartQuestionParams params);

  Future<Either<Failure, AnswerResultEntity>> answerQuestion(
    AnswerQuestionParams params,
  );

  Future<Either<Failure, FinishResultEntity>> finishBattle(String battleId);
}
