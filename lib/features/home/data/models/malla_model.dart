import '../../domain/entities/malla.dart';

class MallaModel extends Malla {
  const MallaModel({
    required super.id,
    required super.nombre,
    required super.descripcion,
  });

  factory MallaModel.fromJson(Map<String, dynamic> json) {
    return MallaModel(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
    );
  }
}
