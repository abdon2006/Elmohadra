import 'package:equatable/equatable.dart';

class AnswerResultEntity extends Equatable {
  final bool isCorrect;
  final String correctKey;
  final int timeTaken;
  final String? chosenKey;

  const AnswerResultEntity({
    required this.isCorrect,
    required this.correctKey,
    required this.timeTaken,
    required this.chosenKey,
  });

  @override
  List<Object?> get props => [isCorrect, correctKey, timeTaken, chosenKey];
}
