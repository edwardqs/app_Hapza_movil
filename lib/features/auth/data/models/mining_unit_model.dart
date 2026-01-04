import '../../domain/entities/mining_unit.dart';

class MiningUnitModel extends MiningUnit {
  const MiningUnitModel({
    required super.id,
    required super.name,
  });

  factory MiningUnitModel.fromJson(Map<String, dynamic> json) {
    return MiningUnitModel(
      id: json['id']?.toString() ?? '',
      name: json['nombre'] ?? '',
    );
  }
}
