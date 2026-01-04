import '../../domain/entities/taladro.dart';

class TaladroModel extends Taladro {
  const TaladroModel({
    required super.id,
    required super.label,
    super.estado,
    super.additionalData,
  });

  factory TaladroModel.fromJson(Map<String, dynamic> json) {
    // Extract known fields
    final id = json['id']?.toString() ?? '';
    final label = json['label']?.toString() ?? json['nombre']?.toString() ?? 'Sin Etiqueta';
    final estado = json['estado']?.toString() ?? '';

    // Store everything else in additionalData
    final additionalData = Map<String, dynamic>.from(json)
      ..remove('id')
      ..remove('label')
      ..remove('nombre')
      ..remove('estado');

    return TaladroModel(
      id: id,
      label: label,
      estado: estado,
      additionalData: additionalData,
    );
  }
}
