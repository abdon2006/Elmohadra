import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AppSectionTitle extends StatelessWidget {
  final String title;
  final String onTapTitle;
  final void Function() onTap;
  final Color? color;

  const AppSectionTitle({
    super.key,
    required this.onTapTitle,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Skeleton.leaf(
      child: Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
        child: Row(
          children: [
            Text(
              title,
              style: AppTypography.sectionTitle(context)
                  .copyWith(color: color ?? theme.onSurface),
            ),
            Spacer(),

            InkWell(
              splashColor: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              onTap: onTap,
              child: Skeleton.ignore(
                child: Ink(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm.r,
                    vertical: AppSpacing.xs.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                  ),
                  child: Text(
                    onTapTitle,
                    style: AppTypography.bodyMedium(context)
                        .copyWith(color: AppColors.accent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
