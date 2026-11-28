import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

/// The fight at the end of a chapter. It sits under the files and stays closed
/// until every one of them is finished.
class BossCard extends StatelessWidget {
  final String title;
  final int winConditionPercentage;
  final bool isUnlocked;
  final int filesCount;
  final int completedCount;
  final VoidCallback onTap;

  const BossCard({
    super.key,
    required this.title,
    required this.winConditionPercentage,
    required this.isUnlocked,
    required this.filesCount,
    required this.completedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final remaining = filesCount - completedCount;

    return Material(
      color: scheme.surface,
      elevation: 1,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          border: Border.all(
            color: isUnlocked
                ? AppColors.accent
                : scheme.onSurface.withValues(alpha: 0.12),
            width: 2,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm.w,
                      vertical: AppSpacing.xs.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.sm.r),
                      color: isUnlocked
                          ? AppColors.accent
                          : scheme.onSurface.withValues(alpha: 0.08),
                    ),
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedSwords,
                          size: 14.sp,
                          color: isUnlocked ? AppColors.onAccent : muted,
                        ),
                        SizedBox(width: AppSpacing.xs.w),
                        Text(
                          'content.boss.badge'.tr(),
                          style: AppTypography.bodySmall(context).copyWith(
                            color: isUnlocked ? AppColors.onAccent : muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacer(),
                  HugeIcon(
                    icon: isUnlocked
                        ? HugeIcons.strokeRoundedSword01
                        : HugeIcons.strokeRoundedLock,
                    size: 18.sp,
                    color: isUnlocked ? AppColors.accent : muted,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm.h),
              Text(title, style: AppTypography.sectionTitle(context)),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                isUnlocked
                    ? 'content.boss.win_condition'.tr(
                        namedArgs: {'percent': '$winConditionPercentage'},
                      )
                    : remaining == 1
                    ? 'content.boss.remaining_one'.tr()
                    : 'content.boss.remaining_many'.tr(
                        namedArgs: {'count': '$remaining'},
                      ),
                style: AppTypography.muted(context),
              ),
              SizedBox(height: AppSpacing.md.h),
              AppButton(
                title: isUnlocked
                    ? 'content.boss.start'.tr()
                    : 'content.boss.locked'.tr(),
                onTap: onTap,
                type: AppButtonType.primary,
                isLoading: false,
                isDisabled: !isUnlocked,
                icon: HugeIcons.strokeRoundedSword01,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
