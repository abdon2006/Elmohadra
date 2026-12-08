import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';

class AnswerResultModel extends AnswerResultEntity {
  const AnswerResultModel({
    required super.isCorrect,
    required super.correctKey,
    required super.timeTaken,
    required super.chosenKey,
  });

  factory AnswerResultModel.fromJson(
    Map<String, dynamic> json,
    String? chosenKey,
  ) {
    return AnswerResultModel(
      isCorrect: json['is_correct'] as bool,
      correctKey: json['correct_key'] as String,
      timeTaken: json['time_taken'] as int,
      chosenKey: chosenKey,
    );
  }
}
