import '../../domain/entities/user.dart';
import '../../domain/entities/mining_unit.dart';
import 'mining_unit_model.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.token,
    super.miningUnits,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Handle "datos" wrapper if present
    final data = json.containsKey('datos')
        ? json['datos'] as Map<String, dynamic>
        : json;

    String id = data['id']?.toString() ?? '';
    List<MiningUnit> miningUnits = [];

    // Extract ID from "accesos" list if available and main ID is empty
    if (data.containsKey('accesos')) {
      final accesos = data['accesos'];
      if (accesos is List && accesos.isNotEmpty) {
        // Parse all mining units
        miningUnits = accesos
            .map((e) => MiningUnitModel.fromJson(e as Map<String, dynamic>))
            .toList();

        // If main ID is empty, use the first one from accesos
        if (id.isEmpty && miningUnits.isNotEmpty) {
          id = miningUnits.first.id;
        }
      }
    }

    return UserModel(
      id: id,
      email: data['email'] ?? '',
      name: data['name'] ?? data['nombre_completo'] ?? data['nombre'] ?? '',
      token: '', // Token is handled separately
      miningUnits: miningUnits,
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? token,
    List<MiningUnit>? miningUnits,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      token: token ?? this.token,
      miningUnits: miningUnits ?? this.miningUnits,
    );
  }
}
