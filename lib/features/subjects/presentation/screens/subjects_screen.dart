import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/errors/app_error_mapper.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_divider.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/core/widgets/app_text_field.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/bloc/auth_bloc.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/states/auth_states.dart';
import 'package:elmohadra/features/subjects/domain/usecases/get_subjects_usecase.dart';
import 'package:elmohadra/features/subjects/presentation/bloc/subject_bloc.dart';
import 'package:elmohadra/features/subjects/presentation/bloc/subject_event.dart';
import 'package:elmohadra/features/subjects/presentation/bloc/subject_states.dart';
import 'package:elmohadra/features/subjects/presentation/widgets/subject_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  int year = 0;
  late final TextEditingController searchController;

  void _load() {
    if (context.read<SubjectBloc>().state is SubjectLoading) return;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      year = auth.user.academicYear;
      context.read<SubjectBloc>().add(
        GetSubjectsEvent(
          params: GetSubjectsParams(
            year: auth.user.academicYear,
            collegeId: auth.user.collegeId,
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    searchController.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final String yearTitle = year >= 1 && year <= 4
        ? 'content.year.$year'.tr()
        : '';
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: BlocListener<AuthBloc, AuthStates>(
        listenWhen: (prev, next) =>
            prev is AuthAuthenticated && next is! AuthAuthenticated,
        listener: (_, state) => _load(),
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: AppSpacing.md.h),
                  AppPageHeader(title: 'subjects_title'.tr(), showBack: false),
                  SizedBox(height: AppSpacing.sm.h),
                  appDivider(isDark: isDark),
                  SizedBox(height: AppSpacing.sm.h),
                  AppTextField(
                    hint: 'content.search.hint'.tr(),
                    label: 'content.search.label'.tr(),
                    isPass: false,
                    controller: searchController,
                  ),
                  SizedBox(height: AppSpacing.md.h),
                  Expanded(
                    child: BlocBuilder<SubjectBloc, SubjectStates>(
                      builder: (context, state) {
                        if (state is SubjectLoading ||
                            state is SubjectInitial) {
                          return const Center(child: AppLoadingIndicator());
                        }
                        if (state is SubjectError) {
                          return AppStateMessage(
                            icon: HugeIcons.strokeRoundedStructureFail,
                            title: AppErrorTitleMapper.toKey(state.failure)
                                .tr(),
                            subtitle: AppErrorDescMapper.toKey(state.failure)
                                ?.tr(),
                            actionTitle: 'retry'.tr(),
                            onAction: _load,
                          );
                        }
                        if (state is SubjectsLoaded) {
                          final String query = searchController.text
                              .trim()
                              .toLowerCase();
                          final subjects = query.isEmpty
                              ? state.subjects
                              : state.subjects
                                    .where(
                                      (s) =>
                                          s.title.toLowerCase().contains(query),
                                    )
                                    .toList();
                          if (state.subjects.isEmpty) {
                            return AppStateMessage(
                              icon: HugeIcons.strokeRoundedFileEmpty01,
                              title: 'subjects_empty'.tr(),
                            );
                          }

                          if (subjects.isEmpty) {
                            return AppStateMessage(
                              icon: HugeIcons.strokeRoundedFileEmpty01,
                              title: 'content.search.no_results'.tr(),
                            );
                          }
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Text(
                                    yearTitle,
                                    style: AppTypography.sectionTitle(context),
                                  ),
                                  Spacer(),
                                  Text(
                                    subjects.length == 1
                                        ? 'content.subjects.count_one'.tr()
                                        : 'content.subjects.count_other'.tr(
                                            namedArgs: {
                                              'count': '${subjects.length}',
                                            },
                                          ),
                                    style: AppTypography.sectionTitle(context),
                                  ),
                                ],
                              ),

                              SizedBox(height: AppSpacing.sm.h),
                              Expanded(
                                child: ListView.separated(
                                  padding: EdgeInsets.only(bottom: 120.h),
                                  itemCount: subjects.length,
                                  separatorBuilder: (_, _) =>
                                      SizedBox(height: AppSpacing.sm.h),
                                  itemBuilder: (_, i) {
                                    final subject = subjects[i];
                                    return AppAnimatedEntry(
                                      delay: Duration(
                                        milliseconds: 100 + (i * 50),
                                      ),
                                      child: SubjectCard(
                                        subject: subject,
                                        onTap: () => context.push(
                                          '/subjects/${subject.id}/chapters',
                                          extra: subject.title,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
