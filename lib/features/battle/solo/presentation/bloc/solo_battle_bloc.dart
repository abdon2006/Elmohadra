import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/params/answer_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/params/start_question_params.dart';
import 'package:elmohadra/features/battle/solo/domain/usecases/answer_question_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/usecases/finish_battle_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/usecases/start_battle_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/usecases/start_question_usecase.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_events.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_states.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';
import 'package:elmohadra/features/questions/domain/usecases/get_file_questions_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class SoloBattleBloc extends Bloc<SoloBattleEvents, SoloBattleStates> {
  final GetQuestionsUsecase getQuestionsUsecase;
  final StartBattleUsecase startBattleUsecase;
  final StartQuestionUsecase startQuestionUsecase;
  final AnswerQuestionUsecase answerQuestionUsecase;
  final FinishBattleUsecase finishBattleUsecase;

  late List<QuestionEntity> _questions;
  late String _battleId;
  late List<(QuestionEntity, AnswerResultEntity)> _answers;
  late String _fileId;
  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  SoloBattleBloc({
    required this.getQuestionsUsecase,
    required this.startBattleUsecase,
    required this.startQuestionUsecase,
    required this.answerQuestionUsecase,
    required this.finishBattleUsecase,
  }) : super(BattleInitial()) {
    // Helping Functions
    void stampQuestion(String questionId) {
      unawaited(
        startQuestionUsecase(
          StartQuestionParams(battleId: _battleId, questionId: questionId),
        ),
      );
    }

    onLoad() => (event, emit) async {
      emit(BattleLoading());

      final res = await getQuestionsUsecase(event.fileId);

      res.fold((l) => emit(BattleError(failure: l)), (r) {
        _fileId = event.fileId;
        _questions = r;
        emit(BattleBriefReady(questions: r));
      });
    };
    onStart() => (event, emit) async {
      emit(BattleStarting());
      await Future.delayed(const Duration(milliseconds: 1200));
      final res = await startBattleUsecase(_fileId);
      res.fold((l) => emit(BattleStartFailed(failure: l)), (r) {
        _battleId = r;
        _answers = [];
        stampQuestion(_questions[0].id);
        _stopwatch
          ..reset()
          ..start();
        _timer?.cancel();
        _timer = Timer.periodic(Duration(seconds: 1), (_) => add(Tick()));
        emit(
          BattleInProgress(
            question: _questions[0],
            index: 0,
            total: _questions.length,
            remaining: _questions[0].time,
            phase: AnswerPhase.answering,
            correctCount: 0,
          ),
        );
      });
    };

    Future<void> onFinish({required Emitter<SoloBattleStates> emit}) async {
      _timer?.cancel();
      emit(BattleFinishing());
      final res = await finishBattleUsecase(_battleId);
      res.fold(
        (l) => emit(BattleFinishFailed(failure: l)),
        (r) => emit(BattleFinished(finishResult: r, answers: _answers)),
      );
    }

    Future<Either<Failure, AnswerResultEntity>> sendWithRetry(
      AnswerQuestionParams params,
    ) async {
      int attempt = 1;

      while (true) {
        final res = await answerQuestionUsecase(params);
        final failure = res.fold<Failure?>((l) => l, (_) => null);
        if (failure == null) return res;
        if (failure is! TimeoutFailure && failure is! NetworkFailure) {
          return res;
        }
        if (attempt == 3) return res;
        await Future.delayed(
          Duration(milliseconds: 300 * (1 << (attempt - 1))),
        );
        attempt++;
      }
    }

    Future<void> onSubmit(
      String? chosenKey,
      Emitter<SoloBattleStates> emit,
    ) async {
      final s = state;
      if (s is! BattleInProgress) return;
      if (s.phase != AnswerPhase.answering && s.phase != AnswerPhase.failed) {
        return;
      }
      _timer?.cancel();
      _stopwatch.stop();
      final timeTaken = _stopwatch.elapsed.inSeconds;
      emit(
        BattleInProgress(
          question: s.question,
          index: s.index,
          total: s.total,
          remaining: chosenKey == null ? 0 : s.remaining,
          phase: AnswerPhase.submitting,
          correctCount: s.correctCount,
          selectedKey: chosenKey,
        ),
      );
      final params = AnswerQuestionParams(
        battleId: _battleId,
        questionId: s.question.id,
        chosenKey: chosenKey,
        timeTaken: timeTaken,
      );
      final res = await sendWithRetry(params);
      res.fold(
        (l) => emit(
          BattleInProgress(
            question: s.question,
            index: s.index,
            total: s.total,
            remaining: chosenKey == null ? 0 : s.remaining,
            phase: AnswerPhase.failed,
            correctCount: s.correctCount,
            failure: l,
            selectedKey: chosenKey,
          ),
        ),
        (r) {
          _answers.add((s.question, r));
          emit(
            BattleInProgress(
              question: s.question,
              index: s.index,
              total: s.total,
              remaining: chosenKey == null ? 0 : s.remaining,
              phase: AnswerPhase.revealing,
              reveal: r,
              correctCount: s.correctCount + (r.isCorrect ? 1 : 0),
            ),
          );
        },
      );
    }

    on<LoadQuestions>(onLoad());
    on<RetryLoad>(onLoad());

    on<StartBattle>(onStart());
    on<RetryStart>(onStart());

    on<StartCountdown>((event, emit) {
      _timer?.cancel();
      emit(BattleCountdown(secondsLeft: 3));
      _timer = Timer.periodic(Duration(seconds: 1), (_) => add(Tick()));
    });
    on<Tick>((event, emit) {
      final s = state;
      if (s is BattleInProgress) {
        if (s.phase != AnswerPhase.answering) return;
        final next = s.remaining - 1;
        if (next > 0) {
          emit(
            BattleInProgress(
              question: s.question,
              index: s.index,
              total: s.total,
              remaining: next,
              phase: s.phase,
              correctCount: s.correctCount,
            ),
          );
        } else {
          _timer?.cancel();
          add(AnswerTimeout());
        }
      } else if (s is BattleCountdown) {
        final next = s.secondsLeft - 1;
        if (next > 0) {
          emit(BattleCountdown(secondsLeft: next));
        } else {
          _timer?.cancel();
          add(StartBattle(fileId: _fileId));
        }
      }
    });

    on<AnswerSelected>((event, emit) => onSubmit(event.key, emit));
    on<AnswerTimeout>((event, emit) => onSubmit(null, emit));

    on<NextQuestion>((event, emit) async {
      final s = state;
      if (s is! BattleInProgress) return;
      if (s.phase != AnswerPhase.revealing) return;
      if (s.index == s.total - 1) {
        await onFinish(emit: emit);
        return;
      } else {
        final index = s.index + 1;
        stampQuestion(_questions[index].id);
        _stopwatch
          ..reset()
          ..start();
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => add(Tick()));
        emit(
          BattleInProgress(
            question: _questions[index],
            index: index,
            total: s.total,
            remaining: _questions[index].time,
            phase: AnswerPhase.answering,
            correctCount: s.correctCount,
          ),
        );
      }
    });
    on<RetryAnswer>((event, emit) => onSubmit(event.key, emit));
    on<RetryFinish>((event, emit) => onFinish(emit: emit));
    on<ExitBattle>((event, emit) {
      _timer?.cancel();
      _stopwatch.stop();
      emit(BattleExited());
    });
  }
}
