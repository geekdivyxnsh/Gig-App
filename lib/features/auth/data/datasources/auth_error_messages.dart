/// Maps FirebaseAuthException codes to messages a user can act on.
abstract final class AuthErrorMessages {
  static String fromCode(String code) => switch (code) {
        // Newer Firebase projects return `invalid-credential` for both a
        // wrong password and an unknown email (email-enumeration protection).
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          'Incorrect email or password. Please try again.',
        'invalid-email' => 'That email address doesn\'t look right.',
        'user-disabled' => 'This account has been disabled.',
        'email-already-in-use' =>
          'An account already exists for this email. Try logging in.',
        'weak-password' => 'Choose a stronger password (6+ characters).',
        'too-many-requests' =>
          'Too many attempts. Please wait a moment and try again.',
        'network-request-failed' =>
          'No internet connection. Check your network and try again.',
        // `configuration-not-found`: Authentication was never set up for
        // the Firebase project (Console → Authentication → Get started).
        'operation-not-allowed' || 'configuration-not-found' =>
          'Email/password sign-in is not enabled for this app.',
        _ => 'Something went wrong. Please try again.',
      };
}
