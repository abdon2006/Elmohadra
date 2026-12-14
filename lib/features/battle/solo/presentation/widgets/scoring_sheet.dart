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
                            'إزاي بنحسب؟',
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
                  title: 'نقاط الخبرة',
                  children: const [
                    _Bullet(
                      'كل سؤال بيحسبلك الثواني اللي فاضلة من وقته يعني كل ما تجاوب أسرع، تكسب أكتر.',
                    ),
                    _ExampleRow('30 ثانية − 18 جاوبت فيها = +12 XP'),
                    _Bullet(
                      'اللي بيتضاف لرصيدك هو الفرق عن أحسن أداء ليك في نفس الباتل. لو جبت أقل من اللي جبته قبل كده او زيه، فمفيش إضافة.',
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm.h),

                _SheetSection(
                  icon: HugeIcons.strokeRoundedCoinsDollar,
                  color: AppColors.warning,
                  title: 'الكوينز',
                  children: const [
                    _CoinRow(label: 'عدّيت نص الأسئلة', amount: 10),
                    _CoinRow(label: 'جبت 80% أو أكتر', amount: 15),
                    _CoinRow(label: 'كل الأسئلة صح', amount: 25),
                    _Note(
                      'كل درجة مرة واحدة لكل باتل يعني أقصي حاجة 50 كوين تقدر تكسبهم في الباتل.',
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.lg.h),

                AppButton(
                  title: 'تمام',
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
        "مثال : $text",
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
