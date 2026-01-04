import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<User> login(String email, String password) async {
    try {
      // 1. Login to get token and possible user data
      final loginData = await remoteDataSource.login(email, password);

      final token = loginData['token'] as String?;
      if (token == null || token.isEmpty) {
        throw Exception('Token no encontrado en la respuesta');
      }

      final userId = loginData['id']?.toString();

      // 2. Save token locally
      await localDataSource.saveToken(token);

      // 3. Get User Data
      final userModel = await remoteDataSource.getDataInit(token);

      // 4. Return User with Token and ID (prefer ID from login if available)
      return userModel.copyWith(token: token, id: userId ?? userModel.id);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      final token = await localDataSource.getToken();
      if (token != null) {
        await remoteDataSource.logout(token);
        await localDataSource.deleteToken();
      }
    } catch (e) {
      // Even if remote logout fails, we should delete local token
      await localDataSource.deleteToken();
    }
  }
}
