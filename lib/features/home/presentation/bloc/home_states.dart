import 'package:elmohadra/core/errors/failures.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:equatable/equatable.dart';

abstract class HomeStates extends Equatable {}

class HomeInitial extends HomeStates {
  @override
  List<Object?> get props => [];
}

class HomeLoading extends HomeStates {
  @override
  List<Object?> get props => [];
}

class HomeError extends HomeStates {
  final Failure failure;

  HomeError({required this.failure});

  @override
  List<Object?> get props => [failure];
}

class HomeLoaded extends HomeStates {
  final HomeDataEntity homeData;

  HomeLoaded({required this.homeData});

  @override
  List<Object?> get props => [homeData];
}
