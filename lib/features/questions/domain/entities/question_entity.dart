import 'package:elmohadra/features/questions/domain/entities/choice_entity.dart';
import 'package:equatable/equatable.dart';

class QuestionEntity extends Equatable {
  final String id;
  final String content;
  final String type;
  final List<ChoiceEntity> choices;
  final int time;
  final String? subjectId;
  final String? source;

  const QuestionEntity({
    required this.id,
    required this.content,
    required this.type,
    required this.choices,
    required this.time,
    required this.subjectId,
    required this.source,
  });

  @override
  List<Object?> get props => [
    id,
    content,
    type,
    choices,
    time,
    subjectId,
    source,
  ];
}
