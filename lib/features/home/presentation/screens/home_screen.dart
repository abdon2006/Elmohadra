import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/errors/app_error_mapper.dart';
import 'package:elmohadra/core/theme/app_duration.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/core/widgets/app_toast.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/bloc/auth_bloc.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/states/auth_states.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_bloc.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_event.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_states.dart';
import 'package:elmohadra/features/home/presentation/widgets/home_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      context.read<HomeBloc>().add(
        LoadHomeEvent(params: GetHomeParams(userId: auth.user.id)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthStates>(
      listenWhen: (prev, next) =>
          next is AuthAuthenticated &&
          (prev is! AuthAuthenticated || prev.user.id != next.user.id),

      listener: (_, state) {
        if (state is AuthAuthenticated && state.isGoogleSignIn) {
          AppToast.show(
            context: context,
            title: "toast.google_success".tr(),
            description: "toast.google_success_sub".tr(),
            type: AppToastType.success,
          );
          _load();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<HomeBloc, HomeStates>(
                  builder: (context, state) => AnimatedSwitcher(
                    duration: AppDuration.slow,
                    child: KeyedSubtree(
                      key: _key(state: state),
                      child: _buildHome(state: state),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildHome({required HomeStates state}) {
  return switch (state) {
    HomeLoading() => Skeletonizer(
      child: HomeContent(
        homeData: HomeDataEntity.dummy(),
        onNotificationTap: () {},
      ),
    ),
    HomeError() => AppStateMessage(
      icon: HugeIcons.strokeRoundedRssError,
      title: AppErrorTitleMapper.toKey(state.failure).tr(),
    ),
    // TODO : don't forger to handle the notification tap
    HomeLoaded() => HomeContent(
      homeData: state.homeData,
      onNotificationTap: () {},
    ),
    _ => SizedBox(),
  };
}

ValueKey<String> _key({required HomeStates state}) {
  return switch (state) {
    HomeLoading() => ValueKey('loading'),
    HomeError() => ValueKey('error'),
    HomeLoaded() => ValueKey('loaded'),
    _ => ValueKey(''),
  };
}
