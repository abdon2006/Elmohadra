import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/features/home/domain/entities/event_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

/// كارت إيفنت في القايمة: بانر كامل قصير وعليه العنوان وسهم التوسيع،
/// ولو مفتوح بيظهر تحته الوصف + شارة الحالة (وجزئيًا زر الفتح لو متاح).
class EventCard extends StatelessWidget {
  final EventEntity event;
  final bool isExpanded;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.event,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.md.r);

    return Material(
      color: theme.surface,
      elevation: 2,
      shadowColor: AppShadows.card.first.color,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 110.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(event.imageAsset, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.3, 1.0],
                        colors: [
                          Colors.transparent,
                          AppColors.darkBgPrimary.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 14.w,
                    end: 54.w,
                    bottom: 10.h,
                    child: Text(
                      event.titleKey,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle(context).copyWith(
                        fontSize: 24.sp,
                        height: 1.2,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 10.w,
                    bottom: 9.h,
                    child: _ExpandButton(isExpanded: isExpanded),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? _EventDetails(event: event)
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandButton extends StatelessWidget {
  final bool isExpanded;

  const _ExpandButton({required this.isExpanded});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.darkBgPrimary.withValues(alpha: 0.72),
        border: Border.all(
          color: AppColors.darkTextPrimary.withValues(alpha: 0.08),
        ),
      ),
      child: AnimatedRotation(
        turns: isExpanded ? 0.5 : 0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeInOutCubic,
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedArrowDown01,
          size: 18.sp,
          color: AppColors.darkTextPrimary,
        ),
      ),
    );
  }
}

class _EventDetails extends StatelessWidget {
  final EventEntity event;

  const _EventDetails({required this.event});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isAvailable = event.status == EventStatus.available;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 14.w, 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusChip(isAvailable: isAvailable),
          if (event.descriptionKey.isNotEmpty) ...[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              event.descriptionKey,
              style: AppTypography.bodySmall(context).copyWith(
                fontSize: 13.sp,
                height: 1.6,
                color: theme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ],
          if (event.onTap != null) ...[
            SizedBox(height: AppSpacing.md.h),
            AppButton(
              title: 'home.events.open'.tr(),
              onTap: event.onTap!,
              type: AppButtonType.primary,
              isLoading: false,
              height: 44.h,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isAvailable;

  const _StatusChip({required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : AppColors.accent;
    final label = isAvailable
        ? 'home.events.available'.tr()
        : 'home.events.coming_soon'.tr();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w + 2,
        vertical: AppSpacing.xs.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall(context).copyWith(
          fontSize: 11.sp,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
