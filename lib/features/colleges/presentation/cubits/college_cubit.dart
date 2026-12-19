import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/colleges/domain/usecases/get_active_colleges_usecase.dart';
import 'package:elmohadra/features/colleges/presentation/cubits/college_cubit_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class CollegeCubit extends Cubit<CollegeCubitState> {
  final GetActiveCollegesUsecase _usecase;

  CollegeCubit(this._usecase) : super(const CollegeCubitState());

  Future<void> loadColleges() async {
    final result = await _usecase.call(NoParams());
    result.fold(
      (failure) => emit(const CollegeCubitState()),
      (colleges) => emit(CollegeCubitState(colleges: colleges)),
    );
  }
}