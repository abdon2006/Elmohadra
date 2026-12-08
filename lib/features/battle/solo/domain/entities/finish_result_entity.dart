import 'package:equatable/equatable.dart';

class FinishResultEntity extends Equatable {
  final bool passed;
  final int xpEarned;
  final int coinsEarned;
  final int correctCount;
  final int xpPerformance;
  final int totalQuestions;

  const FinishResultEntity({
    required this.passed,
    required this.xpEarned,
    required this.coinsEarned,
    required this.correctCount,
    required this.xpPerformance,
    required this.totalQuestions,
  });

  @override
  List<Object?> get props => [
    passed,
    xpEarned,
    coinsEarned,
    correctCount,
    xpPerformance,
    totalQuestions,
  ];
}
