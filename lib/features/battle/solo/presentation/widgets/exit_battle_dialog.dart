import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class ExitBattleDialog extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const ExitBattleDialog({
    super.key,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.lg.w),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg.w),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: EdgeInsets.all(AppSpacing.md.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.error.withValues(alpha: 0.12),
                ),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedDoorOpen,
                  color: AppColors.error,
                  size: 28.sp,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md.h),
            Text(
              'battle.exit.title'.tr(),
              textAlign: TextAlign.center,
              style: AppTypography.sectionTitle(context),
            ),
            SizedBox(height: AppSpacing.xs.h),
            Text(
              'battle.exit.desc'.tr(),
              textAlign: TextAlign.center,
              style: AppTypography.muted(context),
            ),
            SizedBox(height: AppSpacing.lg.h),
            AppButton(
              title: 'battle.exit.confirm'.tr(),
              onTap: onConfirm,
              type: AppButtonType.primary,
              isLoading: false,
              icon: HugeIcons.strokeRoundedLogout01,
            ),
            SizedBox(height: AppSpacing.sm.h),
            AppButton(
              title: 'battle.exit.cancel'.tr(),
              onTap: onCancel,
              type: AppButtonType.secondary,
              isLoading: false,
            ),
          ],
        ),
      ),
    );
  }
}
