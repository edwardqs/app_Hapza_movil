import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/entities/taladro.dart';
import 'taladros_event.dart';
import 'taladros_state.dart';

class TaladrosBloc extends Bloc<TaladrosEvent, TaladrosState> {
  final HomeRepository homeRepository;

  TaladrosBloc({required this.homeRepository}) : super(TaladrosInitial()) {
    on<TaladrosRequested>(_onTaladrosRequested);
    on<TaladrosSorted>(_onTaladrosSorted);
    on<TaladrosFiltered>(_onTaladrosFiltered);
    on<TaladrosFilterToggled>(_onTaladrosFilterToggled);
  }

  Future<void> _onTaladrosRequested(
    TaladrosRequested event,
    Emitter<TaladrosState> emit,
  ) async {
    emit(TaladrosLoading());
    try {
      final taladros = await homeRepository.getTaladros(
        event.unidadMineraId,
        event.faseId,
        event.nivelId,
        event.mallaId,
      );

      // Default sort by label
      final sorted = List<Taladro>.from(taladros)
        ..sort((a, b) => a.label.compareTo(b.label));

      emit(TaladrosLoaded(allTaladros: sorted, filteredTaladros: sorted));
    } catch (e) {
      emit(TaladrosError(e.toString()));
    }
  }

  void _onTaladrosSorted(TaladrosSorted event, Emitter<TaladrosState> emit) {
    if (state is TaladrosLoaded) {
      final currentState = state as TaladrosLoaded;
      final sortedList = List<Taladro>.from(currentState.filteredTaladros);

      sortedList.sort((a, b) {
        int comparison;
        switch (event.column) {
          case 'label':
            comparison = a.label.compareTo(b.label);
            break;
          case 'estado':
            comparison = a.estado.compareTo(b.estado);
            break;
          case 'id':
            comparison = a.id.compareTo(b.id);
            break;
          default:
            comparison = 0;
        }
        return event.ascending ? comparison : -comparison;
      });

      emit(
        currentState.copyWith(
          filteredTaladros: sortedList,
          sortColumn: event.column,
          sortAscending: event.ascending,
        ),
      );
    }
  }

  void _onTaladrosFiltered(
    TaladrosFiltered event,
    Emitter<TaladrosState> emit,
  ) {
    if (state is TaladrosLoaded) {
      final currentState = state as TaladrosLoaded;
      final query = event.query;

      final filtered = _applyFilters(
        currentState.allTaladros,
        query,
        currentState.activeFilters,
      );

      final sorted = _applySort(
        filtered,
        currentState.sortColumn,
        currentState.sortAscending,
      );

      emit(currentState.copyWith(filteredTaladros: sorted, searchQuery: query));
    }
  }

  void _onTaladrosFilterToggled(
    TaladrosFilterToggled event,
    Emitter<TaladrosState> emit,
  ) {
    if (state is TaladrosLoaded) {
      final currentState = state as TaladrosLoaded;
      final newFilters = Set<String>.from(currentState.activeFilters);

      if (newFilters.contains(event.filter)) {
        newFilters.remove(event.filter);
      } else {
        newFilters.add(event.filter);
      }

      final filtered = _applyFilters(
        currentState.allTaladros,
        currentState.searchQuery,
        newFilters,
      );

      final sorted = _applySort(
        filtered,
        currentState.sortColumn,
        currentState.sortAscending,
      );

      emit(
        currentState.copyWith(
          filteredTaladros: sorted,
          activeFilters: newFilters,
        ),
      );
    }
  }

  List<Taladro> _applyFilters(
    List<Taladro> taladros,
    String query,
    Set<String> activeFilters,
  ) {
    return taladros.where((t) {
      // 1. Filter by State (if any active filters)
      if (activeFilters.isNotEmpty) {
        final estadoLower = t.estado.toLowerCase();

        // AND Logic: The taladro must match ALL active filters
        for (final filter in activeFilters) {
          final filterLower = filter.toLowerCase();
          bool currentFilterMatch = false;

          // Logic mapping for custom filters
          if (filterLower == 'perforado') {
            if (estadoLower.contains('perforado') &&
                !estadoLower.contains('no perforado')) {
              currentFilterMatch = true;
            }
          } else if (filterLower == 'no perforado') {
            if (estadoLower.contains('no perforado') ||
                estadoLower.contains('pendiente') ||
                estadoLower.isEmpty) {
              currentFilterMatch = true;
            }
          } else if (filterLower == 'agua') {
            if (estadoLower.contains('agua') ||
                estadoLower.contains('con agua')) {
              currentFilterMatch = true;
            }
          } else if (filterLower == 'bloqueado') {
            if (estadoLower.contains('bloqueado')) {
              currentFilterMatch = true;
            }
          }

          // If it fails any single active filter, it's out
          if (!currentFilterMatch) return false;
        }
      }

      // 2. Filter by Search Query (Label only as per requirement)
      if (query.isNotEmpty) {
        if (!t.label.toLowerCase().contains(query.toLowerCase())) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<Taladro> _applySort(
    List<Taladro> taladros,
    String column,
    bool ascending,
  ) {
    final sortedList = List<Taladro>.from(taladros);
    sortedList.sort((a, b) {
      int comparison;
      switch (column) {
        case 'label':
          // Try numeric sort if labels are numbers
          final numA = int.tryParse(a.label);
          final numB = int.tryParse(b.label);
          if (numA != null && numB != null) {
            comparison = numA.compareTo(numB);
          } else {
            comparison = a.label.compareTo(b.label);
          }
          break;
        case 'estado':
          comparison = a.estado.compareTo(b.estado);
          break;
        default:
          comparison = 0;
      }
      return ascending ? comparison : -comparison;
    });
    return sortedList;
  }
}
