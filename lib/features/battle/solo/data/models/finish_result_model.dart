import 'package:elmohadra/features/battle/solo/domain/entities/finish_result_entity.dart';

class FinishResultModel extends FinishResultEntity {
  const FinishResultModel({
    required super.passed,
    required super.xpEarned,
    required super.coinsEarned,
    required super.correctCount,
    required super.xpPerformance,
    required super.totalQuestions,
  });

  factory FinishResultModel.fromJson(Map<String, dynamic> json) {
    return FinishResultModel(
      passed: json['passed'] as bool,
      xpEarned: json['xp_earned'] as int,
      coinsEarned: json['coins_earned'] as int,
      correctCount: json['correct_count'] as int,
      xpPerformance: json['xp_performance'] as int,
      totalQuestions: json['total_questions'] as int,
    );
  }
}
