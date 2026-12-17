import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/di/injection.dart';
import 'package:elmohadra/core/errors/app_error_mapper.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/services/sound/sound_service.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_bloc.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_events.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_states.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/battle_summary_sheet.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/brief_view.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/countdown_overlay.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/exit_battle_dialog.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/result_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import '../widgets/question_view.dart';

class SoloBattleScreen extends StatefulWidget {
  final String fileId;

  const SoloBattleScreen({super.key, required this.fileId});

  @override
  State<SoloBattleScreen> createState() => _SoloBattleScreenState();
}

class _SoloBattleScreenState extends State<SoloBattleScreen> {
  @override
  void dispose() {
    getIt<AppSound>().stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (context.read<SoloBattleBloc>().state is BattleFinished) {
          context.pop();
          return;
        }

        final bool? shouldExit = await showExitBattleDialog(context);
        if (shouldExit != true || !mounted) return;
        context.read<SoloBattleBloc>().add(ExitBattle());
      },
      child: Scaffold(
        body: BlocConsumer<SoloBattleBloc, SoloBattleStates>(
          builder: (_, state) {
            return AnimatedSwitcher(
              duration: Duration(milliseconds: 600),
              switchInCurve: Curves.easeInOutQuint,
              switchOutCurve: Curves.easeIn,
              child: KeyedSubtree(
                key: _key(state),
                child: _handleStates(
                  context: context,
                  fileId: widget.fileId,
                  state: state,
                ),
              ),
            );
          },
          listenWhen: (prev, next) =>
              (next is BattleCountdown && prev is! BattleCountdown) ||
              (next is BattleInProgress &&
                  prev is BattleInProgress &&
                  next.phase == AnswerPhase.revealing &&
                  prev.phase != AnswerPhase.revealing) ||
              (next is BattleFinished && prev is! BattleFinished) ||
              next is BattleExited,
          listener: (context, state) {
            final sound = getIt<AppSound>();

            switch (state) {
              case BattleCountdown():
                sound.plyCountdown();

              case BattleInProgress(:final reveal):
                if (reveal?.isCorrect ?? false) {
                  sound.playRightAnswer();
                } else {
                  sound.playWrongAnswer();
                }

              case BattleFinished(:final finishResult):
                if (finishResult.passed) {
                  sound.playVictory();
                } else {
                  sound.playLose();
                }

              case BattleExited():
                context.pop();
            }
          },
        ),
      ),
    );
  }
}

Widget _handleStates({
  required BuildContext context,
  required SoloBattleStates state,
  required String fileId,
}) => switch (state) {
  BattleInitial() ||
  BattleFinishing() ||
  BattleLoading() => Center(child: AppLoadingIndicator(size: 64.sp)),
  BattleError() => _battleErrorState(
    failure: state.failure,
    onAction: () =>
        context.read<SoloBattleBloc>().add(LoadQuestions(fileId: fileId)),
    icon: HugeIcons.strokeRoundedRssError,
  ),
  BattleCountdown() => CountdownOverlay(label: "${state.secondsLeft}"),
  BattleStarting() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "يلا !",
          style: AppTypography.screenTitle(context)
              .copyWith(color: AppColors.accent, fontSize: 92.sp),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "استعد ",
              style: AppTypography.muted(context).copyWith(fontSize: 24.sp),
            ),

            Text(
              " للمعركة",
              style: AppTypography.muted(context).copyWith(fontSize: 24.sp),
            ),
          ],
        ),
      ],
    ),
  ),
  BattleFinishFailed() => _battleErrorState(
    failure: state.failure,
    icon: HugeIcons.strokeRoundedRssError,
    onAction: () => context.read<SoloBattleBloc>().add(RetryFinish()),
  ),
  BattleStartFailed() => _battleErrorState(
    failure: state.failure,
    onAction: () => context.read<SoloBattleBloc>().add(RetryStart()),
    icon: HugeIcons.strokeRoundedRssError,
  ),
  BattleBriefReady() => BriefView(
    title: 'المعركة',
    questionsCount: state.questions.length,
    onStart: () => context.read<SoloBattleBloc>().add(StartCountdown()),
    onFriend: () {},
  ),
  BattleInProgress() when state.phase == AnswerPhase.failed =>
    _battleErrorState(
      onAction: () {
        context.read<SoloBattleBloc>().add(
          RetryAnswer(key: state.selectedKey ?? ''),
        );
      },
      icon: HugeIcons.strokeRoundedRssError,
      failure: state.failure!,
    ),
  BattleInProgress() => QuestionView(
    question: state.question.content,
    choices: state.question.choices,
    index: state.index,
    total: state.total,
    chosenKey: state.reveal?.chosenKey ?? state.selectedKey,
    correctKey: state.reveal?.correctKey,
    remaining: state.remaining,
    duration: state.question.time,
    isSubmitting: state.phase == AnswerPhase.submitting,
    onSelect: (key) =>
        context.read<SoloBattleBloc>().add(AnswerSelected(key: key)),
    onNext: () => context.read<SoloBattleBloc>().add(NextQuestion()),
    onExit: () async {
      final bool? shouldExit = await showExitBattleDialog(context);
      if (shouldExit != true || !context.mounted) return;
      context.read<SoloBattleBloc>().add(ExitBattle());
    },
  ),
  BattleFinished() => ResultView(
    passed: state.finishResult.passed,
    correctCount: state.finishResult.correctCount,
    total: state.finishResult.totalQuestions,
    xpEarned: state.finishResult.xpEarned,
    coinsEarned: state.finishResult.coinsEarned,
    onNext: () => context.pop(),
    onSummary: () => showBattleSummarySheet(context, state.answers),
  ),

  _ => SizedBox(),
};

Future<bool?> showExitBattleDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => ExitBattleDialog(
      onConfirm: () => Navigator.of(dialogContext).pop(true),
      onCancel: () => Navigator.of(dialogContext).pop(false),
    ),
  );
}

Widget _battleErrorState({
  required void Function() onAction,
  required List<List<dynamic>> icon,
  required Failure failure,
}) => Padding(
  padding: EdgeInsets.symmetric(
    horizontal: AppSpacing.lg.w,
    vertical: AppSpacing.xxl.h,
  ),
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      AppPageHeader(title: ''),
      Spacer(),
      AppStateMessage(
        icon: icon,
        title: AppErrorTitleMapper.toKey(failure).tr(),
        onAction: onAction,
        actionTitle: 'retry'.tr(),
        subtitle: AppErrorDescMapper.toKey(failure)?.tr(),
      ),
      Spacer(),
    ],
  ),
);

ValueKey<String> _key(SoloBattleStates s) => switch (s) {
  BattleInProgress(phase: AnswerPhase.failed) => ValueKey("failed"),
  BattleInProgress() => ValueKey("${s.index}"),
  _ => ValueKey(s.runtimeType.toString()),
};
