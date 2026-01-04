import 'package:equatable/equatable.dart';
import '../../domain/entities/taladro.dart';

abstract class TaladrosState extends Equatable {
  const TaladrosState();

  @override
  List<Object> get props => [];
}

class TaladrosInitial extends TaladrosState {}

class TaladrosLoading extends TaladrosState {}

class TaladrosLoaded extends TaladrosState {
  final List<Taladro> allTaladros;
  final List<Taladro> filteredTaladros;
  final String sortColumn;
  final bool sortAscending;
  final String searchQuery;
  final Set<String> activeFilters;

  const TaladrosLoaded({
    required this.allTaladros,
    required this.filteredTaladros,
    this.sortColumn = 'label',
    this.sortAscending = true,
    this.searchQuery = '',
    this.activeFilters = const {},
  });

  TaladrosLoaded copyWith({
    List<Taladro>? allTaladros,
    List<Taladro>? filteredTaladros,
    String? sortColumn,
    bool? sortAscending,
    String? searchQuery,
    Set<String>? activeFilters,
  }) {
    return TaladrosLoaded(
      allTaladros: allTaladros ?? this.allTaladros,
      filteredTaladros: filteredTaladros ?? this.filteredTaladros,
      sortColumn: sortColumn ?? this.sortColumn,
      sortAscending: sortAscending ?? this.sortAscending,
      searchQuery: searchQuery ?? this.searchQuery,
      activeFilters: activeFilters ?? this.activeFilters,
    );
  }

  @override
  List<Object> get props => [
        allTaladros,
        filteredTaladros,
        sortColumn,
        sortAscending,
        searchQuery,
        activeFilters
      ];
}

class TaladrosError extends TaladrosState {
  final String message;

  const TaladrosError(this.message);

  @override
  List<Object> get props => [message];
}
