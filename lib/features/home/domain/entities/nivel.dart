import 'package:equatable/equatable.dart';

class Nivel extends Equatable {
  final String id;
  final String nombre;
  final String descripcion;

  const Nivel({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  @override
  List<Object?> get props => [id, nombre, descripcion];
}
