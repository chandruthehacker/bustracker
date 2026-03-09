import 'dart:async';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user.dart';

class MockAuthRepositoryImpl implements AuthRepository {
  UserEntity? _currentUser;
  final _authStateController = StreamController<UserEntity?>.broadcast();

  MockAuthRepositoryImpl() {
    // Start unauthenticated
    _authStateController.add(null);
  }

  void _updateUser(UserEntity? user) {
    _currentUser = user;
    _authStateController.add(user);
  }

  @override
  Stream<UserEntity?> get authStateChanges => _authStateController.stream;

  @override
  UserEntity? get currentUser => _currentUser;

  @override
  Future<bool> checkEmailExists(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    // For demo: pretend 'test@test.com' exists, others don't.
    return email == 'test@test.com';
  }

  @override
  Future<UserEntity?> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email == 'test@test.com' && password == 'password') {
      final user = UserEntity(
        uid: 'mock_uid_123',
        email: email,
        role: UserRole.passenger,
        createdAt: DateTime.now(),
        displayName: 'Demo User',
      );
      _updateUser(user);
      return user;
    }
    throw Exception('Invalid credentials');
  }

  @override
  Future<UserEntity?> registerPassenger(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = UserEntity(
      uid: 'mock_uid_passenger',
      email: email,
      role: UserRole.passenger,
      createdAt: DateTime.now(),
    );
    _updateUser(user);
    return user;
  }

  @override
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
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    final user = UserEntity(
      uid: 'mock_uid_driver',
      email: email,
      role: UserRole.driver,
      createdAt: DateTime.now(),
      displayName: name,
      licenseNumber: licenseNumber,
      // the rest would normally go to the vehicles collection
    );
    _updateUser(user);
    return user;
  }

  @override
  Future<UserEntity?> quickLoginAdmin() async {
    final user = UserEntity(
      uid: 'admin_1',
      email: 'admin@bustracker.com',
      role: UserRole.admin,
      createdAt: DateTime.now(),
      displayName: 'System Admin',
    );
    _updateUser(user);
    return user;
  }

  @override
  Future<UserEntity?> quickLoginDriver() async {
    final user = UserEntity(
      uid: 'driver_1',
      email: 'driver@bustracker.com',
      role: UserRole.driver,
      createdAt: DateTime.now(),
      displayName: 'John Doe',
      vehicleId: 'bus_101',
    );
    _updateUser(user);
    return user;
  }

  @override
  Future<UserEntity?> quickLoginPassenger() async {
    final user = UserEntity(
      uid: 'passenger_1',
      email: 'passenger@bustracker.com',
      role: UserRole.passenger,
      createdAt: DateTime.now(),
      displayName: 'Jane Smith',
    );
    _updateUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _updateUser(null);
  }
}
