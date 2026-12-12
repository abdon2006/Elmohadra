import 'package:audioplayers/audioplayers.dart';
import 'package:elmohadra/core/constants/app_assets.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AppSound {
  final AudioPlayer audioPlayer1;
  final AudioPlayer audioPlayer2;

  AppSound({
    @Named('sfx') required this.audioPlayer1,
    @Named('result') required this.audioPlayer2,
  });

  Future<void> plyCountdown() async =>
      await audioPlayer1.play(AssetSource(AppAssets.countdown));

  Future<void> playLose() async =>
      await audioPlayer2.play(AssetSource(AppAssets.lose));

  Future<void> playVictory() async =>
      await audioPlayer2.play(AssetSource(AppAssets.victory));

  Future<void> playWrongAnswer() async =>
      await audioPlayer1.play(AssetSource(AppAssets.wrongAnswer));

  Future<void> playRightAnswer() async =>
      await audioPlayer1.play(AssetSource(AppAssets.rightAnswer));

  Future<void> stopAll() async {
    await audioPlayer1.stop();
    await audioPlayer2.stop();
  }
}
