import 'package:equatable/equatable.dart';

abstract class TaladrosEvent extends Equatable {
  const TaladrosEvent();

  @override
  List<Object> get props => [];
}

class TaladrosRequested extends TaladrosEvent {
  final String unidadMineraId;
  final String faseId;
  final String nivelId;
  final String mallaId;

  const TaladrosRequested({
    required this.unidadMineraId,
    required this.faseId,
    required this.nivelId,
    required this.mallaId,
  });

  @override
  List<Object> get props => [unidadMineraId, faseId, nivelId, mallaId];
}

class TaladrosSorted extends TaladrosEvent {
  final String column;
  final bool ascending;

  const TaladrosSorted(this.column, this.ascending);

  @override
  List<Object> get props => [column, ascending];
}

class TaladrosFiltered extends TaladrosEvent {
  final String query;

  const TaladrosFiltered(this.query);

  @override
  List<Object> get props => [query];
}

class TaladrosFilterToggled extends TaladrosEvent {
  final String filter;

  const TaladrosFilterToggled(this.filter);

  @override
  List<Object> get props => [filter];
}
