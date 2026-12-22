// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:audioplayers/audioplayers.dart' as _i656;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

import '../../features/auth/data/datasources/auth_remote_data_source.dart'
    as _i107;
import '../../features/auth/data/datasources/auth_remote_data_source_impl.dart'
    as _i123;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/usecases/check_email_is_exist_usecase.dart'
    as _i216;
import '../../features/auth/domain/usecases/get_current_user_usecase.dart'
    as _i17;
import '../../features/auth/domain/usecases/get_user_by_id_usecase.dart'
    as _i15;
import '../../features/auth/domain/usecases/handle_signing_with_google_usecase.dart'
    as _i367;
import '../../features/auth/domain/usecases/reset_password_usecase.dart'
    as _i474;
import '../../features/auth/domain/usecases/send_reset_password_link_usecase.dart'
    as _i867;
import '../../features/auth/domain/usecases/signin_with_email_usecase.dart'
    as _i240;
import '../../features/auth/domain/usecases/signout_usecase.dart' as _i612;
import '../../features/auth/domain/usecases/signup_with_email_usecase.dart'
    as _i397;
import '../../features/auth/presentation/blocs/Auth%20Bloc/bloc/auth_bloc.dart'
    as _i833;
import '../../features/auth/presentation/blocs/SignIn%20Bloc/bloc/sign_in_bloc.dart'
    as _i519;
import '../../features/auth/presentation/blocs/SignUp%20Bloc/bloc/sign_up_bloc.dart'
    as _i128;
import '../../features/auth/presentation/blocs/signup_cubit/signup_cubit.dart'
    as _i578;
import '../../features/battle/solo/data/datasources/solo_battle_datasource.dart'
    as _i373;
import '../../features/battle/solo/data/datasources/solo_battle_datasource_impl.dart'
    as _i488;
import '../../features/battle/solo/data/repositories/solo_battle_repository_impl.dart'
    as _i508;
import '../../features/battle/solo/domain/repositories/solo_battle_repository.dart'
    as _i315;
import '../../features/battle/solo/domain/usecases/answer_question_usecase.dart'
    as _i124;
import '../../features/battle/solo/domain/usecases/finish_battle_usecase.dart'
    as _i569;
import '../../features/battle/solo/domain/usecases/start_battle_usecase.dart'
    as _i135;
import '../../features/battle/solo/domain/usecases/start_question_usecase.dart'
    as _i693;
import '../../features/battle/solo/presentation/bloc/solo_battle_bloc.dart'
    as _i704;
import '../../features/chapters/data/datasources/chapter_datasource.dart'
    as _i418;
import '../../features/chapters/data/datasources/chapter_datasource_impl.dart'
    as _i874;
import '../../features/chapters/data/repositories/chapter_repository_impl.dart'
    as _i1006;
import '../../features/chapters/domain/repositories/chapter_repository.dart'
    as _i97;
import '../../features/chapters/domain/usecases/get_chapters_usecase.dart'
    as _i170;
import '../../features/chapters/presentation/bloc/chapter_bloc.dart' as _i333;
import '../../features/characters/data/datasources/character_datasource.dart'
    as _i736;
import '../../features/characters/data/datasources/character_datasource_impl.dart'
    as _i47;
import '../../features/characters/data/repositories/character_repository_impl.dart'
    as _i51;
import '../../features/characters/domain/repositories/character_repository.dart'
    as _i1057;
import '../../features/characters/domain/usecases/get_characters_usecase.dart'
    as _i951;
import '../../features/characters/presentation/bloc/character_bloc.dart'
    as _i205;
import '../../features/colleges/data/datasources/college_remote_data_source.dart'
    as _i43;
import '../../features/colleges/data/datasources/college_remote_data_source_impl.dart'
    as _i204;
import '../../features/colleges/data/repositories/college_repository_impl.dart'
    as _i785;
import '../../features/colleges/domain/repositories/college_repository.dart'
    as _i808;
import '../../features/colleges/domain/usecases/get_active_colleges_usecase.dart'
    as _i681;
import '../../features/colleges/presentation/cubits/college_cubit.dart'
    as _i193;
import '../../features/files/data/datasources/file_datasource.dart' as _i463;
import '../../features/files/data/datasources/file_datasource_impl.dart'
    as _i1002;
import '../../features/files/data/repositories/file_repository_impl.dart'
    as _i682;
import '../../features/files/domain/repositories/file_repository.dart' as _i563;
import '../../features/files/domain/usecases/get_chapter_details_usecase.dart'
    as _i516;
import '../../features/files/presentation/bloc/file_bloc.dart' as _i472;
import '../../features/home/data/datasources/home_remote_data_source.dart'
    as _i362;
import '../../features/home/data/datasources/home_remote_data_source_impl.dart'
    as _i819;
import '../../features/home/data/repositories/home_repository_impl.dart'
    as _i76;
import '../../features/home/domain/repositories/home_repository.dart' as _i0;
import '../../features/home/domain/usecases/get_home_usecase.dart' as _i837;
import '../../features/home/presentation/bloc/home_bloc.dart' as _i202;
import '../../features/home/presentation/bloc/home_cache.dart' as _i994;
import '../../features/questions/data/datasources/questions_datasource.dart'
    as _i258;
import '../../features/questions/data/datasources/questions_datasource_impl.dart'
    as _i836;
import '../../features/questions/data/repositories/questions_repository_impl.dart'
    as _i416;
import '../../features/questions/domain/repositories/questions_repository.dart'
    as _i358;
import '../../features/questions/domain/usecases/get_file_questions_usecase.dart'
    as _i604;
import '../../features/subjects/data/datasources/subject_datasource.dart'
    as _i765;
import '../../features/subjects/data/datasources/subject_datasource_impl.dart'
    as _i646;
import '../../features/subjects/data/repositories/subject_repository_impl.dart'
    as _i74;
import '../../features/subjects/domain/repositories/subject_repository.dart'
    as _i425;
import '../../features/subjects/domain/usecases/get_subjects_usecase.dart'
    as _i464;
import '../../features/subjects/presentation/bloc/subject_bloc.dart' as _i93;
import '../localization/locale_cubit.dart' as _i960;
import '../services/sound/sound_service.dart' as _i992;
import '../theme/theme_cubit.dart' as _i611;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.factory<_i578.SignupCubit>(() => _i578.SignupCubit());
    gh.singleton<_i994.HomeCache>(() => _i994.HomeCache());
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.lazySingleton<_i656.AudioPlayer>(
      () => registerModule.sfxPlayer,
      instanceName: 'sfx',
    );
    gh.lazySingleton<_i656.AudioPlayer>(
      () => registerModule.resultPlayer,
      instanceName: 'result',
    );
    gh.lazySingleton<_i43.CollegeRemoteDataSource>(
      () => _i204.CollegeRemoteDataSourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i373.SoloBattleDatasource>(
      () => _i488.SoloBattleDatasourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i362.HomeRemoteDataSource>(
      () => _i819.HomeRemoteDataSourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i765.SubjectDatasource>(
      () => _i646.SubjectDatasourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i418.ChapterDatasource>(
      () => _i874.ChapterDatasourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i736.CharacterDatasource>(
      () => _i47.CharacterDatasourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i315.SoloBattleRepository>(
      () => _i508.SoloBattleRepositoryImpl(
        soloBattleDatasource: gh<_i373.SoloBattleDatasource>(),
      ),
    );
    gh.lazySingleton<_i1057.CharacterRepository>(
      () => _i51.CharacterRepositoryImpl(
        characterDatasource: gh<_i736.CharacterDatasource>(),
      ),
    );
    gh.lazySingleton<_i97.ChapterRepository>(
      () => _i1006.ChapterRepositoryImpl(
        chapterDatasource: gh<_i418.ChapterDatasource>(),
      ),
    );
    gh.lazySingleton<_i258.QuestionDatasource>(
      () => _i836.QuestionsDatasourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i107.AuthRemoteDataSource>(
      () => _i123.AuthRemoteDataSourceImpl(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i463.FileDatasource>(
      () =>
          _i1002.FileDatasourceImpl(supabaseClient: gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i124.AnswerQuestionUsecase>(
      () => _i124.AnswerQuestionUsecase(
        soloBattleRepository: gh<_i315.SoloBattleRepository>(),
      ),
    );
    gh.factory<_i569.FinishBattleUsecase>(
      () => _i569.FinishBattleUsecase(
        soloBattleRepository: gh<_i315.SoloBattleRepository>(),
      ),
    );
    gh.factory<_i135.StartBattleUsecase>(
      () => _i135.StartBattleUsecase(
        soloBattleRepository: gh<_i315.SoloBattleRepository>(),
      ),
    );
    gh.factory<_i693.StartQuestionUsecase>(
      () => _i693.StartQuestionUsecase(
        soloBattleRepository: gh<_i315.SoloBattleRepository>(),
      ),
    );
    gh.lazySingleton<_i0.HomeRepository>(
      () => _i76.HomeRepositoryImpl(
        homeRemoteDataSource: gh<_i362.HomeRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i960.LocaleCubit>(
      () => _i960.LocaleCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i611.ThemeCubit>(
      () => _i611.ThemeCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i992.AppSound>(
      () => _i992.AppSound(
        audioPlayer1: gh<_i656.AudioPlayer>(instanceName: 'sfx'),
        audioPlayer2: gh<_i656.AudioPlayer>(instanceName: 'result'),
      ),
    );
    gh.lazySingleton<_i425.SubjectRepository>(
      () => _i74.SubjectRepositoryImpl(
        subjectDatasource: gh<_i765.SubjectDatasource>(),
      ),
    );
    gh.factory<_i464.GetSubjectsUsecase>(
      () => _i464.GetSubjectsUsecase(
        subjectRepository: gh<_i425.SubjectRepository>(),
      ),
    );
    gh.lazySingleton<_i808.CollegeRepository>(
      () => _i785.CollegeRepositoryImpl(
        collegeRemoteDataSource: gh<_i43.CollegeRemoteDataSource>(),
      ),
    );
    gh.factory<_i681.GetActiveCollegesUsecase>(
      () => _i681.GetActiveCollegesUsecase(
        collegeRepository: gh<_i808.CollegeRepository>(),
      ),
    );
    gh.factory<_i951.GetCharactersUsecase>(
      () => _i951.GetCharactersUsecase(
        characterRepository: gh<_i1057.CharacterRepository>(),
      ),
    );
    gh.lazySingleton<_i358.QuestionsRepository>(
      () => _i416.QuestionsRepositoryImpl(
        questionDatasource: gh<_i258.QuestionDatasource>(),
      ),
    );
    gh.lazySingleton<_i205.CharacterBloc>(
      () => _i205.CharacterBloc(
        getCharactersUsecase: gh<_i951.GetCharactersUsecase>(),
      ),
    );
    gh.factory<_i170.GetChaptersUsecase>(
      () => _i170.GetChaptersUsecase(
        chapterRepository: gh<_i97.ChapterRepository>(),
      ),
    );
    gh.factory<_i193.CollegeCubit>(
      () => _i193.CollegeCubit(gh<_i681.GetActiveCollegesUsecase>()),
    );
    gh.factory<_i604.GetQuestionsUsecase>(
      () => _i604.GetQuestionsUsecase(
        questionsRepository: gh<_i358.QuestionsRepository>(),
      ),
    );
    gh.lazySingleton<_i787.AuthRepository>(
      () => _i153.AuthRepositoryImpl(
        authRemoteDataSource: gh<_i107.AuthRemoteDataSource>(),
      ),
    );
    gh.factory<_i837.GetHomeUsecase>(
      () => _i837.GetHomeUsecase(homeRepository: gh<_i0.HomeRepository>()),
    );
    gh.lazySingleton<_i563.FileRepository>(
      () =>
          _i682.FileRepositoryImpl(fileDatasource: gh<_i463.FileDatasource>()),
    );
    gh.factory<_i704.SoloBattleBloc>(
      () => _i704.SoloBattleBloc(
        getQuestionsUsecase: gh<_i604.GetQuestionsUsecase>(),
        startBattleUsecase: gh<_i135.StartBattleUsecase>(),
        startQuestionUsecase: gh<_i693.StartQuestionUsecase>(),
        answerQuestionUsecase: gh<_i124.AnswerQuestionUsecase>(),
        finishBattleUsecase: gh<_i569.FinishBattleUsecase>(),
      ),
    );
    gh.lazySingleton<_i333.ChapterBloc>(
      () =>
          _i333.ChapterBloc(getChaptersUsecase: gh<_i170.GetChaptersUsecase>()),
    );
    gh.factory<_i93.SubjectBloc>(
      () =>
          _i93.SubjectBloc(getSubjectsUsecase: gh<_i464.GetSubjectsUsecase>()),
    );
    gh.factory<_i202.HomeBloc>(
      () => _i202.HomeBloc(
        getHomeUsecase: gh<_i837.GetHomeUsecase>(),
        cache: gh<_i994.HomeCache>(),
      ),
    );
    gh.factory<_i516.GetChapterDetailsUsecase>(
      () => _i516.GetChapterDetailsUsecase(
        fileRepository: gh<_i563.FileRepository>(),
      ),
    );
    gh.factory<_i216.CheckEmailIsExistUsecase>(
      () => _i216.CheckEmailIsExistUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.factory<_i17.GetCurrentUserUsecase>(
      () => _i17.GetCurrentUserUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.factory<_i15.GetUserByIdUsecase>(
      () => _i15.GetUserByIdUsecase(authRepository: gh<_i787.AuthRepository>()),
    );
    gh.factory<_i367.HandleSigningWithGoogleUsecase>(
      () => _i367.HandleSigningWithGoogleUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.factory<_i474.ResetPasswordUsecase>(
      () => _i474.ResetPasswordUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.factory<_i867.SendResetPasswordLinkUsecase>(
      () => _i867.SendResetPasswordLinkUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.factory<_i240.SigninWithEmailUsecase>(
      () => _i240.SigninWithEmailUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.factory<_i612.SignoutUsecase>(
      () => _i612.SignoutUsecase(authRepository: gh<_i787.AuthRepository>()),
    );
    gh.factory<_i397.SignupWithEmailUsecase>(
      () => _i397.SignupWithEmailUsecase(
        authRepository: gh<_i787.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i472.FileBloc>(
      () => _i472.FileBloc(
        getChapterDetailsUsecase: gh<_i516.GetChapterDetailsUsecase>(),
      ),
    );
    gh.factory<_i519.SignInBloc>(
      () => _i519.SignInBloc(
        signinWithEmailUsecase: gh<_i240.SigninWithEmailUsecase>(),
      ),
    );
    gh.lazySingleton<_i833.AuthBloc>(
      () => _i833.AuthBloc(
        getCurrentUserUsecase: gh<_i17.GetCurrentUserUsecase>(),
        handleSigningWithGoogleUsecase:
            gh<_i367.HandleSigningWithGoogleUsecase>(),
        signoutUsecase: gh<_i612.SignoutUsecase>(),
        sendResetPasswordLinkUsecase: gh<_i867.SendResetPasswordLinkUsecase>(),
        resetPasswordUsecase: gh<_i474.ResetPasswordUsecase>(),
      ),
    );
    gh.factory<_i128.SignUpBloc>(
      () => _i128.SignUpBloc(
        signupWithEmailUsecase: gh<_i397.SignupWithEmailUsecase>(),
        checkEmailIsExistUsecase: gh<_i216.CheckEmailIsExistUsecase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
