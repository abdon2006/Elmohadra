import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

/// One shared body for the error and empty states of a screen: an icon, a line
/// that says what happened, and an optional action. Kept in core so every
/// screen answers "what happened" the same way.
class AppStateMessage extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String title;
  final String? subtitle;
  final String? actionTitle;
  final VoidCallback? onAction;

  const AppStateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionTitle,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? theme.onSurface : theme.primary;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.md.sp),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: 0.06),
              ),
              child: HugeIcon(
                icon: icon,
                size: 40.sp,
                color: primary.withValues(alpha: 0.55),
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.sectionTitle(context),
            ),
            if (subtitle != null) ...[
              SizedBox(height: AppSpacing.xs.h),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppTypography.muted(context),
              ),
            ],
            if (actionTitle != null) ...[
              SizedBox(height: AppSpacing.md.h),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(foregroundColor: AppColors.accent),
                child: Text(
                  actionTitle!,
                  style: AppTypography.bodyMedium(context)
                      .copyWith(color: AppColors.accent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
