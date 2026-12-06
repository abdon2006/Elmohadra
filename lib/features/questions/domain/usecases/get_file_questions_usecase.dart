import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/usecase/base_usecase.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';
import 'package:elmohadra/features/questions/domain/repositories/questions_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetQuestionsUsecase extends BaseUsecase<List<QuestionEntity>, String> {
  final QuestionsRepository questionsRepository;

  GetQuestionsUsecase({required this.questionsRepository});

  @override
  Future<Either<Failure, List<QuestionEntity>>> call(String fileId) =>
      questionsRepository.getFileQuestions(fileId);
}
