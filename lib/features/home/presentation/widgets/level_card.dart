import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:skeletonizer/skeletonizer.dart';

class LevelCard extends StatelessWidget {
  final HomeUserEntity user;

  const LevelCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final int target = 50 * (user.level + 1) * user.level;
    double progress = 0.0;
    if (target > 0) {
      final double ratio = user.xp / target;
      progress = ratio < 0 ? 0.0 : (ratio > 1 ? 1.0 : ratio);
    }
    int remaining = target - user.xp;
    if (remaining < 0) remaining = 0;
    if (remaining > target) remaining = target;
    final theme = Theme.of(context).colorScheme;
    return Material(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          color: theme.surface,
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'home.level_label'.tr(
                      namedArgs: {'level': '${user.level}'},
                    ),
                    style: AppTypography.sectionTitle(context)
                        .copyWith(color: AppColors.accent),
                  ),
                  const Spacer(),
                  Spacer(),
                  Row(
                    children: [
                      Skeleton.ignore(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedCoinsDollar,
                          color: Colors.amber,
                          size: 24.sp,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs.w),
                      Text(
                        '${user.coins}',
                        style: AppTypography.questionText(context)
                            .copyWith(color: Colors.amber),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm.h),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                    value: value,
                    minHeight: 8.h,
                    backgroundColor: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: 0.1),
                    color: AppColors.accent,
                  );
                },
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                'home.xp_label'.tr(
                  namedArgs: {'xp': '${user.xp}', 'target': '$target'},
                ),
                style: AppTypography.bodySmall(context)
                    .copyWith(color: AppColors.accent),
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                'home.xp_remaining'.tr(namedArgs: {'remaining': '$remaining'}),
                style: AppTypography.bodySmall(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
