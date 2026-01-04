import '../../domain/entities/fase.dart';

class FaseModel extends Fase {
  const FaseModel({
    required super.id,
    required super.nombre,
    required super.descripcion,
  });

  factory FaseModel.fromJson(Map<String, dynamic> json) {
    return FaseModel(
      id: json['id']?.toString() ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
    );
  }
}
