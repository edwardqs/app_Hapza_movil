import 'package:equatable/equatable.dart';

class Fase extends Equatable {
  final String id;
  final String nombre;
  final String descripcion;

  const Fase({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  @override
  List<Object?> get props => [id, nombre, descripcion];
}
