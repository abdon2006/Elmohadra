import 'package:elmohadra/features/battle/solo/data/models/answer_result_model.dart';
import 'package:elmohadra/features/battle/solo/data/models/finish_result_model.dart';
import 'package:elmohadra/features/battle/solo/domain/params/answer_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/params/start_question_params.dart';

abstract class SoloBattleDatasource {
  Future<String> startBattle(String fileId);

  Future<void> startQuestion(StartQuestionParams params);

  Future<AnswerResultModel> answerQuestion(AnswerQuestionParams params);

  Future<FinishResultModel> finishBattle(String battleId);
}
