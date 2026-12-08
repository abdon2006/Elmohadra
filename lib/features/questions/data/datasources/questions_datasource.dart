import 'package:elmohadra/features/questions/domain/entities/question_entity.dart';

abstract class QuestionDatasource {
  Future<List<QuestionEntity>> getFileQuestions(String fileId);
}
