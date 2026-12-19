import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/features/auth/presentation/widgets/college_picker_widget.dart';
import 'package:elmohadra/features/colleges/presentation/cubits/college_cubit.dart';
import 'package:elmohadra/features/colleges/presentation/cubits/college_cubit_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UniInfoScreen extends StatefulWidget {
  final VoidCallback? onChanged;

  const UniInfoScreen({super.key, this.onChanged});

  @override
  State<UniInfoScreen> createState() => UniInfoScreenState();
}

class UniInfoScreenState extends State<UniInfoScreen> {
  String? selectedCollegeId;
  int? selectedAcademicYear;
  String? _academicYearError;

  List<int> academicYears = [1, 2, 3, 4];

  @override
  void initState() {
    super.initState();
    context.read<CollegeCubit>().loadColleges();
  }

  bool validateInputs() {
    setState(() {
      _academicYearError = null;

      if (selectedAcademicYear == null) {
        _academicYearError = '';
      }
    });
    return _academicYearError == null;
  }

  bool isDisabled() =>
      selectedCollegeId == null || selectedAcademicYear == null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppAnimatedEntry(
            delay: Duration(milliseconds: 100),
            child: Text(
              "signup.step3.title".tr(),
              style: AppTypography.screenTitle(context)
                  .copyWith(fontSize: 32.sp),
            ),
          ),
          AppAnimatedEntry(
            delay: Duration(milliseconds: 300),
            child: Text(
              "signup.step3.subtitle".tr(),
              style: AppTypography.muted(context).copyWith(fontSize: 16.sp),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppAnimatedEntry(
                  delay: Duration(milliseconds: 600),
                  child: Text(
                    "signup.step3.college_label".tr(),
                    style: AppTypography.sectionTitle(context),
                  ),
                ),
                SizedBox(height: AppSpacing.sm.h),
                BlocBuilder<CollegeCubit, CollegeCubitState>(
                  builder: (_, state) {
                    if (state.colleges.isNotEmpty) {
                      return CollegePicker(
                        colleges: state.colleges,
                        selectedCollegeId: selectedCollegeId,
                        onCollegeSelected: (collegeId) {
                          setState(() {
                            selectedCollegeId = collegeId;
                          });
                          widget.onChanged?.call();
                        },
                      );
                    }
                    return SizedBox();
                  },
                ),
                SizedBox(height: AppSpacing.lg.h),

                AppAnimatedEntry(
                  delay: Duration(milliseconds: 600),
                  child: Text(
                    "signup.step3.year_label".tr(),
                    style: AppTypography.sectionTitle(context),
                  ),
                ),
                SizedBox(height: AppSpacing.sm.h),

                Wrap(
                  spacing: AppSpacing.sm.w,
                  runSpacing: AppSpacing.lg.h,
                  children: academicYears.map((year) {
                    final isSelected = selectedAcademicYear == year;
                    return AppAnimatedEntry(
                      delay: Duration(milliseconds: (year + 7) * 100),
                      child: ChoiceChip(
                        elevation: isSelected ? 4 : 1,
                        shadowColor: isSelected
                            ? AppColors.accent
                            : theme.onSurface,
                        label: Text(
                          "$year",
                          style: AppTypography.cardTitle(context).copyWith(
                            color: isSelected
                                ? AppColors.onAccent
                                : AppColors.lightTextMuted,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.accent,
                        backgroundColor: theme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.accent
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        showCheckmark: false,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm.w,
                          vertical: AppSpacing.sm.h,
                        ),
                        onSelected: (bool selected) {
                          setState(() {
                            selectedAcademicYear = selected ? year : null;
                            if (_academicYearError != null) {
                              _academicYearError = null;
                            }
                          });
                          widget.onChanged?.call();
                        },
                      ),
                    );
                  }).toList(),
                ),

                if (_academicYearError != null) ...[
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    _academicYearError!,
                    style: AppTypography.bodySmall(context)
                        .copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
