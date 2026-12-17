import 'package:elmohadra/features/battle/solo/data/datasources/solo_battle_datasource.dart';
import 'package:elmohadra/features/battle/solo/data/models/answer_result_model.dart';
import 'package:elmohadra/features/battle/solo/data/models/finish_result_model.dart';
import 'package:elmohadra/features/battle/solo/domain/params/answer_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/params/start_question_params.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@LazySingleton(as: SoloBattleDatasource)
class SoloBattleDatasourceImpl extends SoloBattleDatasource {
  final SupabaseClient supabaseClient;

  SoloBattleDatasourceImpl({required this.supabaseClient});

  @override
  Future<String> startBattle(String fileId) async {
    final res = await supabaseClient.rpc(
      'start_battle',
      params: {'p_file_id': fileId},
    );
    return (res as Map<String, dynamic>)['battle_id'];
  }

  @override
  Future<void> startQuestion(StartQuestionParams params) async {
    await supabaseClient.rpc(
      'start_question',
      params: {
        'p_battle_id': params.battleId,
        'p_question_id': params.questionId,
      },
    );
  }

  @override
  Future<AnswerResultModel> answerQuestion(AnswerQuestionParams params) async {
    final res = await supabaseClient.rpc(
      'answer_question',
      params: {
        'p_battle_id': params.battleId,
        'p_question_id': params.questionId,
        'p_chosen_key': params.chosenKey,
        'p_time_taken': params.timeTaken,
      },
    );
    return AnswerResultModel.fromJson(
      res as Map<String, dynamic>,
      params.chosenKey,
    );
  }

  @override
  Future<FinishResultModel> finishBattle(String battleId) async {
    final res = await supabaseClient.rpc(
      'finish_battle',
      params: {'p_battle_id': battleId},
    );
    return FinishResultModel.fromJson(res as Map<String, dynamic>);
  }
}
