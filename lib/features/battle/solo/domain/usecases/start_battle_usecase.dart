import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/repositories/solo_battle_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class StartBattleUsecase extends BaseUsecase<String, String> {
  final SoloBattleRepository soloBattleRepository;

  StartBattleUsecase({required this.soloBattleRepository});

  @override
  Future<Either<Failure, String>> call(String fileId) =>
      soloBattleRepository.startBattle(fileId);
}
