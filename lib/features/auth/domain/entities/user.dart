import 'package:equatable/equatable.dart';
import 'mining_unit.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String token;
  final List<MiningUnit> miningUnits;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.token,
    this.miningUnits = const [],
  });

  @override
  List<Object?> get props => [id, email, name, token, miningUnits];
}
