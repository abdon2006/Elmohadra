import 'package:audioplayers/audioplayers.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @lazySingleton
  SupabaseClient get supabaseClient => Supabase.instance.client;

  @Named('sfx')
  @lazySingleton
  AudioPlayer get sfxPlayer => AudioPlayer();

  @Named('result')
  @lazySingleton
  AudioPlayer get resultPlayer => AudioPlayer();
}
