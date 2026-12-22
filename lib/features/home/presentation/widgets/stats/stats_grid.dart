import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

/// شبكة الأرقام (2×3): المعارك، الفوز، الخسارة، التعادل، نسبة الفوز،
/// وترتيب الدفعة. الأرقام بتعدّ لفوق أول ما الشاشة تفتح.
class StatsGrid extends StatelessWidget {
  final HomeUserEntity user;
  final int? batchRank;
  final int batchTotal;

  const StatsGrid({
    super.key,
    required this.user,
    required this.batchRank,
    required this.batchTotal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final muted = theme.onSurface.withValues(alpha: 0.55);

    final items = <_StatData>[
      _StatData(
        icon: HugeIcons.strokeRoundedAdventure,
        label: 'home.battles_sub'.tr(),
        value: user.totalBattles,
        color: AppColors.accent,
      ),
      _StatData(
        icon: HugeIcons.strokeRoundedAward01,
        label: 'home.stats.wins'.tr(),
        value: user.wonBattles,
        color: AppColors.success,
        valueColor: AppColors.success,
      ),
      _StatData(
        icon: HugeIcons.strokeRoundedSkull,
        label: 'home.stats.losses'.tr(),
        value: user.defeatBattles,
        color: AppColors.error,
        valueColor: AppColors.error,
      ),
      _StatData(
        icon: HugeIcons.strokeRoundedShield01,
        label: 'home.stats.draws'.tr(),
        value: user.drawBattles,
        color: muted,
        valueColor: muted,
      ),
      _StatData(
        icon: HugeIcons.strokeRoundedChart03,
        label: 'home.win_sub'.tr(),
        value: user.winRatePercent,
        suffix: '%',
        color: AppColors.warning,
      ),
      _StatData(
        icon: HugeIcons.strokeRoundedChessQueen,
        label: 'home.rank_sub'.tr(),
        text: _batchRankText(),
        color: Colors.amber,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'home.stats.numbers_title'.tr(),
          style: AppTypography.sectionTitle(context),
        ),
        SizedBox(height: AppSpacing.sm.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm.w + 2,
            mainAxisSpacing: AppSpacing.sm.h + 2,
            mainAxisExtent: 120.h,
          ),
          itemBuilder: (context, index) => AppAnimatedEntry(
            delay: Duration(milliseconds: (index * 2) + 50),
            child: _StatCard(data: items[index]),
          ),
        ),
      ],
    );
  }

  String _batchRankText() {
    final rank = batchRank ?? 0;
    if (rank <= 0) return '—';
    if (batchTotal > 0) {
      return 'home.stats.batch_rank_value'.tr(
        namedArgs: {'rank': '$rank', 'total': '$batchTotal'},
      );
    }
    return 'home.stats.batch_rank_solo'.tr(namedArgs: {'rank': '$rank'});
  }
}

class _StatData {
  final List<List<dynamic>> icon;
  final String label;
  final Color color;
  final Color? valueColor;
  final int? value;
  final String? suffix;
  final String? text;

  const _StatData({
    required this.icon,
    required this.label,
    required this.color,
    this.valueColor,
    this.value,
    this.suffix,
    this.text,
  });
}

class _StatCard extends StatelessWidget {
  final _StatData data;

  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final muted = theme.onSurface.withValues(alpha: 0.6);
    final valueStyle = AppTypography.statNumber(context).copyWith(
      fontSize: 24.sp,
      height: 1.1,
      color: data.valueColor ?? theme.onSurface,
    );

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      color: theme.surface,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -10.w,
            bottom: -12.h,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -0.2,
                child: HugeIcon(
                  icon: data.icon,
                  size: 64.sp,
                  color: theme.onSurface.withValues(alpha: 0.035),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.sm.w + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(AppSpacing.sm.r + 2.r),
                  decoration: BoxDecoration(
                    color: data.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                  ),
                  child: HugeIcon(
                    icon: data.icon,
                    size: 18.sp,
                    color: data.color,
                  ),
                ),
                const Spacer(),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: data.value != null
                      ? TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0,
                            end: data.value!.toDouble(),
                          ),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => Text(
                            '${value.round()}${data.suffix ?? ''}',
                            style: valueStyle,
                          ),
                        )
                      : Text(
                          data.text ?? '—',
                          maxLines: 1,
                          style: AppTypography.sectionTitle(context).copyWith(
                            fontSize: 22.sp,
                            height: 1.2,
                            color: data.valueColor ?? theme.onSurface,
                          ),
                        ),
                ),
                SizedBox(height: 2.h),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: muted, height: 1.2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
