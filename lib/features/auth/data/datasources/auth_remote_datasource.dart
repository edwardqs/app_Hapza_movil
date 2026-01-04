import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<UserModel> getDataInit(String token);
  Future<void> logout(String token);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await client.post(
      ApiEndpoints.login,
      body: {
        'email': email,
        'password': password,
      },
    );
    
    // Response structure based on logs:
    // {
    //   "estado": "OK",
    //   "mensaje": "Acción exitosa",
    //   "tipo_error": 0,
    //   "datos": {
    //     "token": "...",
    //     "id": "..." (Posiblemente aquí o en otra parte)
    //   }
    // }
    
    if (response is Map<String, dynamic>) {
      if (response.containsKey('datos') && response['datos'] is Map) {
        return response['datos'] as Map<String, dynamic>;
      }
    }
    
    throw Exception('No se pudo obtener el token de la respuesta');
  }

  @override
  Future<UserModel> getDataInit(String token) async {
    final response = await client.get(
      ApiEndpoints.dataInit,
      headers: {'Authorization': 'Bearer $token'},
    );

    return UserModel.fromJson(response);
  }

  @override
  Future<void> logout(String token) async {
    await client.get(
      ApiEndpoints.logout,
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}
