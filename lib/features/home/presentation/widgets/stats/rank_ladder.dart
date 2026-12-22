import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/presentation/constants/rank_tiers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

/// سلّم الرانات الستة: الرانك الحالي عليه إطار الأكسنت + «أنت هنا»،
/// اللي عدّيته عليه ✓، واللي لسه قدامه باهت ومقفول، وتحته الرانك الجاي.
class RankLadder extends StatelessWidget {
  final int currentIndex;

  const RankLadder({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final current = currentIndex.clamp(0, RankTier.all.length - 1);
    final next = current < RankTier.all.length - 1
        ? RankTier.all[current + 1]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'home.stats.ladder_title'.tr(),
          style: AppTypography.sectionTitle(context),
        ),
        SizedBox(height: AppSpacing.sm.h),
        Material(
          elevation: 2,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          color: theme.surface,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xs.w,
              vertical: AppSpacing.md.h,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / RankTier.all.length;
                const nodeBoxHeight = 64.0;

                return Stack(
                  children: [
                    // الخط الواصل بين المراكز (خلف العقد).
                    Positioned(
                      top: (nodeBoxHeight / 2 - 1).h,
                      left: itemWidth / 2,
                      right: itemWidth / 2,
                      child: Row(
                        children: [
                          for (int i = 0; i < RankTier.all.length - 1; i++)
                            Expanded(
                              child: Container(
                                height: 2.h,
                                color: i < current
                                    ? AppColors.accent.withValues(alpha: 0.85)
                                    : theme.onSurface.withValues(alpha: 0.1),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < RankTier.all.length; i++)
                          Expanded(
                            child: _RankNode(
                              tier: RankTier.all[i],
                              nodeBoxHeight: nodeBoxHeight,
                              isCurrent: i == current,
                              isPassed: i < current,
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        SizedBox(height: AppSpacing.sm.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(
              icon: next != null
                  ? HugeIcons.strokeRoundedArrowUp02
                  : HugeIcons.strokeRoundedCrown,
              size: 14.sp,
              color: AppColors.accent,
            ),
            SizedBox(width: AppSpacing.xs.w),
            Flexible(
              child: Text(
                next != null
                    ? 'home.stats.next_rank'.tr(
                        namedArgs: {
                          'rank': next.nameKey.tr(),
                          'level': '${next.minLevel}',
                        },
                      )
                    : 'home.stats.max_rank'.tr(),
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall(context)
                    .copyWith(color: theme.onSurface.withValues(alpha: 0.6)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RankNode extends StatelessWidget {
  final RankTier tier;
  final double nodeBoxHeight;
  final bool isCurrent;
  final bool isPassed;

  const _RankNode({
    required this.tier,
    required this.nodeBoxHeight,
    required this.isCurrent,
    required this.isPassed,
  });

  bool get _isLocked => !isCurrent && !isPassed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final muted = theme.onSurface.withValues(alpha: 0.6);
    final nodeSize = isCurrent ? 56.w : 46.w;

    final circle = Container(
      width: nodeSize,
      height: nodeSize,
      padding: EdgeInsets.all(isCurrent ? 9.w : 8.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _isLocked
            ? theme.onSurface.withValues(alpha: 0.05)
            : tier.color.withValues(alpha: isCurrent ? 0.18 : 0.12),
        border: Border.all(
          color: isCurrent
              ? AppColors.accent
              : _isLocked
              ? theme.onSurface.withValues(alpha: 0.08)
              : tier.color.withValues(alpha: 0.35),
          width: isCurrent ? 2 : 1,
        ),
        boxShadow: isCurrent ? AppShadows.accent : null,
      ),
      child: _badge(),
    );

    return Column(
      children: [
        SizedBox(
          height: nodeBoxHeight.h,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: isCurrent ? 0.7 : 1.0, end: 1.0),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: SizedBox(
                width: nodeSize,
                height: nodeSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    circle,
                    if (isPassed)
                      PositionedDirectional(
                        end: -1.w,
                        bottom: -1.h,
                        child: Container(
                          width: 18.w,
                          height: 18.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.success,
                            border: Border.all(
                              color: theme.surface,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedCheck,
                            size: 10.sp,
                            color: AppColors.onAccent,
                          ),
                        ),
                      ),
                    if (_isLocked)
                      PositionedDirectional(
                        end: -1.w,
                        bottom: -1.h,
                        child: Container(
                          width: 17.w,
                          height: 17.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.surface,
                            border: Border.all(
                              color: theme.onSurface.withValues(alpha: 0.1),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedLockKeyhole,
                            size: 9.sp,
                            color: muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xs.h + 2),
        Text(
          tier.nameKey.tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.cardTitle(context).copyWith(
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: isCurrent
                ? theme.onSurface
                : _isLocked
                ? muted
                : theme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        SizedBox(height: 1.h),
        Text(
          tier.rangeLabel,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall(context).copyWith(
            fontSize: 9.sp,
            height: 1.2,
            color: muted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(height: AppSpacing.xs.h + 1),
        SizedBox(
          height: 24.h,
          child: isCurrent
              ? Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.full.r),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'home.stats.you_are_here'.tr(),
                      maxLines: 1,
                      style: AppTypography.bodySmall(context).copyWith(
                        fontSize: 10.sp,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onAccent,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ],
    );
  }

  Widget _badge() {
    final image = Image.asset(tier.badgeAsset, fit: BoxFit.contain);
    if (!_isLocked) {
      return isPassed ? Opacity(opacity: 0.92, child: image) : image;
    }
    return Opacity(
      opacity: 0.5,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0, //
          0, 0, 0, 1, 0, //
        ]),
        child: image,
      ),
    );
  }
}
