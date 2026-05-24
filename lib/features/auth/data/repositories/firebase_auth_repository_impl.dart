// ============================================================================
//  features/auth/data/repositories/firebase_auth_repository_impl.dart (Lab 15)
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/firebase_user_entity.dart';
import '../../domain/repositories/firebase_auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class FirebaseAuthRepositoryImpl implements FirebaseAuthRepository {
  final FirebaseAuthDataSource dataSource;
  const FirebaseAuthRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, FirebaseUserEntity>> signInWithGoogle() async {
    try {
      final entity = await dataSource.signInWithGoogle();
      return Right(entity);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, FirebaseUserEntity>> signInWithApple() async {
    try {
      final entity = await dataSource.signInWithApple();
      return Right(entity);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await dataSource.signOut();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<FirebaseUserEntity?> getCurrentUser() => dataSource.getCurrentUser();
}
