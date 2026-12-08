import 'package:elmohadra/features/questions/domain/entities/choice_entity.dart';

class ChoiceModel extends ChoiceEntity {
  const ChoiceModel({required super.key, required super.text});

  factory ChoiceModel.fromJson(Map<String, dynamic> json) {
    return ChoiceModel(
      key: json['key'] as String,
      text: json['text'] as String,
    );
  }
}
