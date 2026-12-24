import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_avatar.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_utils.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/podium_animation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class LeaderBoardPodium extends StatelessWidget {
  final List<BatchEntryEntity> topThree;
  final String? currentUserId;
  final ValueChanged<BatchEntryEntity>? onTap;

  const LeaderBoardPodium({
    super.key,
    required this.topThree,
    this.currentUserId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final divider = Theme.of(context).dividerColor;
    final byRank = {for (final entry in topThree) entry.rn: entry};

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs.w,
        vertical: AppSpacing.md.h,
      ),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: divider.withValues(alpha: 0.7)),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: PodiumAnimation(
              delay: Duration(milliseconds: 500),
              child: _slot(byRank[2]),
            ),
          ),
          Expanded(
            child: PodiumAnimation(
              delay: Duration(milliseconds: 1200),
              child: _slot(byRank[1]),
            ),
          ),
          Expanded(
            child: PodiumAnimation(
              delay: Duration(milliseconds: 200),
              child: _slot(byRank[3]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slot(BatchEntryEntity? entry) {
    if (entry == null) return const Expanded(child: SizedBox.shrink());
    return _PodiumColumn(entry: entry, onTap: onTap);
  }
}

class _PodiumColumn extends StatelessWidget {
  final BatchEntryEntity entry;
  final ValueChanged<BatchEntryEntity>? onTap;

  const _PodiumColumn({required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isFirst = entry.rn == 1;
    final medal = medalColorForRank(entry.rn);
    final avatarSize = isFirst ? 82.r : 60.r;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null ? null : () => onTap!(entry),
      child: Padding(
        padding: EdgeInsets.only(top: isFirst ? 0 : 26.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              width: avatarSize + 24.w,
              height: avatarSize + (isFirst ? 24.h : 0),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  if (isFirst)
                    Positioned(
                      top: 0,
                      right: 15.w,
                      child: Transform.rotate(
                        angle: 0.4,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedCrown,
                          size: 28.sp,
                          color: kGoldMedal,
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    child: LeaderboardAvatar(
                      imageUrl: entry.avatarUrl,
                      name: entry.name,
                      size: avatarSize,
                      ringColor: medal,
                      ringWidth: isFirst ? 3.5.r : 3.r,
                    ),
                  ),
                  Positioned(
                    bottom: -8.h,
                    child: _RankBadge(rank: entry.rn, color: medal),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.cardTitle(context),
            ),
            SizedBox(height: 2.h),
            Text(
              '${formatNumber(entry.xp)} XP',
              maxLines: 1,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall(context).copyWith(
                fontSize: isFirst ? 12.5.sp : 11.sp,
                fontWeight: FontWeight.w700,
                color: isFirst
                    ? kGoldMedal
                    : theme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;
  final Color color;

  const _RankBadge({required this.rank, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Container(
      width: 24.r,
      height: 24.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: theme.surface, width: 2.r),
      ),
      child: Text('$rank', style: AppTypography.gameLabel(context)),
    );
  }
}
