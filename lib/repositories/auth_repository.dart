// lib/repositories/auth_repository.dart
// Handles Firebase Authentication: anonymous, email, Google, and account linking.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  /// Stream of auth state changes — null means signed out
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Current user (may be anonymous)
  User? get currentUser => _auth.currentUser;

  /// Sign in anonymously. Creates a guest account silently on first launch.
  Future<UserCredential> signInAnonymously() async {
    final credential = await _auth.signInAnonymously();
    // Create the user document in Firestore if it doesn't exist
    await _ensureUserDocument(credential.user!);
    return credential;
  }

  /// Sign in with email/password (for account linking or direct sign-in)
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Create a new email account
  Future<UserCredential> createEmailAccount({
    required String email,
    required String password,
  }) async {
    return _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  /// Link anonymous account to email/password — preserves all Firestore data!
  Future<UserCredential> linkAnonymousToEmail({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) {
      throw Exception('No anonymous user to link');
    }
    final credential = EmailAuthProvider.credential(email: email, password: password);
    final result = await user.linkWithCredential(credential);
    await _updateUserDocument(result.user!);
    return result;
  }

  /// Sign in with Google (for account linking or direct sign-in)
  Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user cancelled

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  /// Link anonymous account to Google — preserves all Firestore data!
  Future<UserCredential?> linkAnonymousToGoogle() async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) {
      throw Exception('No anonymous user to link');
    }

    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    try {
      final result = await user.linkWithCredential(credential);
      await _updateUserDocument(result.user!);
      return result;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use') {
        // The Google account is already linked to another Firebase account.
        // This is an edge case: user has two accounts. We throw with context.
        throw GoogleAccountAlreadyInUseException(
          'This Google account is already linked to another Bijli Hisab account. '
          'Please sign out and sign in with that Google account instead.',
          credential: e.credential,
        );
      }
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Delete user account and all their Firestore data
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Delete all Firestore data under /users/{uid}
    await _deleteUserData(user.uid);

    // Delete the Firebase Auth account
    await user.delete();
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ─── Private helpers ──────────────────────────────────────────────────────

  Future<void> _ensureUserDocument(User user) async {
    final doc = _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid);
    final snapshot = await doc.get();
    if (!snapshot.exists) {
      await doc.set({
        'uid': user.uid,
        'isAnonymous': user.isAnonymous,
        'email': user.email,
        'displayName': user.displayName,
        'createdAt': FieldValue.serverTimestamp(),
        'languagePref': 'en',
        'themePref': 'system',
      });
    }
  }

  Future<void> _updateUserDocument(User user) async {
    final doc = _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid);
    await doc.update({
      'isAnonymous': user.isAnonymous,
      'email': user.email,
      'displayName': user.displayName,
      'linkedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _deleteUserData(String uid) async {
    final userDoc = _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid);

    // Delete subcollections — meters and their nested readings/bills
    final meters = await userDoc
        .collection(AppConstants.metersCollection)
        .get();

    for (final meter in meters.docs) {
      // Delete readings subcollection
      final readings = await meter.reference
          .collection(AppConstants.readingsCollection)
          .get();
      for (final r in readings.docs) {
        await r.reference.delete();
      }
      // Delete bills subcollection
      final bills = await meter.reference
          .collection(AppConstants.billsCollection)
          .get();
      for (final b in bills.docs) {
        await b.reference.delete();
      }
      await meter.reference.delete();
    }

    // Delete alerts
    final alerts = await userDoc
        .collection(AppConstants.alertsCollection)
        .get();
    for (final a in alerts.docs) {
      await a.reference.delete();
    }

    // Delete settings
    await userDoc
        .collection('settings')
        .doc(AppConstants.settingsDoc)
        .delete();

    // Delete the user document itself
    await userDoc.delete();
  }
}

class GoogleAccountAlreadyInUseException implements Exception {
  final String message;
  final AuthCredential? credential;
  const GoogleAccountAlreadyInUseException(this.message, {this.credential});
  @override
  String toString() => message;
}
