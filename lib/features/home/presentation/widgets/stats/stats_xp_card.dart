import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:iconsax/iconsax.dart';

/// نسخة أوسع من `LevelCard` لشاشة الإحصائيات: المستوى + الكوينز + شريط XP
/// بأنيميشن + النسبة المئوية.
class StatsXpCard extends StatelessWidget {
  final HomeUserEntity user;

  const StatsXpCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = theme.onSurface.withValues(alpha: 0.6);
    final target = user.xpTarget;
    final progress = user.xpProgress;
    final percent = (progress * 100).round();

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      color: theme.surface,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            start: -16.w,
            bottom: -22.h,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: 0.3,
                child: Icon(
                  Iconsax.game,
                  size: 150.sp,
                  color: isDark
                      ? AppColors.onAccent.withValues(alpha: 0.05)
                      : AppColors.accent.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.md.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'home.level_label'.tr(
                          namedArgs: {'level': '${user.level}'},
                        ),
                        style: AppTypography.sectionTitle(context)
                            .copyWith(color: AppColors.accent),
                      ),
                    ),
                    _CoinsChip(coins: user.coins),
                  ],
                ),
                SizedBox(height: AppSpacing.sm.h + 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${user.xp}',
                      style: AppTypography.statNumber(context)
                          .copyWith(fontSize: 28.sp, height: 1.1),
                    ),
                    SizedBox(width: AppSpacing.xs.w + 2),
                    Text(
                      '/ $target XP',
                      style: AppTypography.bodyMedium(context)
                          .copyWith(color: muted),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm.h + 2),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.full.r),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 10.h,
                        backgroundColor: theme.onSurface.withValues(
                          alpha: 0.08,
                        ),
                        color: AppColors.accent,
                      ),
                    );
                  },
                ),
                SizedBox(height: AppSpacing.sm.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'home.xp_remaining'.tr(
                          namedArgs: {'remaining': '${user.xpRemaining}'},
                        ),
                        style: AppTypography.bodySmall(context)
                            .copyWith(color: muted),
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: AppTypography.bodySmall(context).copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinsChip extends StatelessWidget {
  final int coins;

  const _CoinsChip({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: AppSpacing.xs.h,
      ),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full.r),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedCoinsDollar,
            size: 18.sp,
            color: Colors.amber,
          ),
          SizedBox(width: AppSpacing.xs.w),
          Text(
            '$coins',
            style: AppTypography.questionText(context)
                .copyWith(color: Colors.amber, fontSize: 14.sp, height: 1.2),
          ),
        ],
      ),
    );
  }
}
