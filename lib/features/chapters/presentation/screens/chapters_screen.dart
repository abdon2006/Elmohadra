import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/errors/app_error_mapper.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_divider.dart';
import 'package:elmohadra/core/widgets/app_loading_indicator.dart';
import 'package:elmohadra/core/widgets/app_page_header.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/features/chapters/presentation/bloc/chapter_bloc.dart';
import 'package:elmohadra/features/chapters/presentation/bloc/chapter_event.dart';
import 'package:elmohadra/features/chapters/presentation/bloc/chapter_states.dart';
import 'package:elmohadra/features/chapters/presentation/widgets/chapter_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class ChaptersScreen extends StatefulWidget {
  final String subjectId;
  final String? subjectTitle;

  const ChaptersScreen({
    super.key,
    required this.subjectId,
    required this.subjectTitle,
  });

  @override
  State<ChaptersScreen> createState() => _StateChaptersScreen();
}

class _StateChaptersScreen extends State<ChaptersScreen> {
  void _load() {
    context.read<ChapterBloc>().add(
      GetChaptersEvent(subjectId: widget.subjectId),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _title(ChapterStates state) =>
      widget.subjectTitle ??
      (state is GetChaptersSuccess && state.chapters.isNotEmpty
          ? state.chapters.first.subjectTitle
          : '');

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
          child: BlocBuilder<ChapterBloc, ChapterStates>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(title: widget.subjectTitle ?? _title(state)),
                  SizedBox(height: AppSpacing.sm.h),
                  appDivider(isDark: isDark),
                  SizedBox(height: AppSpacing.sm.h),
                  Text(
                    'content.chapters.section'.tr(),
                    style: AppTypography.sectionTitle(context),
                  ),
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

  Widget _body(BuildContext context, ChapterStates state) {
    if (state is ChapterLoading || state is ChapterInitial) {
      return const Center(child: AppLoadingIndicator());
    }

    if (state is ChapterError) {
      return AppStateMessage(
        icon: HugeIcons.strokeRoundedRssError,
        title: AppErrorTitleMapper.toKey(state.failure).tr(),
        subtitle: AppErrorDescMapper.toKey(state.failure)?.tr(),
        actionTitle: 'retry'.tr(),
        onAction: _load,
      );
    }

    if (state is GetChaptersSuccess) {
      if (state.chapters.isEmpty) {
        return AppStateMessage(
          icon: HugeIcons.strokeRoundedFileEmpty02,
          title: 'content.chapters.empty'.tr(),
        );
      }

      return ListView.separated(
        padding: EdgeInsets.only(bottom: 120.h),
        itemCount: state.chapters.length,
        itemBuilder: (context, i) {
          final chapter = state.chapters[i];
          return AppAnimatedEntry(
            delay: Duration(milliseconds: 100 + (i * 60)),
            child: ChapterCard(
              chapter: chapter,
              index: i + 1,
              onTap: () async {
                if (chapter.isFinal) return;
                await context.push(
                  '/subjects/${widget.subjectId}/chapters/${chapter.id}/files',
                );
                if (!mounted) return;
                _load();
              },
            ),
          );
        },
        separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm.h),
      );
    }

    return const SizedBox.shrink();
  }
}
