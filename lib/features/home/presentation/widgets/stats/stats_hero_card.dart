import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:elmohadra/features/home/presentation/constants/rank_tiers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:iconsax/iconsax.dart';

/// كارت الهيرو في شاشة الإحصائيات: الأفاتار بحلقة تقدّم الـ XP، بادج الرانك
/// الحالي، الاسم والنيك نيم، الرانك + المستوى، وسطر الكلية والسنة.
class StatsHeroCard extends StatelessWidget {
  final HomeUserEntity user;
  final RankTier rank;

  const StatsHeroCard({super.key, required this.user, required this.rank});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = theme.onSurface.withValues(alpha: 0.6);

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      color: theme.surface,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 230.w,
            bottom: -26.h,

            child: IgnorePointer(
              child: Transform.rotate(
                angle: 0.3,
                child: Icon(
                  Iconsax.medal_star,
                  size: 150.sp,
                  color: isDark
                      ? AppColors.onAccent.withValues(alpha: 0.04)
                      : AppColors.accent.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md.w,
              vertical: AppSpacing.lg.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _HeroAvatar(user: user, rank: rank, isDark: isDark),
                SizedBox(height: AppSpacing.md.h),
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionTitle(context)
                      .copyWith(fontSize: 24.sp, height: 1.3),
                ),
                if (user.nickname.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    '@${user.nickname}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall(context)
                        .copyWith(color: muted),
                  ),
                ],
                SizedBox(height: AppSpacing.sm.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _InfoPill(label: rank.nameKey.tr(), color: rank.color),
                    SizedBox(width: AppSpacing.sm.w),
                    _InfoPill(
                      label: 'home.level_label'.tr(
                        namedArgs: {'level': '${user.level}'},
                      ),
                      color: AppColors.accent,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedGraduationCap,
                      size: 14.sp,
                      color: muted,
                    ),
                    SizedBox(width: AppSpacing.xs.w),
                    Flexible(
                      child: Text(
                        'home.college_year'.tr(
                          namedArgs: {
                            'college': user.collegeName,
                            'year': '${user.academicYear}',
                          },
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall(context)
                            .copyWith(color: muted),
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

class _HeroAvatar extends StatelessWidget {
  final HomeUserEntity user;
  final RankTier rank;
  final bool isDark;

  const _HeroAvatar({
    required this.user,
    required this.rank,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final progress = user.xpProgress;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return SizedBox(
          width: 98.w,
          height: 98.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 4.w,
                  strokeCap: StrokeCap.round,
                  color: AppColors.accent,
                  backgroundColor: theme.onSurface.withValues(alpha: 0.1),
                ),
              ),
              child!,
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? AppColors.darkBgPrimary : theme.surface,
                    border: Border.all(color: rank.color, width: 1.5),
                    boxShadow: AppShadows.subtle,
                  ),
                  child: Image.asset(rank.badgeAsset, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        );
      },
      child: _AvatarFace(user: user),
    );
  }
}

class _AvatarFace extends StatelessWidget {
  final HomeUserEntity user;

  const _AvatarFace({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final size = 78.w;
    final hasImage = user.avatarImageUrl.isNotEmpty;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primary.withValues(alpha: 0.2),
        image: hasImage
            ? DecorationImage(
                image: NetworkImage(user.avatarImageUrl),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: hasImage
          ? null
          : Text(
              user.name.isNotEmpty ? user.name.substring(0, 1) : '?',
              style: AppTypography.statNumber(context)
                  .copyWith(fontSize: 28.sp),
            ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w + 2,
        vertical: AppSpacing.xs.h + 1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.full.r),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall(context)
            .copyWith(color: color, fontWeight: FontWeight.w700, height: 1.2),
      ),
    );
  }
}
