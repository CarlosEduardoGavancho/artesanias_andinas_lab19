import 'package:flutter_test/flutter_test.dart';
// Asegúrate de que las rutas a los imports coincidan con tu proyecto
import 'package:artesanias_andinas_lab13/features/artisans/data/repositories/artisan_repository_mock.dart';
import 'package:artesanias_andinas_lab13/features/artisans/domain/entities/artisan_entity.dart';
import 'package:artesanias_andinas_lab13/core/errors/failures.dart';
void main() {
  late ArtisanRepositoryMock repository;

  // setUp se ejecuta ANTES de cada test. 
  // Nos asegura tener un repositorio limpio y nuevo para cada prueba.
  setUp(() {
    repository = ArtisanRepositoryMock();
  });

  group('ArtisanRepositoryMock — Contrato', () {
    
    test('1. getArtisans() debe retornar Right con la lista inicial de 4 artesanos mockeados', () async {
      // Act
      final result = await repository.getArtisans();
      
      // Assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('No debería retornar error'),
        (artisans) => expect(artisans.length, 4), // Asumiendo los 4 que pusimos en el mock
      );
    });

    test('2. getArtisanById() debe retornar Right(ArtisanEntity) si el id existe', () async {
      // Act
      final result = await repository.getArtisanById(1); // El ID 1 es de "María Quispe"
      
      // Assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('No debería retornar error'),
        (artisan) {
          expect(artisan.id, 1);
          expect(artisan.name, 'María Quispe');
          expect(artisan.yearsOfExperience, 15);
        },
      );
    });

    test('3. getArtisanById() debe retornar Left(ServerFailure) si el id NO existe', () async {
      // Act
      final result = await repository.getArtisanById(999); // ID inexistente
      
      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()), // Validamos el tipo de error
        (artisan) => fail('Debería haber retornado un error de tipo Failure'),
      );
    });

    test('4. createArtisan() debe retornar Right indicando éxito en la creación', () async {
      // Arrange
      const newArtisan = ArtisanEntity(
        id: 5,
        name: 'Nuevo Artesano',
        email: 'nuevo.artesano@test.com',
        phone: '+51 900000000',
        yearsOfExperience: 2,
      );

      // Act
      final result = await repository.createArtisan(newArtisan);
      
      // Assert
      expect(result.isRight(), true); // Esto ya confirma que la operación fue un éxito
      
      result.fold(
        (failure) => fail('No debería retornar error al crear'),
        (_) {
          // Si llega aquí (al lado Right), el test es exitoso. 
          // Usamos "_" para ignorar la variable void.
        },
      );
    });

    test('5. getArtisans() debe retornar una lista de 5 elementos tras crear un nuevo artesano', () async {
      // Arrange
      const newArtisan = ArtisanEntity(
        id: 99,
        name: 'Artesano de Prueba',
        email: 'prueba@test.com',
        phone: '123456',
        yearsOfExperience: 10,
      );

      // Act
      await repository.createArtisan(newArtisan); // Lo insertamos
      final result = await repository.getArtisans(); // Volvemos a pedir la lista
      
      // Assert
      result.fold(
        (failure) => fail('No debería fallar'),
        (artisans) {
          expect(artisans.length, 5); // Eran 4 inicialmente + 1 nuevo = 5
          expect(artisans.last.name, 'Artesano de Prueba'); // Verificamos que se guardó al final
        },
      );
    });

  });
}