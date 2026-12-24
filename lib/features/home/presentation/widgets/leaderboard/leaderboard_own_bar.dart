import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_avatar.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class LeaderboardOwnBar extends StatelessWidget {
  final BatchEntryEntity own;
  final int? gapToAbove;
  final VoidCallback? onTap;

  const LeaderboardOwnBar({
    super.key,
    required this.own,
    this.gapToAbove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isTop = own.rn == 1;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding.w),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.sm.r),
                  ),
                  child: Text(
                    '#${own.rn}',
                    style: TextStyle(
                      fontFamily: 'Bungee',
                      fontSize: 12.sp,
                      height: 1.2,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                LeaderboardAvatar(
                  imageUrl: own.avatarUrl,
                  name: own.name,
                  size: 36.r,
                  ringColor: AppColors.accent,
                  ringWidth: 1.5.r,
                ),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        own.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMedium(context).copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: theme.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          if (!isTop) ...[
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedArrowUp02,
                              size: 12.sp,
                              color: AppColors.accent,
                            ),
                            SizedBox(width: 2.w),
                          ],
                          Flexible(
                            child: Text(
                              isTop
                                  ? 'home.leaderboard.you_are_top'.tr()
                                  : gapToAbove != null
                                  ? 'home.leaderboard.remaining_xp'.tr(
                                      namedArgs: {
                                        'xp': formatNumber(gapToAbove!),
                                        'rank': '${own.rn - 1}',
                                      },
                                    )
                                  : '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall(context).copyWith(
                                fontSize: 10.5.sp,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                                color: isTop
                                    ? AppColors.success
                                    : AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatNumber(own.xp),
                      style: TextStyle(
                        fontFamily: 'Bungee',
                        fontSize: 13.sp,
                        height: 1.2,
                        color: theme.onSurface,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'XP',
                      style: AppTypography.bodySmall(context).copyWith(
                        fontSize: 8.5.sp,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: theme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
