import 'package:equatable/equatable.dart';

enum EventStatus { available, comingSoon }

class EventEntity extends Equatable {
  final String id;
  final String titleKey;
  final String descriptionKey;
  final bool isFeatured;
  final String imageAsset;
  final EventStatus status;
  final int order;
  final void Function()? onTap;

  const EventEntity({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.isFeatured,
    required this.imageAsset,
    required this.status,
    required this.order,
    this.onTap,
  });

  @override
  List<Object?> get props => [
    id,
    titleKey,
    descriptionKey,
    isFeatured,
    imageAsset,
    status,
    order,
    onTap,
  ];
}
