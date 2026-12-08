import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/battle/solo/domain/entities/finish_result_entity.dart';
import 'package:elmohadra/features/battle/solo/domain/repositories/solo_battle_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class FinishBattleUsecase extends BaseUsecase<FinishResultEntity, String> {
  final SoloBattleRepository soloBattleRepository;

  FinishBattleUsecase({required this.soloBattleRepository});

  @override
  Future<Either<Failure, FinishResultEntity>> call(String battleId) =>
      soloBattleRepository.finishBattle(battleId);
}
