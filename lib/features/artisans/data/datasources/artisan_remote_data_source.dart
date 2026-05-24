import 'package:dio/dio.dart';
import '../models/artisan_model.dart';

abstract class ArtisanRemoteDataSource {
  Future<List<ArtisanModel>> getArtisans();
}

class ArtisanRemoteDataSourceImpl implements ArtisanRemoteDataSource {
  final Dio dio;

  ArtisanRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ArtisanModel>> getArtisans() async {
    try {
      final response = await dio.get('https://fakestoreapi.com/users');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ArtisanModel.fromJson(json)).toList();
      } else {
        throw Exception('Error al obtener datos del servidor');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}