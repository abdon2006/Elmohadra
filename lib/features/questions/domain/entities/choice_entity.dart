import 'package:equatable/equatable.dart';

class ChoiceEntity extends Equatable {
  final String key;
  final String text;

  const ChoiceEntity({required this.key, required this.text});

  @override
  List<Object?> get props => [key, text];
}
