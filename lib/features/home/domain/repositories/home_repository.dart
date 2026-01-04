import '../../domain/entities/fase.dart';
import '../../domain/entities/nivel.dart';
import '../../domain/entities/malla.dart';
import '../../domain/entities/taladro.dart';

abstract class HomeRepository {
  Future<List<Fase>> getFases(String unidadMineraId);
  Future<List<Nivel>> getNiveles(String unidadMineraId, String faseId);
  Future<List<Malla>> getMallas(
    String unidadMineraId,
    String faseId,
    String nivelId,
  );
  Future<List<Taladro>> getTaladros(
    String unidadMineraId,
    String faseId,
    String nivelId,
    String mallaId,
  );
}
