/// ─────────────────────────────────────────────────────────────────────────────
///  AppException — unified exception across all layers.
///
///  Use [code] for machine-readable error identifiers (mirrors Firebase codes).
///  Use [message] for user-facing text.
/// ─────────────────────────────────────────────────────────────────────────────

class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'AppException(${code ?? 'unknown'}): $message';

  // ── Common factory constructors ───────────────────────────────────────────

  /// Converts a Firebase Auth error code into a friendly AppException.
  factory AppException.fromFirebaseAuth(String code) {
    final message = switch (code) {
      'user-not-found'        => 'No account found with this email.',
      'wrong-password'        => 'Incorrect password.',
      'email-already-in-use'  => 'An account with this email already exists.',
      'invalid-email'         => 'Please enter a valid email address.',
      'weak-password'         => 'Password must be at least 6 characters.',
      'user-disabled'         => 'This account has been disabled.',
      'too-many-requests'     => 'Too many attempts. Please try again later.',
      'network-request-failed'=> 'Check your internet connection.',
      'invalid-credential'    => 'Invalid email or password.',
      _                       => 'Authentication failed. Please try again.',
    };
    return AppException(message, code: code);
  }

  factory AppException.network() => const AppException(
    'Check your internet connection and try again.',
    code: 'network-error',
  );

  factory AppException.notFound(String entity) => AppException(
    '$entity not found.',
    code: 'not-found',
  );

  factory AppException.permissionDenied() => const AppException(
    'You do not have permission to perform this action.',
    code: 'permission-denied',
  );

  factory AppException.adminNotAllowed() => const AppException(
    'Admin accounts are assigned by the platform. Please contact support.',
    code: 'admin-registration-blocked',
  );
}
