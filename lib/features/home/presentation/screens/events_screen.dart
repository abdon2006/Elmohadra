import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/features/home/presentation/constants/events.dart';
import 'package:elmohadra/features/home/presentation/widgets/events/event_card.dart';
import 'package:elmohadra/features/home/presentation/widgets/events/event_hero.dart';
import 'package:elmohadra/features/home/presentation/widgets/page_sub_screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String? _expandedId;

  @override
  Widget build(BuildContext context) {
    final hero = Events.findHero;
    final others = Events.events.where((e) => !e.isFeatured).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenPadding.w,
            AppSpacing.sm.h,
            AppSpacing.screenPadding.w,
            AppSpacing.xl.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageSubScreenHeader(title: 'home.events.title'.tr()),
              SizedBox(height: AppSpacing.md.h),
              AppAnimatedEntry(child: EventHero(event: hero)),
              SizedBox(height: AppSpacing.lg.h),
              Text(
                'home.events.more'.tr(),
                style: AppTypography.sectionTitle(context)
                    .copyWith(fontSize: 22.sp),
              ),
              SizedBox(height: AppSpacing.sm.h + 2),
              for (int i = 0; i < others.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm.h + 2),
                  child: AppAnimatedEntry(
                    delay: Duration(milliseconds: 80 + (i * 60)),
                    child: EventCard(
                      event: others[i],
                      isExpanded: _expandedId == others[i].id,
                      onTap: () => _toggle(others[i].id),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggle(String id) {
    setState(() {
      _expandedId = _expandedId == id ? null : id;
    });
  }
}
