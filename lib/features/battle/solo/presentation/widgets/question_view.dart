import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/constants/app_assets.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_duration.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_bloc.dart';
import 'package:elmohadra/features/battle/solo/presentation/bloc/solo_battle_states.dart';
import 'package:elmohadra/features/questions/domain/entities/choice_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

enum _ChoiceVisual { idle, selected, correct, wrong }

class QuestionView extends StatelessWidget {
  final String question;
  final List<ChoiceEntity> choices;
  final int index;
  final int total;
  final int remaining;
  final int duration;
  final String? chosenKey;
  final String? correctKey;
  final bool isSubmitting;
  final ValueChanged<String> onSelect;
  final VoidCallback onNext;
  final VoidCallback onExit;

  const QuestionView({
    super.key,
    required this.question,
    required this.choices,
    required this.index,
    required this.total,
    required this.remaining,
    required this.duration,
    required this.chosenKey,
    required this.correctKey,
    required this.isSubmitting,
    required this.onSelect,
    required this.onNext,
    required this.onExit,
  });

  // variable that discover is the response of the answer is returned or not
  bool get _isRevealing => correctKey != null;

  _ChoiceVisual _visualFor(String key) {
    /// if the response returned
    if (_isRevealing) {
      if (key == correctKey) return _ChoiceVisual.correct;
      if (key == chosenKey) return _ChoiceVisual.wrong;
      return _ChoiceVisual.idle;
    }

    if (key == chosenKey) return _ChoiceVisual.selected;
    return _ChoiceVisual.idle;
  }

  @override
  Widget build(BuildContext context) {
    final locked = _isRevealing || isSubmitting;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<SoloBattleBloc, SoloBattleStates>(
              builder: (_, state) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
                  child: Column(
                    children: [
                      _Header(
                        onExit: onExit,
                        index: index,
                        total: total,
                        remaining: remaining,
                        duration: duration,
                        isSubmitting: isSubmitting,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _QuestionCard(question: question),
                              SizedBox(height: AppSpacing.md.h),
                              for (final choice in choices)
                                _ChoiceTile(
                                  isSubmitting: isSubmitting,
                                  choice: choice,
                                  chosenKey: chosenKey,
                                  visual: _visualFor(choice.key),
                                  dimmed:
                                      _isRevealing &&
                                      _visualFor(choice.key) ==
                                          _ChoiceVisual.idle,
                                  onTap: locked
                                      ? null
                                      : () => onSelect(choice.key),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          SizedBox(height: AppSpacing.md.h),

          if (_isRevealing) ...[
            _Verdict(chosenKey: chosenKey, correctKey: correctKey),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
              child: AppButton(
                title: 'battle.question.next'.tr(),
                onTap: onNext,
                type: AppButtonType.primary,
                isLoading: false,
              ),
            ),
          ],
          SizedBox(height: AppSpacing.md.h),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int index;
  final int total;
  final int remaining;
  final int duration;
  final VoidCallback onExit;
  final bool isSubmitting;

  const _Header({
    required this.index,
    required this.total,
    required this.remaining,
    required this.duration,
    required this.onExit,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    final questionIndex = switch (index) {
      0 => 'السؤال الأول',
      1 => 'السؤال التاني ',
      2 => 'السؤال التالت ',
      3 => 'السؤال الرابع ',
      4 => 'السؤال الخامس ',
      5 => 'السؤال السادس ',
      6 => 'السؤال السابع ',
      7 => 'السؤال التامن ',
      8 => 'السؤال التاسع ',
      9 => 'السؤال العاشر ',
      _ => "",
    };
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(questionIndex, style: AppTypography.screenTitle(context)),
                Spacer(),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onExit,
                    child: Ink(
                      padding: EdgeInsets.all(AppSpacing.sm.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.surface.withValues(alpha: 0.3),
                      ),
                      child: HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md.h),

            SizedBox(
              height: 40.w,
              child: LayoutBuilder(
                builder: (_, constraints) {
                  final double size = 40.w;
                  final double track = constraints.maxWidth;
                  final double fraction = total == 0 ? 0 : (index + 1) / total;

                  final double start = (track - size) * fraction;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: size / 2),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.lg.r),
                          child: LinearProgressIndicator(
                            value: fraction,
                            minHeight: 5.h,
                            backgroundColor: scheme.onSurface.withValues(
                              alpha: 0.1,
                            ),
                            valueColor: const AlwaysStoppedAnimation(
                              AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                      AnimatedPositionedDirectional(
                        duration: AppDuration.normal,
                        curve: Curves.easeInOut,
                        start: start,
                        width: size,
                        height: size,
                        child: Image.asset(
                          AppAssets.logoPng,
                          width: size,
                          height: size,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        _CountdownRing(
          remaining: remaining,
          duration: duration,
          isSubmitting: isSubmitting,
        ),
      ],
    );
  }
}

class _CountdownRing extends StatelessWidget {
  final int remaining;
  final int duration;
  final bool isSubmitting;

  const _CountdownRing({
    required this.remaining,
    required this.duration,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final color = isSubmitting
        ? muted
        : remaining <= 5
        ? AppColors.error
        : AppColors.accent;
    final value = duration <= 0 ? 0.0 : (remaining / duration).clamp(0.0, 1.0);

    return Container(
      width: 100.w,
      height: 100.w,
      margin: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 8.r,
              backgroundColor: scheme.onSurface.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          isSubmitting
              ? AppLoadingIndicator(color: color)
              : Text(
                  '$remaining',
                  style: AppTypography.statNumber(context)
                      .copyWith(fontSize: 24.sp, color: color),
                ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final String question;

  const _QuestionCard({required this.question});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      elevation: 2,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md.w),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(question, style: AppTypography.questionText(context)),

            SizedBox(height: AppSpacing.sm.h),
            Text(
              "اختار إجابة قبل انتهاء الوقت",
              style: AppTypography.muted(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final ChoiceEntity choice;
  final _ChoiceVisual visual;
  final bool dimmed;
  final VoidCallback? onTap;
  final String? chosenKey;
  final bool isSubmitting;

  const _ChoiceTile({
    this.chosenKey,
    required this.isSubmitting,
    required this.choice,
    required this.visual,
    required this.dimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final border = switch (visual) {
      _ChoiceVisual.correct => AppColors.success,
      _ChoiceVisual.wrong => AppColors.error,
      _ChoiceVisual.selected => AppColors.accent,
      _ChoiceVisual.idle => scheme.onSurface.withValues(alpha: 0.45),
    };
    final fill = switch (visual) {
      _ChoiceVisual.correct => AppColors.success.withValues(alpha: 0.12),
      _ChoiceVisual.wrong => AppColors.error.withValues(alpha: 0.12),
      _ChoiceVisual.selected => AppColors.accent.withValues(alpha: 0.10),
      _ChoiceVisual.idle => scheme.surface.withValues(alpha: 0.35),
    };
    final badgeFill = switch (visual) {
      _ChoiceVisual.idle => scheme.outline.withValues(alpha: 0.25),
      _ => border,
    };
    final badgeText = visual == _ChoiceVisual.idle
        ? scheme.onSurface.withValues(alpha: 0.7)
        : AppColors.onAccent;

    return AnimatedOpacity(
      duration: AppDuration.normal,
      curve: Curves.easeInOut,
      opacity: dimmed ? 0.4 : 1,
      child: AnimatedContainer(
        duration: AppDuration.normal,
        curve: Curves.easeInOut,
        margin: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm.w,
                vertical: AppSpacing.sm.h,
              ),
              child: Row(
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeFill,
                      borderRadius: BorderRadius.circular(AppRadius.md.r),
                    ),
                    child: isSubmitting && chosenKey == choice.key
                        ? AppLoadingIndicator(
                            size: 24.sp,
                            color: AppColors.onAccent,
                          )
                        : Text(
                            choice.key.toUpperCase(),
                            style: AppTypography.gameLabel(context)
                                .copyWith(color: badgeText, fontSize: 16.sp),
                          ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: Text(
                      choice.text,
                      style: AppTypography.bodyMedium(context),
                    ),
                  ),
                  if (visual == _ChoiceVisual.correct ||
                      visual == _ChoiceVisual.wrong) ...[
                    SizedBox(width: AppSpacing.xs.w),
                    HugeIcon(
                      icon: visual == _ChoiceVisual.correct
                          ? HugeIcons.strokeRoundedCheckmarkCircle02
                          : HugeIcons.strokeRoundedCancelCircle,
                      color: border,
                      size: 24.sp,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  final String? chosenKey;
  final String? correctKey;

  const _Verdict({required this.chosenKey, required this.correctKey});

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = chosenKey == null
        ? ('battle.question.timeout'.tr(), AppColors.warning)
        : chosenKey == correctKey
        ? ('battle.question.correct'.tr(), AppColors.success)
        : ('battle.question.wrong'.tr(), AppColors.error);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTypography.sectionTitle(context).copyWith(color: color),
      ),
    );
  }
}
