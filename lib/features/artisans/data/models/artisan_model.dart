import '../../domain/entities/artisan_entity.dart';

class ArtisanModel extends ArtisanEntity {
  const ArtisanModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    required super.yearsOfExperience,
  });

  factory ArtisanModel.fromJson(Map<String, dynamic> json) {
    // FakeStore maneja el nombre dentro de un objeto anidado
    final nameObj = json['name'] as Map<String, dynamic>?;
    final firstName = nameObj?['firstname'] ?? '';
    final lastName = nameObj?['lastname'] ?? '';
    
    return ArtisanModel(
      id: json['id'] as int,
      name: '$firstName $lastName'.trim(),
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      // Generamos años de experiencia simulados basados en el ID
      yearsOfExperience: (json['id'] as int) % 15 + 1, 
    );
  }

  Map<String, dynamic> toJson() {
    final names = name.split(' ');
    return {
      'id': id,
      'name': {
        'firstname': names.isNotEmpty ? names.first : '',
        'lastname': names.length > 1 ? names.sublist(1).join(' ') : '',
      },
      'email': email,
      'phone': phone,
    };
  }

  ArtisanEntity toEntity() {
    return ArtisanEntity(
      id: id,
      name: name,
      email: email,
      phone: phone,
      yearsOfExperience: yearsOfExperience,
    );
  }
}