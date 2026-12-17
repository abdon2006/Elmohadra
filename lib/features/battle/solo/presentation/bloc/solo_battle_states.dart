import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/finish_result_entity.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';
import 'package:equatable/equatable.dart';

enum AnswerPhase { answering, submitting, revealing, failed }

abstract class SoloBattleStates extends Equatable {}

class BattleInitial extends SoloBattleStates {
  @override
  List<Object?> get props => [];
}

class BattleLoading extends SoloBattleStates {
  @override
  List<Object?> get props => [];
}

class BattleError extends SoloBattleStates {
  final Failure failure;

  BattleError({required this.failure});

  @override
  List<Object?> get props => [failure];
}

class BattleBriefReady extends SoloBattleStates {
  final List<QuestionEntity> questions;

  BattleBriefReady({required this.questions});

  @override
  List<Object?> get props => [questions];
}

class BattleCountdown extends SoloBattleStates {
  final int secondsLeft;

  BattleCountdown({required this.secondsLeft});

  @override
  List<Object?> get props => [secondsLeft];
}

class BattleStarting extends SoloBattleStates {
  @override
  List<Object?> get props => [];
}

class BattleInProgress extends SoloBattleStates {
  final QuestionEntity question;
  final int index;
  final int total;
  final int remaining;
  final AnswerPhase phase;
  final AnswerResultEntity? reveal;
  final int correctCount;
  final Failure? failure;
  final String? selectedKey;

  BattleInProgress({
    this.reveal,
    this.failure,
    this.selectedKey,
    required this.question,
    required this.index,
    required this.total,
    required this.remaining,
    required this.phase,
    required this.correctCount,
  });

  @override
  List<Object?> get props => [
    reveal,
    failure,
    question,
    index,
    total,
    remaining,
    phase,
    correctCount,
    selectedKey,
  ];
}

class BattleStartFailed extends SoloBattleStates {
  final Failure failure;

  BattleStartFailed({required this.failure});

  @override
  List<Object?> get props => [failure];
}

class BattleFinishing extends SoloBattleStates {
  @override
  List<Object?> get props => [];
}

class BattleFinishFailed extends SoloBattleStates {
  final Failure failure;

  BattleFinishFailed({required this.failure});

  @override
  List<Object?> get props => [failure];
}

class BattleFinished extends SoloBattleStates {
  final List<(QuestionEntity, AnswerResultEntity)> answers;
  final FinishResultEntity finishResult;

  BattleFinished({required this.finishResult, required this.answers});

  @override
  List<Object?> get props => [finishResult, answers];
}

class BattleExited extends SoloBattleStates {
  @override
  List<Object?> get props => [];
}
