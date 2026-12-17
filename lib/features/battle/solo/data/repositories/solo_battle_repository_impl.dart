import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/errors/repository_guard.dart';
import 'package:elmohadra/features/battle/solo/data/datasources/solo_battle_datasource.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/finish_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/params/answer_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/params/start_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/repositories/solo_battle_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SoloBattleRepository)
class SoloBattleRepositoryImpl extends SoloBattleRepository {
  final SoloBattleDatasource soloBattleDatasource;

  SoloBattleRepositoryImpl({required this.soloBattleDatasource});

  @override
  Future<Either<Failure, String>> startBattle(String fileId) =>
      guard(() => soloBattleDatasource.startBattle(fileId));

  @override
  Future<Either<Failure, Unit>> startQuestion(StartQuestionParams params) =>
      guard(() async {
        await soloBattleDatasource.startQuestion(params);
        return unit;
      });

  @override
  Future<Either<Failure, AnswerResultEntity>> answerQuestion(
    AnswerQuestionParams params,
  ) => guard(() => soloBattleDatasource.answerQuestion(params));

  @override
  Future<Either<Failure, FinishResultEntity>> finishBattle(String battleId) =>
      guard(() => soloBattleDatasource.finishBattle(battleId));
}
