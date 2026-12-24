import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_avatar.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LeaderboardRow extends StatelessWidget {
  static const double height = 64;

  final BatchEntryEntity entry;
  final bool isMe;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  const LeaderboardRow({
    super.key,
    required this.entry,
    required this.isMe,
    required this.isFirst,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final divider = Theme.of(context).dividerColor;
    final tier = tierForEntry(entry);

    final baseColor = theme.surface;
    final rowColor = isMe
        ? Color.alphaBlend(AppColors.accent.withValues(alpha: 0.10), baseColor)
        : baseColor;

    final radius = BorderRadius.vertical(
      top: isFirst ? Radius.circular(AppRadius.md.r) : Radius.zero,
      bottom: isLast ? Radius.circular(AppRadius.md.r) : Radius.zero,
    );

    return Material(
      color: rowColor,
      elevation: isFirst ? 2 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              height: height.h,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28.w,
                      child: Text(
                        '${entry.rn}',
                        textAlign: TextAlign.center,
                        style: AppTypography.questionText(context),
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs.w + 2),
                    LeaderboardAvatar(
                      imageUrl: entry.avatarUrl,
                      name: entry.name,
                      size: 48.r,
                      ringColor: isMe
                          ? AppColors.accent
                          : theme.onSurface.withValues(alpha: 0.12),
                      ringWidth: 1.5.r,
                    ),
                    SizedBox(width: AppSpacing.sm.w + 2),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  entry.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.cardTitle(context),
                                ),
                              ),
                              if (isMe) ...[
                                SizedBox(width: AppSpacing.xs.w + 2),
                                const _MeChip(),
                              ],
                            ],
                          ),
                          if (entry.nickname.trim().isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              '@${entry.nickname.trim()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.muted(context).copyWith(
                                color: isMe
                                    ? AppColors.accent.withValues(alpha: 0.75)
                                    : theme.onSurface.withValues(alpha: 0.45),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs.w + 2),
                    Image.asset(
                      tier.badgeAsset,
                      width: 36.r,
                      height: 36.r,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Text(
                      "${formatNumber(entry.xp)} XP",
                      style: AppTypography.bodyMedium(context).copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: isMe
                            ? AppColors.accent
                            : theme.onSurface.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isLast)
              Divider(
                height: 1,
                thickness: 1,
                indent: 48.w,
                endIndent: 12.w,
                color: divider.withValues(alpha: 0.55),
              ),
          ],
        ),
      ),
    );
  }
}

class _MeChip extends StatelessWidget {
  const _MeChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.full.r),
      ),
      child: Text(
        'home.leaderboard.you'.tr(),
        style: AppTypography.bodySmall(context).copyWith(
          fontSize: 9.sp,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
