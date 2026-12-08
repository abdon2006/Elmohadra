import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';

abstract class QuestionsRepository {
  Future<Either<Failure, List<QuestionEntity>>> getFileQuestions(String fileId);
}
