import 'package:equatable/equatable.dart';

class Taladro extends Equatable {
  final String id;
  final String label;
  final String estado;
  final Map<String, dynamic> additionalData;

  const Taladro({
    required this.id,
    required this.label,
    this.estado = '',
    this.additionalData = const {},
  });

  @override
  List<Object?> get props => [id, label, estado, additionalData];
}
