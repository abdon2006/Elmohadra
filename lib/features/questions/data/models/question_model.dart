import 'package:elmohadra/features/questions/data/models/choice_model.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';

class QuestionModel extends QuestionEntity {
  const QuestionModel({
    required super.id,
    required super.content,
    required super.type,
    required super.choices,
    required super.subjectId,
    required super.time,
    required super.source,
  });

  factory QuestionModel.fromJson(
    Map<String, dynamic> json,
    List<ChoiceModel> choices,
  ) {
    final data = json['questions_public'] as Map<String, dynamic>;
    return QuestionModel(
      id: data['id'] as String,
      content: data['content'] as String,
      type: data['type'] as String,
      choices: choices,
      time: data['time'] as int,
      subjectId: data['subject_id'] as String?,
      source: data['source'] as String?,
    );
  }
}
