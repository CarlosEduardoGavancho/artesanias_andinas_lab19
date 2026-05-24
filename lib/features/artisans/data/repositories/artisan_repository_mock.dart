import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart'; // Asegúrate de que esta ruta coincida con tu proyecto
import '../../domain/entities/artisan_entity.dart';
import '../../domain/repositories/artisan_repository.dart';
import '../models/artisan_model.dart';

class ArtisanRepositoryMock implements ArtisanRepository {
  // Quitamos el "const" y "static final" de la lista para hacerla mutable.
  // De esta manera podremos probar el método createArtisan() agregando elementos.
  final List<ArtisanModel> _mockArtisans = [
    const ArtisanModel(
      id: 1,
      name: 'María Quispe',
      email: 'maria.quispe@artesanias.pe',
      phone: '+51 987654321',
      yearsOfExperience: 15,
    ),
    const ArtisanModel(
      id: 2,
      name: 'Familia Mendívil',
      email: 'taller@mendivil.cusco.pe',
      phone: '+51 912345678',
      yearsOfExperience: 40,
    ),
    const ArtisanModel(
      id: 3,
      name: 'Julio Ccori',
      email: 'julio.ceramica@ejemplo.com',
      phone: '+51 999888777',
      yearsOfExperience: 8,
    ),
    const ArtisanModel(
      id: 4,
      name: 'Asociación de Tejedoras',
      email: 'contacto@chinchero.pe',
      phone: '+51 900111222',
      yearsOfExperience: 25,
    ),
  ];

  @override
  Future<Either<Failure, List<ArtisanEntity>>> getArtisans() async {
    // Simulamos un retraso de red
    await Future.delayed(const Duration(milliseconds: 500));
    // Como ArtisanModel hereda de ArtisanEntity, podemos retornarlo directamente
    return Right(List.unmodifiable(_mockArtisans));
  }

  @override
  Future<Either<Failure, ArtisanEntity>> getArtisanById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final artisan = _mockArtisans.firstWhere((a) => a.id == id);
      return Right(artisan);
    } catch (_) {
      // Usamos ServerFailure o un mensaje genérico ya que no encontró el ID
      return Left(ServerFailure(message: 'Artesano con ID $id no hallado'));
    }
  }

  @override
  Future<Either<Failure, void>> createArtisan(ArtisanEntity artisan) async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Convertimos la Entidad entrante a Modelo para mantener la coherencia en nuestra lista mock
    final newArtisanModel = ArtisanModel(
      id: artisan.id,
      name: artisan.name,
      email: artisan.email,
      phone: artisan.phone,
      yearsOfExperience: artisan.yearsOfExperience,
    );
    
    // Agregamos el nuevo artesano a nuestra lista simulada
    _mockArtisans.add(newArtisanModel);
    
    // Retornamos Right(null) o Right(void) indicando que la creación fue un éxito
    return const Right(null);
  }
}