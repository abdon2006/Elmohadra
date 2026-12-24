import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_avatar.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

Future<void> showStudentSheet(
  BuildContext context,
  BatchEntryEntity entry, {
  required bool isMe,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _StudentSheet(entry: entry, isMe: isMe),
  );
}

Future<void> showRulesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const _RulesSheet(),
  );
}

class _StudentSheet extends StatelessWidget {
  final BatchEntryEntity entry;
  final bool isMe;

  const _StudentSheet({required this.entry, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tier = tierForEntry(entry);
    final medal = medalColorForRank(entry.rn);

    return _SheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LeaderboardAvatar(
            imageUrl: entry.avatarUrl,
            name: entry.name,
            size: 92.r,
            ringColor: medal,
            ringWidth: 3.r,
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionTitle(context)
                      .copyWith(fontSize: 22.sp),
                ),
              ),
              if (isMe) ...[
                SizedBox(width: AppSpacing.sm.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.full.r),
                  ),
                  child: Text(
                    'home.leaderboard.you'.tr(),
                    style: AppTypography.bodySmall(context).copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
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
                fontSize: 12.sp,
                color: theme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: HugeIcons.strokeRoundedRanking,
                  label: 'home.leaderboard.list_rank'.tr(),
                  value: '#${entry.rn}',
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _StatTile(
                  icon: HugeIcons.strokeRoundedBolt,
                  label: 'home.leaderboard.list_xp'.tr(),
                  value: '${formatNumber(entry.xp)} XP',
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: HugeIcons.strokeRoundedArrowUpDouble,
                  label: 'home.leaderboard.list_level'.tr(),
                  value: '${entry.level}',
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _StatTile(
                  badgeAsset: tier.badgeAsset,
                  label: 'home.leaderboard.list_tier'.tr(),
                  value: tier.nameKey.tr(),
                  valueColor: isDark ? tier.color : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final List<List<dynamic>>? icon;
  final String? badgeAsset;
  final String label;
  final String value;
  final Color? valueColor;

  const _StatTile({
    this.icon,
    this.badgeAsset,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final tileColor = theme.onSurface.withValues(alpha: 0.1);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(AppRadius.md.r - 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (badgeAsset != null)
                Image.asset(badgeAsset!, width: 18.r, height: 18.r)
              else if (icon != null)
                HugeIcon(icon: icon!, size: 16.sp, color: AppColors.accent),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTypography.cardTitle(context)
                    .copyWith(color: AppColors.accent),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium(context).copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: valueColor ?? theme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesSheet extends StatelessWidget {
  const _RulesSheet();

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'home.leaderboard.rules_title'.tr(),
            style: AppTypography.sectionTitle(context)
                .copyWith(fontSize: 22.sp),
          ),
          SizedBox(height: AppSpacing.md.h),
          _RuleItem(
            icon: HugeIcons.strokeRoundedBolt,
            title: 'home.leaderboard.rules_xp_title'.tr(),
            subtitle: 'home.leaderboard.rules_xp_sub'.tr(),
          ),
          _RuleItem(
            icon: HugeIcons.strokeRoundedBalanceScale,
            title: 'home.leaderboard.rules_tie_title'.tr(),
            subtitle: 'home.leaderboard.rules_tie_sub'.tr(),
          ),
          _RuleItem(
            icon: HugeIcons.strokeRoundedUserGroup,
            title: 'home.leaderboard.rules_active_title'.tr(),
            subtitle: 'home.leaderboard.rules_active_sub'.tr(),
          ),
          _RuleItem(
            icon: HugeIcons.strokeRoundedSchool,
            title: 'home.leaderboard.rules_scope_title'.tr(),
            subtitle: 'home.leaderboard.rules_scope_sub'.tr(),
          ),
          SizedBox(height: AppSpacing.sm.h),
          AppButton(
            title: 'home.leaderboard.close'.tr(),
            onTap: () => Navigator.of(context).pop(),
            type: AppButtonType.primary,
            isLoading: false,
            height: 46.h,
          ),
        ],
      ),
    );
  }
}

class _RuleItem extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String title;
  final String subtitle;

  const _RuleItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.darkBgMuted.withValues(alpha: 0.65)
                  : AppColors.lightBgMuted,
            ),
            child: HugeIcon(icon: icon, size: 18.sp, color: AppColors.accent),
          ),
          SizedBox(width: AppSpacing.sm.w + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium(context).copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall(context).copyWith(
                    fontSize: 11.5.sp,
                    height: 1.5,
                    color: theme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetShell extends StatelessWidget {
  final Widget child;

  const _SheetShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg.r),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md.w,
                10.h,
                AppSpacing.md.w,
                AppSpacing.md.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: theme.onSurface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.full.r),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  child,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -10.h,
          left: -10.w,
          child: Transform.rotate(
            angle: -0.3,
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedProfile02,
              color: isDark
                  ? theme.onSurface.withValues(alpha: 0.035)
                  : theme.primary.withValues(alpha: 0.05),
              size: 180.sp,
            ),
          ),
        ),
      ],
    );
  }
}
