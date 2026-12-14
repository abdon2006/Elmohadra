import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_duration.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

enum AppButtonType { primary, secondary, outline }

class AppButton extends StatefulWidget {
  final String title;
  final void Function() onTap;
  final AppButtonType type;
  final bool isLoading;
  final List<List<dynamic>>? icon;
  final double? width;
  final double? height;
  final bool? isDisabled;
  final bool? isNew;

  const AppButton({
    super.key,
    required this.title,
    required this.onTap,
    required this.type,
    required this.isLoading,
    this.icon,
    this.width,
    this.height,
    this.isDisabled = false,
    this.isNew = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isDisabled = widget.isLoading || widget.isDisabled!;
    final bool isPrimary = widget.type == AppButtonType.primary;
    final bool isOutline = widget.type == AppButtonType.outline;
    final bool isNew = widget.isNew ?? false;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration: AppDuration.normal,
          curve: Curves.easeInCubic,
          width: widget.width ?? double.infinity,
          height: widget.height ?? 50.h,
          child: ElevatedButton(
            onPressed: isDisabled ? null : widget.onTap,

            style: ElevatedButton.styleFrom(
              backgroundColor: isPrimary
                  ? AppColors.accent
                  : (isOutline
                        ? Colors.transparent
                        : AppColors.darkBgMuted.withValues(alpha: 0.9)),
              foregroundColor: isPrimary
                  ? AppColors.onAccent
                  : AppColors.darkTextPrimary,
              disabledBackgroundColor: isPrimary
                  ? AppColors.accent.withValues(alpha: 0.4)
                  : AppColors.darkBgMuted.withValues(alpha: 0.4),
              elevation: isPrimary ? 4 : 0,
              shadowColor: isPrimary
                  ? AppColors.accent.withValues(alpha: 0.3)
                  : Colors.transparent,
              side: isOutline
                  ? const BorderSide(color: AppColors.darkDivider, width: 1.5)
                  : BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: widget.isLoading
                ? SizedBox(
                    height: 22.w,
                    width: 22.w,
                    child: AppLoadingIndicator(),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        HugeIcon(
                          icon: widget.icon!,
                          size: 18.sp,
                          color: isDisabled
                              ? isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted
                              : isPrimary
                              ? AppColors.onAccent
                              : AppColors.accent,
                        ),
                        SizedBox(width: AppSpacing.sm.w),
                      ],
                      AnimatedDefaultTextStyle(
                        duration: AppDuration.normal,
                        curve: Curves.easeInCubic,
                        style: AppTypography.cardTitle(context).copyWith(
                          color: isPrimary
                              ? isDisabled
                                    ? isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted
                                    : AppColors.onAccent
                              : AppColors.darkTextPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                        child: Text(widget.title),
                      ),
                    ],
                  ),
          ),
        ),
        if (isNew)
          Positioned(
            left: 12.w,
            child: Material(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              elevation: 2,
              shadowColor: isDark ? AppColors.onAccent : AppColors.accent,
              child: Container(
                padding: EdgeInsets.all(AppSpacing.sm.r),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                  color: isDark ? AppColors.onAccent : AppColors.accent,
                ),
                child: Text(
                  "جديد !!",
                  style: AppTypography.cardTitle(context).copyWith(
                    color: isDark ? AppColors.accent : AppColors.onAccent,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
