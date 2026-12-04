import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Signs the user in with Google or Apple, upgrading today's anonymous
/// session in place when possible (see `main.dart` for why every install
/// starts out anonymous) so My Vehicles and the profile they've already
/// filled in stay attached to the same account instead of being lost.
/// Only falls back to switching accounts when the chosen Google/Apple
/// identity already belongs to a different Firebase user — e.g. they'd
/// signed in with it on another device before.
class SocialAuthService {
  SocialAuthService._();

  /// Returns null if the user backs out of the Google account picker
  /// rather than throwing — that's a normal outcome, not a failure.
  static Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _signInOrLink(credential);
  }

  /// Throws [SignInWithAppleAuthorizationException] with
  /// [AuthorizationErrorCode.canceled] if the user backs out — callers
  /// should treat that one code as a silent no-op, same as a null return
  /// from [signInWithGoogle].
  static Future<UserCredential> signInWithApple() async {
    final rawNonce = _generateNonce();
    final nonce = _sha256(rawNonce);
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      nonce: nonce,
    );
    final credential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
    );
    return _signInOrLink(credential);
  }

  static Future<UserCredential> _signInOrLink(AuthCredential credential) async {
    final current = FirebaseAuth.instance.currentUser;
    if (current == null || !current.isAnonymous) {
      return FirebaseAuth.instance.signInWithCredential(credential);
    }
    try {
      return await current.linkWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      // Already tied to a different account — sign into that one instead
      // of failing outright. Today's anonymous data stays orphaned under
      // the old uid; that's the expected tradeoff of picking an identity
      // that was already used elsewhere.
      final alreadyLinkedElsewhere =
          e.code == 'credential-already-in-use' || e.code == 'email-already-in-use';
      if (!alreadyLinkedElsewhere) rethrow;
      return FirebaseAuth.instance.signInWithCredential(credential);
    }
  }

  static String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  static String _sha256(String input) => sha256.convert(utf8.encode(input)).toString();
}
