import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/errors/app_error_mapper.dart';
import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_divider.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/features/files/presentation/bloc/file_bloc.dart';
import 'package:elmohadra/features/files/presentation/bloc/file_event.dart';
import 'package:elmohadra/features/files/presentation/bloc/file_states.dart';
import 'package:elmohadra/features/files/presentation/widgets/boss_card.dart';
import 'package:elmohadra/features/files/presentation/widgets/file_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class FilesScreen extends StatefulWidget {
  final String chapterId;

  const FilesScreen({super.key, required this.chapterId});

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  void _load() {
    context.read<FileBloc>().add(GetFilesEvent(chapterId: widget.chapterId));
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _title(FileStates state) =>
      state is GetFilesSuccess ? state.chapterDetailsEntity.title : '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
          child: BlocBuilder<FileBloc, FileStates>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(title: _title(state)),
                  SizedBox(height: AppSpacing.sm.h),
                  appDivider(isDark: isDark),
                  SizedBox(height: AppSpacing.sm.h),
                  Expanded(child: _body(context, state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, FileStates state) {
    if (state is FileLoading) {
      return const Center(child: AppLoadingIndicator());
    }

    if (state is FileError) {
      return AppStateMessage(
        icon: HugeIcons.strokeRoundedRssError,
        title: AppErrorTitleMapper.toKey(state.failure).tr(),
        subtitle: AppErrorDescMapper.toKey(state.failure)?.tr(),
        actionTitle: 'retry'.tr(),
        onAction: _load,
      );
    }

    if (state is GetFilesSuccess) {
      if (state.chapterDetailsEntity.files.isEmpty) {
        return AppStateMessage(
          icon: HugeIcons.strokeRoundedFileEmpty02,
          title: 'content.files.empty'.tr(),
        );
      }

      final details = state.chapterDetailsEntity;
      final files = details.files;
      final isUnlocked = details.isBossUnlocked;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                details.subjectTitle,
                style: AppTypography.sectionTitle(context),
              ),
              Spacer(),
              Text(
                files.length == 1
                    ? 'content.files.count_one'.tr()
                    : 'content.files.count_other'.tr(
                        namedArgs: {'count': '${files.length}'},
                      ),
                style: AppTypography.cardTitle(context),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.only(bottom: 120.h),
              itemCount: files.length + 1,
              itemBuilder: (context, i) {
                if (i == files.length) {
                  return AppAnimatedEntry(
                    delay: Duration(milliseconds: 100 + (i * 60)),
                    child: BossCard(
                      title: details.title,
                      winConditionPercentage: details.winConditionPercentage,
                      isUnlocked: isUnlocked,
                      filesCount: files.length,
                      completedCount: details.completedCount,
                      onTap: () {},
                    ),
                  );
                }

                final file = files[i];
                return AppAnimatedEntry(
                  delay: Duration(milliseconds: 100 + (i * 60)),
                  child: FileCard(
                    file: file,
                    index: i + 1,
                    onTap: () async {
                      await context.pushNamed(
                        AppRoutes.soloBattle,
                        pathParameters: {'fileId': file.id},
                      );
                      _load();
                    },
                  ),
                );
              },
              separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm.h),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
