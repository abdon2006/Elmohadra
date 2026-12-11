import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_bloc.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_events.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_states.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/brief_view.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/countdown_overlay.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/question_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class SoloBattleScreen extends StatefulWidget {
  final String fileId;

  const SoloBattleScreen({super.key, required this.fileId});

  @override
  State<SoloBattleScreen> createState() => _SoloBattleScreenState();
}

class _SoloBattleScreenState extends State<SoloBattleScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<SoloBattleBloc, SoloBattleStates>(
        builder: (_, state) {
          return AnimatedSwitcher(
            duration: Duration(milliseconds: 600),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeInOut,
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
        listener: (_, state) {},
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
    onAction: () =>
        context.read<SoloBattleBloc>().add(LoadQuestions(fileId: fileId)),
    icon: HugeIcons.strokeRoundedRssError,
    title: "في مشكلة في تحميل الأسألة",
    actionTitle: "حاول تاني",
  ),
  BattleCountdown() => CountdownOverlay(label: "${state.secondsLeft}"),
  // TODO until handle the loading starting and finishing
  BattleStarting() => Center(
    child: Text(
      "يلااا",
      style: AppTypography.screenTitle(context)
          .copyWith(color: AppColors.accent),
    ),
  ),
  BattleFinishFailed() => _battleErrorState(
    onAction: () {},
    icon: HugeIcons.strokeRoundedRssError,
    title: "",
  ),
  BattleStartFailed() => _battleErrorState(
    onAction: () => context.read<SoloBattleBloc>().add(RetryStart()),
    icon: HugeIcons.strokeRoundedRssError,
    title: "حصلت مشكلة وقت بداية الباتل",
    subtitle: "جرب تبدأها تاني",
    actionTitle: "جرب ابدأ تاني",
  ),
  BattleBriefReady() => BriefView(
    title: 'المعركة',
    questionsCount: state.questions.length,
    onStart: () => context.read<SoloBattleBloc>().add(StartCountdown()),
    onFriend: () {},
  ),
  BattleInProgress() => QuestionView(
    question: state.question.content,
    choices: state.question.choices,
    index: state.index,
    total: state.total,
    chosenKey: state.reveal?.chosenKey,
    correctKey: state.reveal?.correctKey,
    remaining: state.remaining,
    duration: state.question.time,
    isSubmitting: state.phase == AnswerPhase.submitting,
    onSelect: (key) =>
        context.read<SoloBattleBloc>().add(AnswerSelected(key: key)),
    onNext: () => context.read<SoloBattleBloc>().add(NextQuestion()),
  ),
  _ => SizedBox(),
};

Widget _battleErrorState({
  void Function()? onAction,
  required List<List<dynamic>> icon,
  required String title,
  String? subtitle,
  String? actionTitle,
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
        title: title,
        onAction: onAction,
        actionTitle: actionTitle,
        subtitle: subtitle,
      ),
      Spacer(),
    ],
  ),
);

ValueKey<String> _key(SoloBattleStates s) => switch (s) {
  BattleInProgress() => ValueKey("${s.index}"),
  _ => ValueKey(s.runtimeType.toString()),
};
