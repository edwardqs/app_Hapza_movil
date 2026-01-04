import '../../domain/entities/nivel.dart';

class NivelModel extends Nivel {
  const NivelModel({
    required super.id,
    required super.nombre,
    required super.descripcion,
  });

  factory NivelModel.fromJson(Map<String, dynamic> json) {
    return NivelModel(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
    );
  }
}
