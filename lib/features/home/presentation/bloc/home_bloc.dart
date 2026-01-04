import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/entities/fase.dart';
import '../../domain/entities/nivel.dart';
import '../../domain/entities/malla.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository homeRepository;

  // --- Cache Storage ---
  // Simple in-memory cache to avoid redundant requests
  List<Fase>? _cachedFases;
  final Map<String, List<Nivel>> _nivelesCache = {}; // Key: faseId
  final Map<String, List<Malla>> _mallasCache = {}; // Key: nivelId

  HomeBloc({required this.homeRepository}) : super(const HomeState()) {
    on<FasesRequested>(_onFasesRequested);
    on<NivelesRequested>(_onNivelesRequested);
    on<MallasRequested>(_onMallasRequested);
    on<ClearNivelesAndMallas>(_onClearNivelesAndMallas);
    on<ClearMallas>(_onClearMallas);
  }

  /// Handles fetching of Fases.
  /// Uses cache if available and not forced to refresh.
  /// Sets timeout to 5 seconds.
  Future<void> _onFasesRequested(
    FasesRequested event,
    Emitter<HomeState> emit,
  ) async {
    // 1. Check Cache
    if (!event.forceRefresh &&
        _cachedFases != null &&
        _cachedFases!.isNotEmpty) {
      emit(state.copyWith(fases: _cachedFases, isLoadingFases: false));
      return;
    }

    // 2. Set Loading
    emit(state.copyWith(isLoadingFases: true, error: null));

    try {
      // 3. Fetch with Timeout (5s)
      final fases = await homeRepository
          .getFases(event.unidadMineraId)
          .timeout(const Duration(seconds: 5));

      // 4. Update Cache
      _cachedFases = fases;

      // 5. Emit Success
      emit(state.copyWith(fases: fases, isLoadingFases: false));
    } on TimeoutException {
      // 6. Handle Timeout
      emit(
        state.copyWith(
          isLoadingFases: false,
          error: 'La solicitud de fases excedió el tiempo de espera (5s).',
        ),
      );
    } catch (e) {
      // 7. Handle Error
      emit(
        state.copyWith(
          isLoadingFases: false,
          error: 'Error al cargar fases: $e',
        ),
      );
    }
  }

  /// Handles fetching of Niveles.
  /// Clears previous levels/meshes if needed via separate events or logic here.
  /// Uses cache keyed by faseId.
  Future<void> _onNivelesRequested(
    NivelesRequested event,
    Emitter<HomeState> emit,
  ) async {
    final cacheKey = event.faseId;

    // 1. Check Cache
    if (!event.forceRefresh && _nivelesCache.containsKey(cacheKey)) {
      emit(
        state.copyWith(
          niveles: _nivelesCache[cacheKey],
          isLoadingNiveles: false,
        ),
      );
      return;
    }

    // 2. Set Loading
    emit(state.copyWith(isLoadingNiveles: true, error: null));

    try {
      // 3. Fetch with Timeout (5s)
      final niveles = await homeRepository
          .getNiveles(event.unidadMineraId, event.faseId)
          .timeout(const Duration(seconds: 5));

      // 4. Update Cache
      _nivelesCache[cacheKey] = niveles;

      // 5. Emit Success
      emit(state.copyWith(niveles: niveles, isLoadingNiveles: false));
    } on TimeoutException {
      emit(
        state.copyWith(
          isLoadingNiveles: false,
          error: 'Tiempo de espera agotado al cargar niveles.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingNiveles: false,
          error: 'Error al cargar niveles: $e',
        ),
      );
    }
  }

  /// Handles fetching of Mallas.
  /// Uses cache keyed by nivelId.
  Future<void> _onMallasRequested(
    MallasRequested event,
    Emitter<HomeState> emit,
  ) async {
    final cacheKey = event.nivelId;

    // 1. Check Cache
    if (!event.forceRefresh && _mallasCache.containsKey(cacheKey)) {
      emit(
        state.copyWith(mallas: _mallasCache[cacheKey], isLoadingMallas: false),
      );
      return;
    }

    // 2. Set Loading
    emit(state.copyWith(isLoadingMallas: true, error: null));

    try {
      // 3. Fetch with Timeout (5s)
      final mallas = await homeRepository
          .getMallas(event.unidadMineraId, event.faseId, event.nivelId)
          .timeout(const Duration(seconds: 5));

      // 4. Update Cache
      _mallasCache[cacheKey] = mallas;

      // 5. Emit Success
      emit(state.copyWith(mallas: mallas, isLoadingMallas: false));
    } on TimeoutException {
      emit(
        state.copyWith(
          isLoadingMallas: false,
          error: 'Tiempo de espera agotado al cargar mallas.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMallas: false,
          error: 'Error al cargar mallas: $e',
        ),
      );
    }
  }

  /// Resets Niveles and Mallas state.
  /// Used when a new Fase is selected.
  void _onClearNivelesAndMallas(
    ClearNivelesAndMallas event,
    Emitter<HomeState> emit,
  ) {
    emit(
      state.copyWith(
        niveles: [],
        mallas: [],
        isLoadingNiveles: false,
        isLoadingMallas: false,
        error: null,
      ),
    );
  }

  /// Resets Mallas state.
  /// Used when a new Nivel is selected.
  void _onClearMallas(ClearMallas event, Emitter<HomeState> emit) {
    emit(state.copyWith(mallas: [], isLoadingMallas: false, error: null));
  }
}
