import 'package:equatable/equatable.dart';

class ArtisanEntity extends Equatable {
  final int id;
  final String name;
  final String email;
  final String phone;
  final int yearsOfExperience;

  const ArtisanEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.yearsOfExperience,
  });

  // Regla de negocio 1: ¿Es maestro artesano? (>= 10 años)
  bool get isMaster => yearsOfExperience >= 10;

  // Regla de negocio 2: Nivel de artesano basado en experiencia
  String get level {
    if (yearsOfExperience >= 10) return 'Maestro Artesano';
    if (yearsOfExperience >= 5) return 'Artesano Avanzado';
    return 'Artesano Principiante';
  }

  @override
  List<Object?> get props => [id, name, email, phone, yearsOfExperience];
}