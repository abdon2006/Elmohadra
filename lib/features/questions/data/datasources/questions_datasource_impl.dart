import 'package:elmohadra/features/questions/data/datasources/questions_datasource.dart';
import 'package:elmohadra/features/questions/data/models/choice_model.dart';
import 'package:elmohadra/features/questions/data/models/question_model.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@LazySingleton(as: QuestionDatasource)
class QuestionsDatasourceImpl extends QuestionDatasource {
  final SupabaseClient supabaseClient;

  QuestionsDatasourceImpl({required this.supabaseClient});

  @override
  Future<List<QuestionEntity>> getFileQuestions(String fileId) async {
    final res = await supabaseClient
        .from('file_questions')
        .select(
          "order,questions_public(id,content,choices,type,subject_id,time,source)",
        )
        .eq('file_id', fileId)
        .order('order');
    return (res as List).map((row) {
      final data = row['questions_public'] as Map<String, dynamic>;
      final choices = (data['choices'] as List)
          .map((c) => ChoiceModel.fromJson(c))
          .toList();
      return QuestionModel.fromJson(row, choices);
    }).toList();
  }
}
