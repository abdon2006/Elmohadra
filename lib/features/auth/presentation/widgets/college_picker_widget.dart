import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/features/colleges/domain/entities/college_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// College choice chip
class CollegeChoiceChip extends StatelessWidget {
  final CollegeEntity college;
  final bool isSelected;
  final VoidCallback onSelected;
  final bool isActiveOnly;

  const CollegeChoiceChip({
    required this.college,
    required this.isSelected,
    required this.onSelected,
    this.isActiveOnly = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSelectedColor = isSelected ? AppColors.onAccent : scheme.onSurface;

    return AppAnimatedEntry(
      delay: const Duration(milliseconds: 200),
      child: ChoiceChip(
        elevation: isSelected ? 4 : 1,
        shadowColor: isSelected ? AppColors.accent : scheme.onSurface,
        label: Text(
          college.name,
          style: AppTypography.bodySmall(context)
              .copyWith(color: isSelectedColor, fontWeight: FontWeight.bold),
        ),
        selected: isSelected,
        selectedColor: AppColors.accent,
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          side: BorderSide(
            color: isSelected ? AppColors.accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        showCheckmark: false,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.w,
          vertical: AppSpacing.sm.h,
        ),
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

/// College picker that shows only active colleges
/// Returns the selected college ID via onCollegeSelected callback
class CollegePicker extends StatelessWidget {
  final String? selectedCollegeId;
  final ValueChanged<String?> onCollegeSelected;
  final List<CollegeEntity> colleges;

  const CollegePicker({
    required this.selectedCollegeId,
    required this.onCollegeSelected,
    required this.colleges,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.md.w,
          runSpacing: AppSpacing.lg.h,
          children: colleges.map((college) {
            final isSelected = selectedCollegeId == college.id;
            return CollegeChoiceChip(
              college: college,
              isSelected: isSelected,
              onSelected: () => onCollegeSelected(college.id),
            );
          }).toList(),
        ),
      ],
    );
  }
}

//
