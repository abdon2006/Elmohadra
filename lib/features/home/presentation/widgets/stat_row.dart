import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:iconsax/iconsax.dart';
import 'package:skeletonizer/skeletonizer.dart';

class StatRow extends StatelessWidget {
  final int totalBattles;
  final int rankNumber;
  final int wonBattles;

  const StatRow({
    super.key,
    required this.totalBattles,
    required this.rankNumber,
    required this.wonBattles,
  });

  @override
  Widget build(BuildContext context) {
    // نسبة الفوز = won / total (مفيش قسم على صفر)
    final int winPercent = totalBattles > 0
        ? (wonBattles * 100 ~/ totalBattles)
        : 0;

    return Material(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      elevation: 2,
      child: Stack(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.md.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              color: Theme.of(context).colorScheme.surface,
            ),
            child: Row(
              children: [
                _statItem(
                  icon: HugeIcons.strokeRoundedSwords,
                  context: context,
                  label: 'home.battles_label'.tr(
                    namedArgs: {'count': '$totalBattles'},
                  ),
                  subLabel: 'home.battles_sub'.tr(),
                ),
                _divider(context),
                _statItem(
                  icon: HugeIcons.strokeRoundedMedal01,
                  context: context,
                  label: 'home.rank_label'.tr(
                    namedArgs: {'rank': '$rankNumber'},
                  ),
                  subLabel: 'home.rank_sub'.tr(),
                ),
                _divider(context),
                _statItem(
                  icon: HugeIcons.strokeRoundedCircleCheck,
                  context: context,
                  label: '$winPercent%',
                  subLabel: 'home.win_sub'.tr(),
                ),
              ],
            ),
          ),
          Positioned(
            right: -AppSpacing.md.w,
            top: -AppSpacing.md.h,
            child: _FloatingIcon(),
          ),
        ],
      ),
    );
  }
}

Widget _statItem({
  required List<List<dynamic>> icon,
  required BuildContext context,
  required String label,
  required String subLabel,
}) {
  return Expanded(
    child: Column(
      children: [
        Skeleton.ignore(
          child: HugeIcon(icon: icon, size: 24.sp, color: AppColors.accent),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Text(label, style: AppTypography.statNumber(context)),
        SizedBox(height: AppSpacing.xs.h),
        Text(subLabel, style: AppTypography.bodySmall(context)),
      ],
    ),
  );
}

Widget _divider(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Container(
    height: 48.h,
    width: 2.w,
    margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs.h),
    color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
  );
}

class _FloatingIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Skeleton.ignore(
      child: Transform.rotate(
        angle: -0.3,
        child: Icon(
          Iconsax.medal_star,
          size: 150.sp,
          color: isDark
              ? AppColors.onAccent.withValues(alpha: 0.05)
              : AppColors.accent.withValues(alpha: 0.1),
        ),
      ),
    );
  }
}
