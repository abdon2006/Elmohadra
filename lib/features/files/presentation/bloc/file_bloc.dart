import 'package:elmohadra/features/files/domain/usecases/get_chapter_details_usecase.dart';
import 'package:elmohadra/features/files/presentation/bloc/file_event.dart';
import 'package:elmohadra/features/files/presentation/bloc/file_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class FileBloc extends Bloc<FileEvent, FileStates> {
  final GetChapterDetailsUsecase getChapterDetailsUsecase;
  String? _loadedFor;

  FileBloc({required this.getChapterDetailsUsecase}) : super(FileInitial()) {
    on<GetFilesEvent>((event, emit) async {
      final isRefresh =
          state is GetFilesSuccess && _loadedFor == event.chapterId;
      if (!isRefresh) emit(FileLoading());

      final res = await getChapterDetailsUsecase(event.chapterId);
      res.fold(
        (f) {
          if (!isRefresh) emit(FileError(failure: f));
        },
        (r) {
          _loadedFor = event.chapterId;
          emit(GetFilesSuccess(chapterDetailsEntity: r));
        },
      );
    });
  }
}
