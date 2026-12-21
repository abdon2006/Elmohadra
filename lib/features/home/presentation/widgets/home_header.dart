import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeHeader extends StatelessWidget {
  final VoidCallback onNotificationTap;
  final HomeUserEntity user;

  const HomeHeader({
    required this.user,
    required this.onNotificationTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.symmetric(vertical: AppSpacing.md.h),
      child: Row(
        children: [
          _avatar(context),
          SizedBox(width: AppSpacing.md.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'home.welcome'.tr(namedArgs: {'name': user.name}),
                style: AppTypography.sectionTitle(context),
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                'home.college_year'.tr(
                  namedArgs: {
                    'college': user.collegeName,
                    'year': '${user.academicYear}',
                  },
                ),
                style: AppTypography.bodySmall(context),
              ),
            ],
          ),
          Spacer(),
          Skeleton.leaf(
            child: InkWell(
              onTap: onNotificationTap,
              splashColor: theme.onSurface.withValues(alpha: 0.05),
              customBorder: const CircleBorder(),
              child: Container(
                padding: EdgeInsets.all(AppSpacing.sm.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.onSurface.withValues(alpha: 0.05),
                ),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedBell,
                  size: 24,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(BuildContext context) {
    final size = 64.w;

    return Skeleton.leaf(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.accent, width: 1.5),
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          boxShadow: AppShadows.accent,
        ),
        alignment: Alignment.center,
        child: user.avatarImageUrl.isNotEmpty
            ? CircleAvatar(
                radius: size / 2,
                backgroundImage: NetworkImage(user.avatarImageUrl),
              )
            : Text(
                user.name.isNotEmpty ? user.name.substring(0, 1) : '?',
                style: AppTypography.statNumber(context),
              ),
      ),
    );
  }
}
