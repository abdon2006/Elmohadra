import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class ResultView extends StatelessWidget {
  final bool passed;
  final int correctCount;
  final int total;
  final int xpEarned;
  final int coinsEarned;
  final VoidCallback onNext;

  const ResultView({
    super.key,
    required this.passed,
    required this.correctCount,
    required this.total,
    required this.xpEarned,
    required this.coinsEarned,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final color = passed ? AppColors.success : AppColors.error;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(flex: 2),
            Center(
              child: Container(
                padding: EdgeInsets.all(AppSpacing.lg.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                ),
                child: HugeIcon(
                  icon: passed
                      ? HugeIcons.strokeRoundedTrophy
                      : HugeIcons.strokeRoundedSkull,
                  color: color,
                  size: 48.sp,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
            Text(
              (passed
                      ? 'battle.result.passed_title'
                      : 'battle.result.failed_title')
                  .tr(),
              textAlign: TextAlign.center,
              style: AppTypography.screenTitle(context).copyWith(color: color),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              (passed
                      ? 'battle.result.passed_subtitle'
                      : 'battle.result.failed_subtitle')
                  .tr(),
              textAlign: TextAlign.center,
              style: AppTypography.sectionTitle(context),
            ),
            const Spacer(flex: 2),
            _ScoreCard(correct: correctCount, total: total, passed: passed),
            SizedBox(height: AppSpacing.sm.h),
            Row(
              children: [
                Expanded(
                  child: _StatChip(
                    icon: HugeIcons.strokeRoundedAiMagic,
                    color: AppColors.accent,
                    label: 'battle.result.xp_label'.tr(),
                    value: xpEarned,
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: _StatChip(
                    icon: HugeIcons.strokeRoundedCoinsDollar,
                    color: AppColors.warning,
                    label: 'battle.result.coins_label'.tr(),
                    value: coinsEarned,
                  ),
                ),
              ],
            ),
            const Spacer(flex: 3),
            AppButton(
              title: 'battle.result.next'.tr(),
              onTap: onNext,
              type: AppButtonType.primary,
              isLoading: false,
            ),
            SizedBox(height: AppSpacing.lg.h),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final int correct;
  final int total;
  final bool passed;

  const _ScoreCard({
    required this.correct,
    required this.total,
    required this.passed,
  });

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'battle.result.correct'.tr(),
                    style: AppTypography.cardTitle(context),
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$correct',
                        style: AppTypography.statNumber(context).copyWith(
                          color: passed ? AppColors.success : AppColors.error,
                        ),
                      ),
                      TextSpan(
                        text: ' / $total',
                        style: AppTypography.statNumber(context)
                            .copyWith(color: scheme.onSurface),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (var i = 0; i < total; i++)
                  AppAnimatedEntry(
                    delay: Duration(milliseconds: (i * 2) + 100),
                    child: Container(
                      width: 20.w,
                      height: 20.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.sm.r / 2),
                        color: i < correct
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final List<List<dynamic>> icon;
  final Color color;
  final String label;
  final int value;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.w,
          vertical: AppSpacing.sm.h,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle(context),
                  ),
                  Text(
                    '$value',
                    style: AppTypography.statNumber(context)
                        .copyWith(fontSize: 18.sp, color: color),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.md.w),
            HugeIcon(icon: icon, color: color, size: 24.sp),
          ],
        ),
      ),
    );
  }
}
