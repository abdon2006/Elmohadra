import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_cache.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_event.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class HomeBloc extends Bloc<HomeEvents, HomeStates> {
  final GetHomeUsecase getHomeUsecase;
  final HomeCache cache;

  HomeBloc({required this.getHomeUsecase, required this.cache})
    : super(HomeInitial()) {
    on<LoadHomeEvent>((event, emit) async {
      HomeDataEntity? cached = cache.read(event.params.userId);
      if (cached != null) {
        emit(HomeLoaded(homeData: cached));
      } else {
        emit(HomeLoading());
      }
      final res = await getHomeUsecase(event.params);
      res.fold(
        (l) {
          if (cached == null) emit(HomeError(failure: l));
        },
        (fresh) {
          cache.write(fresh.user.id, fresh);
          emit(HomeLoaded(homeData: fresh));
        },
      );
    });
  }
}
