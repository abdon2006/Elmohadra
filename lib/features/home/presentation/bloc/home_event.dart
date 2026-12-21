import 'package:elmohadra/features/home/domain/usecases/get_home_usecase.dart';

abstract class HomeEvents {}

class LoadHomeEvent extends HomeEvents {
  final GetHomeParams params;

  LoadHomeEvent({required this.params});
}
