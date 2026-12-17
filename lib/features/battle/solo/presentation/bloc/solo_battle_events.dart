abstract class SoloBattleEvents {}

class LoadQuestions extends SoloBattleEvents {
  final String fileId;

  LoadQuestions({required this.fileId});
}

class StartCountdown extends SoloBattleEvents {}

class Tick extends SoloBattleEvents {}

class StartBattle extends SoloBattleEvents {
  final String fileId;

  StartBattle({required this.fileId});
}

class AnswerSelected extends SoloBattleEvents {
  final String key;

  AnswerSelected({required this.key});
}

class RetryAnswer extends SoloBattleEvents {
  final String key;

  RetryAnswer({required this.key});
}

class AnswerTimeout extends SoloBattleEvents {}

class NextQuestion extends SoloBattleEvents {}

class RetryLoad extends SoloBattleEvents {
  final String? fileId;

  RetryLoad({required this.fileId});
}

class RetryFinish extends SoloBattleEvents {}

class RetryStart extends SoloBattleEvents {}

class ExitBattle extends SoloBattleEvents {}
