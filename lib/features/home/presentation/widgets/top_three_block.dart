import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class TopThreeBlock extends StatelessWidget {
  final List<BatchEntryEntity> topThree;

  const TopThreeBlock({super.key, required this.topThree});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark
        ? AppColors.darkTextMuted.withValues(alpha: 0.15)
        : AppColors.lightTextMuted.withValues(alpha: 0.15);
    final divider = isDark ? AppColors.darkDivider : AppColors.lightDivider;

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'home.top3_title'.tr(),
              style: AppTypography.sectionTitle(context)
                  .copyWith(color: AppColors.accent),
            ),
            SizedBox(height: AppSpacing.md.h),
            for (int i = 0; i < topThree.length; i++) ...[
              _TopThreeRow(entry: topThree[i], muted: muted),
              if (i < topThree.length - 1) Divider(height: 1, color: divider),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopThreeRow extends StatelessWidget {
  static const _gold = Color(0xFFFFC107);
  static const _silver = Color(0xFFC0C0C0);
  static const _bronze = Color(0xFFCD7F32);

  final BatchEntryEntity entry;
  final Color muted;

  const _TopThreeRow({required this.entry, required this.muted});

  bool get _isFirst => entry.rn == 1;

  Color get _rankColor => switch (entry.rn) {
    1 => _gold,
    2 => _silver,
    3 => _bronze,
    _ => AppColors.accent,
  };

  List<List<dynamic>> get _rankIcon => switch (entry.rn) {
    1 => HugeIcons.strokeRoundedAward01,
    2 => HugeIcons.strokeRoundedMedalSecondPlace,
    _ => HugeIcons.strokeRoundedMedalThirdPlace,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.sm.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              color: _isFirst ? _gold.withValues(alpha: 0.1) : null,
            ),
            child: HugeIcon(icon: _rankIcon, size: 24.sp, color: _rankColor),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: Text(
              entry.name,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardTitle(context).copyWith(
                color: _isFirst ? _gold : null,
                fontSize: _isFirst ? 24.sp : 16.sp,
              ),
            ),
          ),
          SizedBox(
            width: 64.w,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm.w,
                  vertical: AppSpacing.xs.h,
                ),
                decoration: BoxDecoration(
                  color: _isFirst ? _gold.withValues(alpha: 0.15) : muted,
                  borderRadius: BorderRadius.circular(AppRadius.sm.r),
                ),
                child: Text(
                  '${entry.xp}',
                  style: AppTypography.bodyMedium(context).copyWith(
                    color: _isFirst ? _gold : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
