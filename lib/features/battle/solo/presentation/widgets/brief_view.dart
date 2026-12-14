import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_duration.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/core/widgets/app_divider.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:elmohadra/features/battle/solo/presentation/widgets/scoring_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class BriefView extends StatelessWidget {
  final String title;
  final int questionsCount;
  final VoidCallback onStart;
  final VoidCallback onFriend;

  const BriefView({
    super.key,
    required this.title,
    required this.questionsCount,
    required this.onStart,
    required this.onFriend,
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
            AppPageHeader(title: title),
            appDivider(isDark: isDark),
            SizedBox(height: AppSpacing.xl.h),
            Text(
              '$questionsCount',
              textAlign: TextAlign.center,
              style: AppTypography.statNumber(context)
                  .copyWith(fontSize: 64.sp, height: 1),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              'battle.brief.questions_count'.tr(),
              textAlign: TextAlign.center,
              style: AppTypography.sectionTitle(context),
            ),
            const Spacer(),
            _RulesCard(questionsCount: questionsCount),
            SizedBox(height: AppSpacing.md.h),
            const _VerifiedBadge(),
            const Spacer(),
            AppButton(
              // isDisabled: true,
              title: 'battle.brief.start'.tr(),
              onTap: onStart,
              type: AppButtonType.primary,
              isLoading: false,
            ),
            SizedBox(height: AppSpacing.sm.h),
            AppButton(
              // isDisabled: true,
              title: 'battle.brief.with_friend'.tr(),
              onTap: onFriend,
              type: AppButtonType.secondary,
              isLoading: false,
              isNew: true,
            ),
            SizedBox(height: AppSpacing.xl.h),
          ],
        ),
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  final int questionsCount;

  const _RulesCard({required this.questionsCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final rules = [
      'battle.brief.rule_full'.tr(namedArgs: {'count': '$questionsCount'}),
      'battle.brief.rule_timed'.tr(),
      'battle.brief.rule_answers'.tr(),
      'battle.brief.rule_pass'.tr(),
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: theme.surface.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: theme.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'battle.brief.rules_title'.tr(),
                  style: AppTypography.sectionTitle(context),
                ),
              ),
              HugeIcon(
                icon: HugeIcons.strokeRoundedBookOpen02,
                color: AppColors.accent,
                size: 24.sp,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          for (final rule in rules)
            Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Container(
                      width: 5.w,
                      height: 5.w,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: Text(rule, style: AppTypography.bodySmall(context)),
                  ),
                ],
              ),
            ),
          Divider(
            color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
          ),
          _ScoringRow(
            onTap: () => showModalBottomSheet(
              sheetAnimationStyle: AnimationStyle(
                duration: AppDuration.slow,
                curve: Curves.easeInOut,
                reverseCurve: Curves.easeInOut,
              ),
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              context: context,
              builder: (_) => ScoringSheet(),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.w,
          vertical: AppSpacing.xs.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.full.r),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedCheckmarkCircle02,
              color: AppColors.success,
              size: 18.sp,
            ),
            SizedBox(width: AppSpacing.xs.w),
            Text(
              'battle.brief.verified'.tr(),
              style: AppTypography.bodyMedium(context)
                  .copyWith(color: AppColors.success),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoringRow extends StatelessWidget {
  final VoidCallback onTap;

  const _ScoringRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
          child: Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedInformationCircle,
                color: AppColors.accent,
                size: 20.sp,
              ),
              SizedBox(width: AppSpacing.xs.w),
              Expanded(
                child: Text(
                  'إزاي بنحسب الـ XP والكوينز؟',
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
        ),
      ),
    );
  }
}
