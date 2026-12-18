import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_duration.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/answer_result_entity.dart';
import 'package:elmohadra/features/questions/domain/entities/choice_entity.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

Future<void> showBattleSummarySheet(
  BuildContext context,
  List<(QuestionEntity, AnswerResultEntity)> answers,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle(
      duration: AppDuration.slow,
      reverseCurve: Curves.easeInOut,
    ),
    builder: (_) => BattleSummarySheet(answers: answers),
  );
}

class BattleSummarySheet extends StatefulWidget {
  final List<(QuestionEntity, AnswerResultEntity)> answers;

  const BattleSummarySheet({super.key, required this.answers});

  @override
  State<BattleSummarySheet> createState() => _BattleSummarySheetState();
}

class _BattleSummarySheetState extends State<BattleSummarySheet> {
  int? _expandedIndex;

  void _toggle(int index) {
    setState(() {
      _expandedIndex = _expandedIndex == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final correct = widget.answers.where((a) => a.$2.isCorrect).length;
    final total = widget.answers.length;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md.w,
                  AppSpacing.sm.h,
                  AppSpacing.md.w,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 44.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: scheme.onSurface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppRadius.full.r),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(AppSpacing.sm.r),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.md.r),
                          ),
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedClipboardCheck,
                            color: AppColors.accent,
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'battle.summary.title'.tr(),
                                style: AppTypography.sectionTitle(context),
                              ),
                              Text(
                                'battle.summary.subtitle'.tr(),
                                style: AppTypography.muted(context),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              AppRadius.full.r,
                            ),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            '$correct / $total',
                            style: AppTypography.gameLabel(context).copyWith(
                              color: AppColors.success,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.md.h),
                  ],
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
                  itemCount: total,
                  separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
                  itemBuilder: (_, index) {
                    final (question, result) = widget.answers[index];
                    return _AnswerCard(
                      number: index + 1,
                      question: question,
                      result: result,
                      expanded: _expandedIndex == index,
                      onTap: () => _toggle(index),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md.w,
                  AppSpacing.md.h,
                  AppSpacing.md.w,
                  AppSpacing.lg.h,
                ),
                child: AppButton(
                  title: 'battle.done'.tr(),
                  onTap: () => Navigator.of(context).pop(),
                  type: AppButtonType.primary,
                  isLoading: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  final int number;
  final QuestionEntity question;
  final AnswerResultEntity result;
  final bool expanded;
  final VoidCallback onTap;

  const _AnswerCard({
    required this.number,
    required this.question,
    required this.result,
    required this.expanded,
    required this.onTap,
  });

  bool get _isTimeout => !result.isCorrect && result.chosenKey == null;

  Color get _color {
    if (result.isCorrect) return AppColors.success;
    if (_isTimeout) return AppColors.warning;
    return AppColors.error;
  }

  List<List<dynamic>> get _statusIcon {
    if (result.isCorrect) return HugeIcons.strokeRoundedCheckmarkCircle02;
    if (_isTimeout) return HugeIcons.strokeRoundedTimer02;
    return HugeIcons.strokeRoundedCancelCircle;
  }

  String _choiceText(String? key) {
    if (key == null) return '';
    for (final ChoiceEntity choice in question.choices) {
      if (choice.key == key) return choice.text;
    }
    return key;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _color;

    return AnimatedContainer(
      duration: AppDuration.normal,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(
          color: color.withValues(alpha: expanded ? 0.55 : 0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.sm.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26.w,
                      height: 26.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(color: color.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        '$number',
                        style: AppTypography.gameLabel(context)
                            .copyWith(color: color, fontSize: 12.sp),
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Expanded(
                      child: Text(
                        question.content,
                        maxLines: expanded ? null : 2,
                        overflow: expanded ? null : TextOverflow.ellipsis,
                        style: AppTypography.bodySmall(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs.w),
                    HugeIcon(icon: _statusIcon, color: color, size: 20.sp),
                    SizedBox(width: 2.w),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: AppDuration.normal,
                      curve: Curves.easeInOut,
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedArrowDown01,
                        color: scheme.onSurface.withValues(alpha: 0.5),
                        size: 18.sp,
                      ),
                    ),
                  ],
                ),
                ClipRect(
                  child: AnimatedSize(
                    duration: AppDuration.normal,
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? Padding(
                            padding: EdgeInsets.only(top: AppSpacing.sm.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Divider(
                                  height: 1,
                                  color: color.withValues(alpha: 0.25),
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                if (_isTimeout)
                                  _AnswerRow(
                                    color: AppColors.warning,
                                    label: 'battle.summary.your_answer'.tr(),
                                    text: 'battle.summary.timeout'.tr(),
                                    icon: HugeIcons.strokeRoundedTimer02,
                                  )
                                else
                                  _AnswerRow(
                                    color: result.isCorrect
                                        ? AppColors.success
                                        : AppColors.error,
                                    label: 'battle.summary.your_answer'.tr(),
                                    keyLabel: result.chosenKey!.toUpperCase(),
                                    text: _choiceText(result.chosenKey),
                                  ),
                                if (!result.isCorrect) ...[
                                  SizedBox(height: AppSpacing.xs.h),
                                  _AnswerRow(
                                    color: AppColors.success,
                                    label: 'battle.summary.correct_answer'.tr(),
                                    keyLabel: result.correctKey.toUpperCase(),
                                    text: _choiceText(result.correctKey),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : SizedBox(width: double.infinity),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  final Color color;
  final String label;
  final String? keyLabel;
  final List<List<dynamic>>? icon;
  final String text;

  const _AnswerRow({
    required this.color,
    required this.label,
    required this.text,
    this.keyLabel,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: AppSpacing.xs.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          if (icon != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: HugeIcon(icon: icon!, color: color, size: 20.sp),
            )
          else
            Container(
              width: 26.w,
              height: 26.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppRadius.sm.r),
              ),
              child: Text(
                keyLabel ?? '',
                style: AppTypography.gameLabel(context)
                    .copyWith(color: AppColors.onAccent, fontSize: 13.sp),
              ),
            ),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.muted(context)
                      .copyWith(color: color, fontSize: 10.sp),
                ),
                Text(text, style: AppTypography.bodySmall(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
