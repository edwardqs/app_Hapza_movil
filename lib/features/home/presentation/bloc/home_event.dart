import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

class FasesRequested extends HomeEvent {
  final String unidadMineraId;
  final bool forceRefresh;

  const FasesRequested(this.unidadMineraId, {this.forceRefresh = false});

  @override
  List<Object> get props => [unidadMineraId, forceRefresh];
}

class NivelesRequested extends HomeEvent {
  final String unidadMineraId;
  final String faseId;
  final bool forceRefresh;

  const NivelesRequested(
    this.unidadMineraId,
    this.faseId, {
    this.forceRefresh = false,
  });

  @override
  List<Object> get props => [unidadMineraId, faseId, forceRefresh];
}

class MallasRequested extends HomeEvent {
  final String unidadMineraId;
  final String faseId;
  final String nivelId;
  final bool forceRefresh;

  const MallasRequested(
    this.unidadMineraId,
    this.faseId,
    this.nivelId, {
    this.forceRefresh = false,
  });

  @override
  List<Object> get props => [unidadMineraId, faseId, nivelId, forceRefresh];
}

class ClearNivelesAndMallas extends HomeEvent {}

class ClearMallas extends HomeEvent {}
