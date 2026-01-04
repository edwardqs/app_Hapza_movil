import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/fase_model.dart';
import '../models/nivel_model.dart';
import '../models/malla_model.dart';
import '../models/taladro_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<FaseModel>> getFases(String token, String unidadMineraId);
  Future<List<NivelModel>> getNiveles(
    String token,
    String unidadMineraId,
    String faseId,
  );
  Future<List<MallaModel>> getMallas(
    String token,
    String unidadMineraId,
    String faseId,
    String nivelId,
  );
  Future<List<TaladroModel>> getTaladros(
    String token,
    String unidadMineraId,
    String faseId,
    String nivelId,
    String mallaId,
  );
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final ApiClient client;

  HomeRemoteDataSourceImpl({required this.client});

  @override
  Future<List<FaseModel>> getFases(String token, String unidadMineraId) async {
    final response = await client.get(
      ApiEndpoints.getFases(unidadMineraId),
      headers: {'Authorization': 'Bearer $token'},
    );

    return _parseResponse<FaseModel>(
      response,
      (json) => FaseModel.fromJson(json),
    );
  }

  @override
  Future<List<NivelModel>> getNiveles(
    String token,
    String unidadMineraId,
    String faseId,
  ) async {
    final response = await client.get(
      ApiEndpoints.getNiveles(unidadMineraId, faseId),
      headers: {'Authorization': 'Bearer $token'},
    );

    return _parseResponse<NivelModel>(
      response,
      (json) => NivelModel.fromJson(json),
    );
  }

  @override
  Future<List<MallaModel>> getMallas(
    String token,
    String unidadMineraId,
    String faseId,
    String nivelId,
  ) async {
    final response = await client.get(
      ApiEndpoints.getMallas(unidadMineraId, faseId, nivelId),
      headers: {'Authorization': 'Bearer $token'},
    );

    return _parseResponse<MallaModel>(
      response,
      (json) => MallaModel.fromJson(json),
    );
  }

  @override
  Future<List<TaladroModel>> getTaladros(
    String token,
    String unidadMineraId,
    String faseId,
    String nivelId,
    String mallaId,
  ) async {
    final response = await client.get(
      ApiEndpoints.getTaladros(unidadMineraId, faseId, nivelId, mallaId),
      headers: {'Authorization': 'Bearer $token'},
    );

    return _parseResponse<TaladroModel>(
      response,
      (json) => TaladroModel.fromJson(json),
    );
  }

  List<T> _parseResponse<T>(
    dynamic response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response is Map<String, dynamic>) {
      if (response.containsKey('datos')) {
        final datos = response['datos'];

        if (datos is Map<String, dynamic> && datos.containsKey('datos')) {
          final innerDatos = datos['datos'];
          if (innerDatos is List) {
            return innerDatos.map((e) => fromJson(e)).toList();
          }
        }

        if (datos is List) {
          return datos.map((e) => fromJson(e)).toList();
        }
      }
    } else if (response is List) {
      return response.map((e) => fromJson(e)).toList();
    }

    return [];
  }
}
