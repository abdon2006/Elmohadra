import 'package:elmohadra/core/constants/app_assets.dart';
import 'package:elmohadra/features/home/domain/entities/event_entity.dart';

class Events {
  static List<EventEntity> events = [
    EventEntity(
      id: 'launch',
      titleKey: 'المحاضرة بدأت!!',
      descriptionKey: 'ازيكو يا شباب المحاضرة بقت رسميا جاهزة ليكو وحصريا لحاسبات وهدفها تغيير مفهوم المذاكرة في حاسبات وتحويل المنهج لشئ ممتع مستنيين ايه المحاضرة بدأت. ',
      isFeatured: true,
      imageAsset: AppAssets.launchEvent,
      status: EventStatus.available,
      order: 1,
    ),
    EventEntity(
      id: 'ai',
      titleKey: 'زين',
      descriptionKey: '',
      isFeatured: false,
      imageAsset: AppAssets.aiEvent,
      status: EventStatus.comingSoon,
      order: 2,
    ),
    EventEntity(
      id: 'boss',
      titleKey: 'وحش المحاضرة',
      descriptionKey: '',
      isFeatured: false,
      imageAsset: AppAssets.boosEvent,
      status: EventStatus.comingSoon,
      order: 3,
    ),
    EventEntity(
      id: 'pvp',
      titleKey: 'معارك ال 1v1',
      descriptionKey: '',
      isFeatured: false,
      imageAsset: AppAssets.pvpEvent,
      status: EventStatus.comingSoon,
      order: 4,
    ),
    EventEntity(
      id: 'store',
      titleKey: 'المتجر',
      descriptionKey: '',
      isFeatured: false,
      imageAsset: AppAssets.storeEvent,
      status: EventStatus.comingSoon,
      order: 5,
    ),
  ];

  static EventEntity get findHero => events.where((e) => e.isFeatured).first;
}
