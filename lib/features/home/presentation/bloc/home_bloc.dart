import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_event.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class HomeBloc extends Bloc<HomeEvents, HomeStates> {
  final GetHomeUsecase getHomeUsecase;

  HomeBloc({required this.getHomeUsecase}) : super(HomeInitial()) {
    on<LoadHomeEvent>((event, emit) async {
      if (state is HomeLoaded) return;
      emit(HomeLoading());

      final res = await getHomeUsecase(event.params);
      res.fold(
        (l) => emit(HomeError(failure: l)),
        (r) => emit(HomeLoaded(homeData: r)),
      );
    });
  }
}
