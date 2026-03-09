import '../entities/user.dart';

abstract class AuthRepository {
  /// Stream of user authentication state changes
  Stream<UserEntity?> get authStateChanges;

  /// Get current user
  UserEntity? get currentUser;

  /// Check if an email exists by seeing if there are any signIn methods for it
  Future<bool> checkEmailExists(String email);

  /// Login with email and password
  Future<UserEntity?> login(String email, String password);

  /// Register as a Passenger
  Future<UserEntity?> registerPassenger(String email, String password);

  /// Register as a Driver (multi-step registration will call this at the end)
  Future<UserEntity?> registerDriver({
    required String email,
    required String password,
    required String name,
    required String licenseNumber,
    required String busName,
    required String busType,
    required String busNumber,
    required int seatCapacity,
    String? busSerialNumber,
  });

  /// Demo Logins
  Future<UserEntity?> quickLoginPassenger();
  Future<UserEntity?> quickLoginDriver();
  Future<UserEntity?> quickLoginAdmin();

  /// Sign out
  Future<void> signOut();
}
