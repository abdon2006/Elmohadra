import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class ScoringSheet extends StatelessWidget {
  const ScoringSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md.w,
              AppSpacing.sm.h,
              AppSpacing.md.w,
              AppSpacing.lg.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.full.r),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.lg.h),

                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(AppSpacing.sm.r),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.md.r),
                      ),
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedCalculator01,
                        color: AppColors.accent,
                        size: 22.sp,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'battle.scoring.title'.tr(),
                            style: AppTypography.sectionTitle(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md.h),

                _SheetSection(
                  icon: HugeIcons.strokeRoundedAiMagic,
                  color: AppColors.accent,
                  title: 'battle.scoring.xp_title'.tr(),
                  children: [
                    _Bullet('battle.scoring.xp_bullet_1'.tr()),
                    _ExampleRow('battle.scoring.xp_example'.tr()),
                    _Bullet('battle.scoring.xp_bullet_2'.tr()),
                  ],
                ),

                SizedBox(height: AppSpacing.sm.h),

                _SheetSection(
                  icon: HugeIcons.strokeRoundedCoinsDollar,
                  color: AppColors.warning,
                  title: 'battle.scoring.coins_title'.tr(),
                  children: [
                    _CoinRow(label: 'battle.scoring.coins_half'.tr(), amount: 10),
                    _CoinRow(label: 'battle.scoring.coins_80'.tr(), amount: 15),
                    _CoinRow(
                      label: 'battle.scoring.coins_perfect'.tr(),
                      amount: 25,
                    ),
                    _Note('battle.scoring.coins_note'.tr()),
                  ],
                ),

                SizedBox(height: AppSpacing.lg.h),

                AppButton(
                  title: 'battle.done'.tr(),
                  onTap: () => Navigator.of(context).pop(),
                  type: AppButtonType.primary,
                  isLoading: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetSection extends StatelessWidget {
  final List<List<dynamic>> icon;
  final Color color;
  final String title;
  final List<Widget> children;

  const _SheetSection({
    required this.icon,
    required this.color,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HugeIcon(icon: icon, color: color, size: 20.sp),
              SizedBox(width: AppSpacing.xs.w),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.cardTitle(context)
                      .copyWith(color: color),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          ...children,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;

  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.xs.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Container(
              width: 5.w,
              height: 5.w,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(child: Text(text, style: AppTypography.bodySmall(context))),
        ],
      ),
    );
  }
}

class _ExampleRow extends StatelessWidget {
  final String text;

  const _ExampleRow(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: AppSpacing.xs.h),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: AppSpacing.xs.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
      child: Text(
        'battle.scoring.example'.tr(namedArgs: {'text': text}),
        textAlign: TextAlign.start,
        style: AppTypography.bodySmall(context)
            .copyWith(color: AppColors.accent, fontSize: 13.sp),
      ),
    );
  }
}

class _CoinRow extends StatelessWidget {
  final String label;
  final int amount;

  const _CoinRow({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.bodySmall(context))),
          SizedBox(width: AppSpacing.sm.w),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm.w,
              vertical: 2.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.full.r),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              '+$amount',
              style: AppTypography.gameLabel(context)
                  .copyWith(color: AppColors.warning, fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;

  const _Note(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        HugeIcon(
          icon: HugeIcons.strokeRoundedInformationCircle,
          color: AppColors.warning,
          size: 16.sp,
        ),
        SizedBox(width: AppSpacing.xs.w),
        Expanded(
          child: Text(
            text,
            style: AppTypography.muted(context).copyWith(fontSize: 10.sp),
          ),
        ),
      ],
    );
  }
}
