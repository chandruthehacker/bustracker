import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bustracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';

class FirebaseAuthRepositoryImpl implements AuthRepository {
  final fb_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseAuthRepositoryImpl({
    fb_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // ─── Helpers ───────────────────────────────────────────────

  UserRole _parseRole(String? role) {
    switch (role) {
      case 'driver':
        return UserRole.driver;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.passenger;
    }
  }

  UserEntity _mapFirebaseUser(fb_auth.User fbUser, Map<String, dynamic> data) {
    return UserEntity(
      uid: fbUser.uid,
      email: fbUser.email ?? '',
      role: _parseRole(data['role'] as String?),
      displayName: data['displayName'] as String? ?? fbUser.displayName,
      photoUrl: data['photoUrl'] as String? ?? fbUser.photoURL,
      isActive: data['isActive'] as bool? ?? true,
      isBanned: data['isBanned'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(
              fbUser.metadata.creationTime?.millisecondsSinceEpoch ?? 0),
      vehicleId: data['vehicleId'] as String?,
      licenseNumber: data['licenseNumber'] as String?,
      approvalStatus: data['approvalStatus'] as String? ?? 'pending',
      mobileNumber: data['mobileNumber'] as String?,
      age: data['age'] as int?,
    );
  }

  // ─── Auth State Stream ──────────────────────────────────────

  @override
  Stream<UserEntity?> get authStateChanges {
    // Use a manual StreamController with switchMap semantics.
    // asyncExpand pauses the outer (broadcast) subscription while the inner
    // Firestore snapshot stream is active, which drops auth events and
    // prevents re-login after sign-out.  A StreamController lets us cancel
    // the previous Firestore listener immediately when a new auth event
    // arrives — no events are lost.
    StreamSubscription? firestoreSub;
    StreamSubscription<fb_auth.User?>? authSub;

    final controller = StreamController<UserEntity?>(
      onCancel: () {
        firestoreSub?.cancel();
        authSub?.cancel();
      },
    );

    authSub = _firebaseAuth.authStateChanges().listen(
      (fbUser) {
        // Cancel previous Firestore snapshot to avoid stale listeners
        firestoreSub?.cancel();
        firestoreSub = null;

        if (fbUser == null) {
          controller.add(null);
          return;
        }

        // Start a fresh Firestore snapshot for this user.
        // Track the last emitted user to avoid duplicate emissions
        // (Firestore fires cache→server on every reconnect) which
        // would cause GoRouter to re-evaluate and widgets to rebuild,
        // stealing focus from text fields.
        UserEntity? lastEmitted;
        firestoreSub = _firestore
            .collection('users')
            .doc(fbUser.uid)
            .snapshots()
            .listen(
          (doc) {
            if (controller.isClosed) return;
            if (doc.exists && doc.data() != null) {
              final mapped = _mapFirebaseUser(fbUser, doc.data()!);
              if (mapped == lastEmitted) return; // skip duplicate
              lastEmitted = mapped;
              controller.add(mapped);
            } else {
              // Doc missing — create a fallback
              _getOrCreateFallbackUser(fbUser).then((user) {
                if (!controller.isClosed) controller.add(user);
              }).catchError((_) {
                if (!controller.isClosed) controller.add(null);
              });
            }
          },
          onError: (_) {
            // PERMISSION_DENIED during sign-out race — emit null
            if (!controller.isClosed) controller.add(null);
          },
        );
      },
      onError: (e) {
        if (!controller.isClosed) controller.add(null);
      },
    );

    return controller.stream;
  }

  /// Reads or creates the Firestore user document for [fbUser].
  Future<UserEntity?> _getOrCreateFallbackUser(fb_auth.User fbUser) async {
    try {
      final doc =
          await _firestore.collection('users').doc(fbUser.uid).get();
      if (doc.exists && doc.data() != null) {
        return _mapFirebaseUser(fbUser, doc.data()!);
      }
      // Infer role from email for demo accounts
      final email = fbUser.email ?? '';
      String role = 'passenger';
      if (email.contains('driver')) role = 'driver';
      if (email.contains('admin')) role = 'admin';

      final fallback = {
        'uid': fbUser.uid,
        'email': email,
        'role': role,
        'isActive': true,
        'isBanned': false,
        'approvalStatus': role == 'driver' ? 'approved' : 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };
      await _firestore
          .collection('users')
          .doc(fbUser.uid)
          .set(fallback, SetOptions(merge: true));
      return UserEntity(
        uid: fbUser.uid,
        email: email,
        role: _parseRole(role),
        approvalStatus: role == 'driver' ? 'approved' : 'pending',
        createdAt: DateTime.now(),
      );
    } catch (e) {
      // If Firestore is unreachable, infer role from email so routing works
      final email = fbUser.email ?? '';
      UserRole role = UserRole.passenger;
      if (email.contains('driver')) role = UserRole.driver;
      if (email.contains('admin')) role = UserRole.admin;

      return UserEntity(
        uid: fbUser.uid,
        email: email,
        role: role,
        approvalStatus: role == UserRole.driver ? 'approved' : 'pending',
        createdAt: DateTime.now(),
      );
    }
  }

  @override
  UserEntity? get currentUser => null; // Use authStateChanges stream instead

  // ─── Email Check ────────────────────────────────────────────

  @override
  Future<bool> checkEmailExists(String email) async {
    // Step 1: Check Firestore (may fail if user is unauthenticated)
    try {
      final doc = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      if (doc.docs.isNotEmpty) return true;
    } catch (_) {
      // Firestore query failed (likely permission-denied for unauthenticated user)
      // Fall through to Firebase Auth check below
    }

    // Step 2: Probe Firebase Auth with a dummy password
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: '__check_exists_probe__',
      );
      // Extremely unlikely to succeed, but if it does the account exists
      await _firebaseAuth.signOut();
      return true;
    } on fb_auth.FirebaseAuthException catch (e) {
      // 'wrong-password' / 'invalid-credential' → account exists
      // (invalid-credential covers both wrong-password and user-not-found
      //  when email enumeration protection is ON, but with a dummy password
      //  it most reliably means the user exists)
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return true;
      }
      // 'user-not-found' → definitely does not exist
      if (e.code == 'user-not-found') return false;
      // 'too-many-requests' → can't determine, assume exists to be safe
      if (e.code == 'too-many-requests') return true;
      return false;
    } catch (_) {
      return false;
    }
  }

  // ─── Login ──────────────────────────────────────────────────

  @override
  Future<UserEntity?> login(String email, String password) async {
    final cred = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user == null) return null;

    final uid = cred.user!.uid;
    final docRef = _firestore.collection('users').doc(uid);
    final doc = await docRef.get();

    if (doc.exists && doc.data() != null) {
      return _mapFirebaseUser(cred.user!, doc.data()!);
    }

    // Firestore doc doesn't exist yet — infer role from email (demo accounts)
    String role = 'passenger';
    if (email.contains('driver')) role = 'driver';
    if (email.contains('admin')) role = 'admin';

    final fallbackData = {
      'uid': uid,
      'email': email,
      'role': role,
      'isActive': true,
      'isBanned': false,
      'approvalStatus': role == 'driver' ? 'approved' : 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    };
    await docRef.set(fallbackData, SetOptions(merge: true));

    return UserEntity(
      uid: uid,
      email: email,
      role: _parseRole(role),
      createdAt: DateTime.now(),
      approvalStatus: role == 'driver' ? 'approved' : 'pending',
    );
  }

  // ─── Passenger Registration ──────────────────────────────────

  @override
  Future<UserEntity?> registerPassenger(String email, String password) async {
    final cred = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user == null) return null;

    final userDoc = {
      'uid': cred.user!.uid,
      'email': email,
      'role': 'passenger',
      'isActive': true,
      'isBanned': false,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('users')
        .doc(cred.user!.uid)
        .set(userDoc);

    return UserEntity(
      uid: cred.user!.uid,
      email: email,
      role: UserRole.passenger,
      createdAt: DateTime.now(),
    );
  }

  // ─── Driver Registration ──────────────────────────────────────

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
    final cred = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (cred.user == null) return null;

    final uid = cred.user!.uid;
    final vehicleId = 'vehicle_$uid';

    // 1. Write user doc (role = driver, status = pending)
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'role': 'driver',
      'displayName': name,
      'licenseNumber': licenseNumber,
      'vehicleId': vehicleId,
      'approvalStatus': 'pending',
      'isActive': false, // Not active until approved
      'isBanned': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Write vehicle doc
    await _firestore.collection('vehicles').doc(vehicleId).set({
      'vehicleId': vehicleId,
      'driverId': uid,
      'busName': busName,
      'busNumber': busNumber,
      'busType': busType,
      'seatCapacity': seatCapacity,
      'busSerialNumber': busSerialNumber ?? '',
      'isActive': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 3. Add driver to admin approval queue
    await _firestore.collection('adminQueue').add({
      'driverId': uid,
      'driverName': name,
      'email': email,
      'licenseNumber': licenseNumber,
      'vehicleId': vehicleId,
      'busName': busName,
      'busNumber': busNumber,
      'busType': busType,
      'seatCapacity': seatCapacity,
      'status': 'pending',
      'requestedAt': FieldValue.serverTimestamp(),
    });

    return UserEntity(
      uid: uid,
      email: email,
      role: UserRole.driver,
      displayName: name,
      licenseNumber: licenseNumber,
      vehicleId: vehicleId,
      approvalStatus: 'pending',
      createdAt: DateTime.now(),
    );
  }

  // ─── Sign Out ─────────────────────────────────────────────────

  @override
  Future<void> signOut() async {
    try {
      // Disable Firestore network BEFORE revoking auth so that
      // lingering snapshot listeners cannot receive PERMISSION_DENIED
      // from the server during the sign-out transition.
      await _firestore.disableNetwork();
      await _firebaseAuth.signOut();
      // Give the auth-state change time to propagate through
      // Riverpod providers so they cancel their Firestore listeners.
      await Future.delayed(const Duration(milliseconds: 150));
    } finally {
      // Re-enable network for the next session (login).
      await _firestore.enableNetwork();
    }
  }

  // ─── Quick Demo Logins (Dev only) ───────────────────────────

  @override
  Future<UserEntity?> quickLoginPassenger() =>
      login('passenger@bustracker.com', 'demo123!');

  @override
  Future<UserEntity?> quickLoginDriver() =>
      login('driver@bustracker.com', 'demo123!');

  @override
  Future<UserEntity?> quickLoginAdmin() =>
      login('admin@bustracker.com', 'demo123!');
}
