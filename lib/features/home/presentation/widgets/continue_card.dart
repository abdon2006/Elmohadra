import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/features/home/domain/entities/home_last_file_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/ticket_shape_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ContinueCard extends StatelessWidget {
  final HomeLastFileEntity? lastFile;

  const ContinueCard({super.key, required this.lastFile});

  @override
  Widget build(BuildContext context) {
    final file = lastFile;

    return Material(
      elevation: 2,
      color: Theme.of(context).colorScheme.surface,
      shape: const TicketShapeBorder(),
      child: Stack(
        children: [
          if (file != null)
            Positioned(
              left: -AppSpacing.md.w,
              top: -AppSpacing.md.h,
              child: _FloatingSwordIcon(),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl.w,
              vertical: AppSpacing.md.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (file != null)
                  Text(
                    'home.continue_title'.tr(),
                    style: AppTypography.sectionTitle(context),
                  ),
                SizedBox(height: AppSpacing.sm.h),

                if (file == null) ...[
                  Text(
                    'home.continue_empty'.tr(),
                    style: AppTypography.sectionTitle(context)
                        .copyWith(color: AppColors.accent),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                ] else ...[
                  Text(
                    file.subjectTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.sectionTitle(context)
                        .copyWith(color: AppColors.accent),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                ],
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    title: file == null
                        ? 'home.start_new_button'.tr()
                        : 'home.continue_button'.tr(),
                    onTap: () => file != null
                        ? context.go(
                            '/subjects/${file.subjectId}/chapters',
                            extra: file.subjectTitle,
                          )
                        : context.go(AppRoutes.subjects),
                    type: AppButtonType.primary,
                    isLoading: false,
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

class _FloatingSwordIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Skeleton.ignore(
      child: Transform.rotate(
        angle: -0.3,

        child: Icon(
          Iconsax.gameboy,
          size: 120.sp,
          color: isDark
              ? AppColors.onAccent.withValues(alpha: 0.05)
              : AppColors.accent.withValues(alpha: 0.1),
        ),
      ),
    );
  }
}
