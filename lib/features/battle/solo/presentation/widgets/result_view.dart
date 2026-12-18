import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/core/widgets/app_divider.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:lottie/lottie.dart';

class ResultView extends StatelessWidget {
  final bool passed;
  final int correctCount;
  final int total;
  final int xpEarned;
  final int coinsEarned;
  final VoidCallback onNext;
  final VoidCallback onSummary;

  const ResultView({
    super.key,
    required this.passed,
    required this.correctCount,
    required this.total,
    required this.xpEarned,
    required this.coinsEarned,
    required this.onNext,
    required this.onSummary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(title: 'battle.result.title'.tr(), showBack: false),
            appDivider(isDark: isDark),
            const Spacer(),
            _HeroCard(passed: passed, xpEarned: xpEarned),
            const Spacer(flex: 2),
            _ScoreCard(
              correct: correctCount,
              total: total,
              passed: passed,
              onTap: onSummary,
            ),
            SizedBox(height: AppSpacing.sm.h),
            Row(
              children: [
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
  final VoidCallback onTap;

  const _ScoreCard({
    required this.correct,
    required this.total,
    required this.passed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Material(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      elevation: 2,
      color: scheme.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'battle.result.correct'.tr(),
                      style: AppTypography.sectionTitle(context)
                          .copyWith(fontSize: 28.sp),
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
              Divider(
                color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
              ),
              Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: [
                  for (var i = 0; i < total; i++)
                    AppAnimatedEntry(
                      delay: Duration(milliseconds: (i * 2) + 100),
                      child: Container(
                        width: 25.w,
                        height: 25.w,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: i < correct
                                ? AppColors.success
                                : AppColors.error,
                          ),
                          shape: BoxShape.circle,
                          color: i < correct
                              ? AppColors.success.withValues(alpha: 0.4)
                              : AppColors.error.withValues(alpha: 0.4),
                        ),
                        child: Center(
                          child: Text(
                            "${i + 1}",
                            style: AppTypography.xpLabel(context).copyWith(
                              color: i < correct
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.sm.h),
              Divider(
                height: 1,
                color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
              ),
              SizedBox(height: AppSpacing.sm.h),
              Row(
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedClipboardCheck,
                    color: AppColors.accent,
                    size: 20.sp,
                  ),
                  SizedBox(width: AppSpacing.xs.w),
                  Expanded(
                    child: Text(
                      'battle.result.summary'.tr(),
                      style: AppTypography.bodyMedium(context)
                          .copyWith(color: AppColors.accent),
                    ),
                  ),
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowLeft01,
                    color: AppColors.accent,
                    size: 18.sp,
                  ),
                ],
              ),
            ],
          ),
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
            Image.asset(height: 40.w, width: 40.w, "assets/images/coin.webp"),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final bool passed;
  final int xpEarned;

  const _HeroCard({required this.passed, required this.xpEarned});

  @override
  Widget build(BuildContext context) {
    final color = passed ? AppColors.success : AppColors.error;
    final theme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Material(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          elevation: 4,
          child: Container(
            padding: EdgeInsets.all(AppSpacing.lg.r),
            decoration: BoxDecoration(
              color: theme.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                  style: AppTypography.screenTitle(context)
                      .copyWith(color: color),
                ),
                SizedBox(height: AppSpacing.xs.h),

                Text(
                  "+ $xpEarned",
                  style: AppTypography.screenTitle(context)
                      .copyWith(color: color),
                ),
                Text(
                  'battle.result.xp_points'.tr(),
                  style: AppTypography.cardTitle(context),
                ),
              ],
            ),
          ),
        ),
        if (passed) Lottie.asset('assets/animations/animation.json'),
      ],
    );
  }
}
