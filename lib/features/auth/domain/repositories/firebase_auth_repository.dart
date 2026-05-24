// ============================================================================
//  features/auth/domain/repositories/firebase_auth_repository.dart  (Lab 15)
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/firebase_user_entity.dart';

abstract class FirebaseAuthRepository {
  Future<Either<Failure, FirebaseUserEntity>> signInWithGoogle();
  Future<Either<Failure, FirebaseUserEntity>> signInWithApple();
  Future<Either<Failure, void>> signOut();
  Future<FirebaseUserEntity?> getCurrentUser();
}
