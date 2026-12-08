import 'package:dartz/dartz.dart';
import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/core/errors/repository_guard.dart';
import 'package:elmohadra/features/questions/data/datasources/questions_datasource.dart';
import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';
import 'package:elmohadra/features/questions/domain/repositories/questions_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: QuestionsRepository)
class QuestionsRepositoryImpl extends QuestionsRepository {
  final QuestionDatasource questionDatasource;

  QuestionsRepositoryImpl({required this.questionDatasource});

  @override
  Future<Either<Failure, List<QuestionEntity>>> getFileQuestions(
    String fileId,
  ) => guard(() => questionDatasource.getFileQuestions(fileId));
}
