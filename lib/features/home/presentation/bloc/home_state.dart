import 'package:equatable/equatable.dart';
import '../../domain/entities/fase.dart';
import '../../domain/entities/nivel.dart';
import '../../domain/entities/malla.dart';

class HomeState extends Equatable {
  final List<Fase> fases;
  final List<Nivel> niveles;
  final List<Malla> mallas;
  final bool isLoadingFases;
  final bool isLoadingNiveles;
  final bool isLoadingMallas;
  final String? error;

  const HomeState({
    this.fases = const [],
    this.niveles = const [],
    this.mallas = const [],
    this.isLoadingFases = false,
    this.isLoadingNiveles = false,
    this.isLoadingMallas = false,
    this.error,
  });

  HomeState copyWith({
    List<Fase>? fases,
    List<Nivel>? niveles,
    List<Malla>? mallas,
    bool? isLoadingFases,
    bool? isLoadingNiveles,
    bool? isLoadingMallas,
    String? error,
  }) {
    return HomeState(
      fases: fases ?? this.fases,
      niveles: niveles ?? this.niveles,
      mallas: mallas ?? this.mallas,
      isLoadingFases: isLoadingFases ?? this.isLoadingFases,
      isLoadingNiveles: isLoadingNiveles ?? this.isLoadingNiveles,
      isLoadingMallas: isLoadingMallas ?? this.isLoadingMallas,
      error:
          error, // Error is nullable, if not provided it remains null? No, we might want to clear it.
      // Actually, standard copyWith usually keeps old value if null.
      // To clear error, we can pass a specific value or just reset it on success.
      // For simplicity here: if error is passed, use it. If we want to clear, we might need a workaround or just always pass null in success.
      // Let's assume we pass null to clear it manually or handle it in logic.
    );
  }

  // Helper to clear error
  HomeState clearError() {
    return HomeState(
      fases: fases,
      niveles: niveles,
      mallas: mallas,
      isLoadingFases: isLoadingFases,
      isLoadingNiveles: isLoadingNiveles,
      isLoadingMallas: isLoadingMallas,
      error: null,
    );
  }

  @override
  List<Object?> get props => [
    fases,
    niveles,
    mallas,
    isLoadingFases,
    isLoadingNiveles,
    isLoadingMallas,
    error,
  ];
}
