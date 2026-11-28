import 'package:elmohadra/features/chapters/domain/usecases/get_chapters_usecase.dart';
import 'package:elmohadra/features/chapters/presentation/bloc/chapter_event.dart';
import 'package:elmohadra/features/chapters/presentation/bloc/chapter_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ChapterBloc extends Bloc<ChapterEvent, ChapterStates> {
  final GetChaptersUsecase getChaptersUsecase;
  String? _loadedFor;

  ChapterBloc({required this.getChaptersUsecase}) : super(ChapterInitial()) {
    on<GetChaptersEvent>((event, emit) async {
      final isRefresh =
          state is GetChaptersSuccess && _loadedFor == event.subjectId;
      if (!isRefresh) emit(ChapterLoading());

      final res = await getChaptersUsecase(event.subjectId);
      res.fold(
        (f) {
          if (!isRefresh) emit(ChapterError(failure: f));
        },
        (r) {
          _loadedFor = event.subjectId;
          emit(GetChaptersSuccess(chapters: r));
        },
      );
    });
  }
}
