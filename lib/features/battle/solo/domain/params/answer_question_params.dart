class AnswerQuestionParams {
  final String battleId;
  final String questionId;
  final String? chosenKey;
  final int timeTaken;

  const AnswerQuestionParams({
    required this.battleId,
    required this.questionId,
    required this.chosenKey,
    required this.timeTaken,
  });
}
