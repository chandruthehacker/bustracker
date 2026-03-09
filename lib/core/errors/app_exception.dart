/// Custom exception hierarchy for the app
/// 
/// All app exceptions extend [AppException] which provides a user-friendly
/// [message] and optional [code] for programmatic handling.
sealed class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException($code): $message';
}

/// Authentication-related errors (login, register, sign out)
class AuthException extends AppException {
  const AuthException(super.message, {super.code});

  factory AuthException.invalidEmail() =>
      const AuthException('Please enter a valid email address', code: 'invalid-email');

  factory AuthException.weakPassword() =>
      const AuthException('Password must be at least 6 characters', code: 'weak-password');

  factory AuthException.emailInUse() =>
      const AuthException('An account with this email already exists', code: 'email-already-in-use');

  factory AuthException.wrongPassword() =>
      const AuthException('Incorrect password. Please try again', code: 'wrong-password');

  factory AuthException.userNotFound() =>
      const AuthException('No account found with this email', code: 'user-not-found');

  factory AuthException.userDisabled() =>
      const AuthException('This account has been disabled', code: 'user-disabled');

  factory AuthException.userBanned() =>
      const AuthException('Your account has been banned. Contact admin.', code: 'user-banned');

  factory AuthException.pendingApproval() =>
      const AuthException('Your driver registration is pending admin approval', code: 'pending-approval');

  factory AuthException.unknown([String? msg]) =>
      AuthException(msg ?? 'An unexpected authentication error occurred', code: 'unknown');

  /// Parse Firebase Auth error codes into user-friendly messages
  factory AuthException.fromFirebase(String code, [String? msg]) {
    return switch (code) {
      'invalid-email' => AuthException.invalidEmail(),
      'wrong-password' || 'invalid-credential' => AuthException.wrongPassword(),
      'user-not-found' => AuthException.userNotFound(),
      'user-disabled' => AuthException.userDisabled(),
      'email-already-in-use' => AuthException.emailInUse(),
      'weak-password' => AuthException.weakPassword(),
      'too-many-requests' => const AuthException('Too many attempts. Please try later.', code: 'too-many-requests'),
      'network-request-failed' => const AuthException('Network error. Check your connection.', code: 'network-error'),
      _ => AuthException.unknown(msg),
    };
  }
}

/// Location/GPS related errors
class LocationException extends AppException {
  const LocationException(super.message, {super.code});

  factory LocationException.serviceDisabled() =>
      const LocationException('Location services are disabled. Please enable them.', code: 'service-disabled');

  factory LocationException.permissionDenied() =>
      const LocationException('Location permission denied. Please grant access.', code: 'permission-denied');

  factory LocationException.permissionDeniedForever() =>
      const LocationException('Location permission permanently denied. Enable in settings.', code: 'permission-denied-forever');

  factory LocationException.tooFarFromStart() =>
      const LocationException('You must be within 200m of the route start to begin a trip.', code: 'too-far-from-start');
}

/// Firestore/Database read-write errors
class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.code});

  factory DatabaseException.notFound(String what) =>
      DatabaseException('$what not found', code: 'not-found');

  factory DatabaseException.permissionDenied() =>
      const DatabaseException('You don\'t have permission for this action', code: 'permission-denied');

  factory DatabaseException.unknown([String? msg]) =>
      DatabaseException(msg ?? 'A database error occurred', code: 'unknown');
}

/// Trip-related errors
class TripException extends AppException {
  const TripException(super.message, {super.code});

  factory TripException.alreadyActive() =>
      const TripException('You already have an active trip. End it first.', code: 'already-active');

  factory TripException.noRoute() =>
      const TripException('Please create a route before starting a trip.', code: 'no-route');

  factory TripException.notApproved() =>
      const TripException('Your driver account is not yet approved.', code: 'not-approved');
}

/// Network / connectivity errors
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});

  factory NetworkException.noConnection() =>
      const NetworkException('No internet connection. Please check your network.', code: 'no-connection');

  factory NetworkException.timeout() =>
      const NetworkException('Request timed out. Please try again.', code: 'timeout');

  factory NetworkException.serverError([int? statusCode]) =>
      NetworkException(
        'Server error${statusCode != null ? ' ($statusCode)' : ''}. Please try again later.',
        code: 'server-error',
      );

  factory NetworkException.apiError(String detail) =>
      NetworkException(detail, code: 'api-error');
}

/// Route / directions errors
class RouteCreationException extends AppException {
  const RouteCreationException(super.message, {super.code});

  factory RouteCreationException.noRoutesFound() =>
      const RouteCreationException(
        'No routes found for the selected locations. Try nearby or reachable points.',
        code: 'no-routes',
      );

  factory RouteCreationException.invalidLocations() =>
      const RouteCreationException(
        'The selected locations are too far apart or not connected by road.',
        code: 'invalid-locations',
      );

  factory RouteCreationException.apiQuotaExceeded() =>
      const RouteCreationException(
        'Maps API limit reached. Please try again later.',
        code: 'quota-exceeded',
      );
}

/// Helper to extract a user-friendly message from any error object.
String friendlyErrorMessage(Object error) {
  if (error is AppException) return error.message;
  final s = error.toString();
  // Firebase Firestore errors
  if (s.contains('permission-denied') || s.contains('PERMISSION_DENIED')) {
    return 'You don\'t have permission for this action.';
  }
  if (s.contains('not-found') || s.contains('NOT_FOUND')) {
    return 'The requested data was not found.';
  }
  if (s.contains('unavailable') || s.contains('UNAVAILABLE')) {
    return 'Service temporarily unavailable. Please try again.';
  }
  // Network errors
  if (s.contains('SocketException') || s.contains('network') || s.contains('NetworkException')) {
    return 'Network error. Please check your connection.';
  }
  if (s.contains('TimeoutException') || s.contains('timed out')) {
    return 'Request timed out. Please try again.';
  }
  // Generic fallback
  return 'Something went wrong. Please try again.';
}
