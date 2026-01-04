import '../../domain/entities/fase.dart';
import '../../domain/entities/nivel.dart';
import '../../domain/entities/malla.dart';
import 'package:hapza_mobile/features/home/domain/entities/taladro.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';
import '../../../auth/data/datasources/auth_local_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  HomeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Fase>> getFases(String unidadMineraId) async {
    try {
      final token = await localDataSource.getToken();
      if (token == null) throw Exception('No token found');

      return await remoteDataSource.getFases(token, unidadMineraId);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Nivel>> getNiveles(String unidadMineraId, String faseId) async {
    try {
      final token = await localDataSource.getToken();
      if (token == null) throw Exception('No token found');

      return await remoteDataSource.getNiveles(token, unidadMineraId, faseId);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Malla>> getMallas(
    String unidadMineraId,
    String faseId,
    String nivelId,
  ) async {
    try {
      final token = await localDataSource.getToken();
      if (token == null) throw Exception('No token found');

      return await remoteDataSource.getMallas(
        token,
        unidadMineraId,
        faseId,
        nivelId,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Taladro>> getTaladros(
    String unidadMineraId,
    String faseId,
    String nivelId,
    String mallaId,
  ) async {
    try {
      final token = await localDataSource.getToken();
      if (token == null) throw Exception('No token found');

      return await remoteDataSource.getTaladros(
        token,
        unidadMineraId,
        faseId,
        nivelId,
        mallaId,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
