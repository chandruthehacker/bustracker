import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bustracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';
import 'package:bustracker/features/auth/data/datasources/firebase_auth_repository_impl.dart';

// Swap comment below to switch between Mock (dev) and Firebase (prod)
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepositoryImpl();
});

// A StreamProvider that listens to the auth state
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
});

// A concise provider to get the current synchronously known user
final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authStateProvider).value;
});
