import 'package:elmohadra/features/subjects/domain/usecases/get_subjects_usecase.dart';
import 'package:elmohadra/features/subjects/presentation/bloc/subject_event.dart';
import 'package:elmohadra/features/subjects/presentation/bloc/subject_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class SubjectBloc extends Bloc<SubjectEvents, SubjectStates> {
  final GetSubjectsUsecase getSubjectsUsecase;
  int? _loadedFor;

  SubjectBloc({required this.getSubjectsUsecase}) : super(SubjectInitial()) {
    on<GetSubjectsEvent>((event, emit) async {
      final isRefresh =
          state is SubjectsLoaded && _loadedFor == event.params.year;
      if (!isRefresh) emit(SubjectLoading());

      final res = await getSubjectsUsecase(event.params);
      res.fold(
        (l) {
          if (!isRefresh) emit(SubjectError(failure: l));
        },
        (r) {
          _loadedFor = event.params.year;
          emit(SubjectsLoaded(subjects: r));
        },
      );
    });
  }
}
