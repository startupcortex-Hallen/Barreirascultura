import '../models/enums.dart';
import '../models/profile.dart';

abstract class AuthRepository {
  bool get isDemo;

  Stream<void> get changes;

  Future<UserProfile?> currentUser();

  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<UserProfile> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<UserProfile> demoSignIn({UserRole role = UserRole.admin});

  Future<void> updateProfile(UserProfile profile);

  Future<void> dispose();
}
