import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Login method that also ensures user document exists
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Ensure user document exists in Firestore
      await _ensureUserDocument(userCredential.user!);

      return {'success': true, 'user': userCredential.user};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'code': e.code, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'An unexpected error occurred'};
    }
  }

  // Register method that creates user document
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String fullName,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore
      await _createUserDocument(userCredential.user!, fullName, 'citizen');

      // Send email verification
      await userCredential.user!.sendEmailVerification();

      return {'success': true, 'user': userCredential.user};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'code': e.code, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'An unexpected error occurred'};
    }
  }

  // Backwards-compatible alias used by older UI code
  Future<Map<String, dynamic>> signUp(
    String email,
    String password,
    String fullName,
  ) async {
    return register(email, password, fullName);
  }

  // Send a verification email for the currently logged in user
  Future<Map<String, dynamic>> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return {'success': false, 'message': 'No user signed in'};
      }
      await user.sendEmailVerification();
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // Ensure user document exists (for existing users)
  Future<void> _ensureUserDocument(User user) async {
    final userDoc = await _firestore.collection('users').doc(user.uid).get();

    if (!userDoc.exists) {
      // Create user document if it doesn't exist
      await _createUserDocument(
        user,
        user.email?.split('@').first ?? 'User',
        'citizen',
      );
    } else {
      // Update last login/time if doc exists
      await _firestore.collection('users').doc(user.uid).set({
        'lastLoginAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(
    User user,
    String fullName,
    String role,
  ) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'fullName': fullName,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
      'isEmailVerified': user.emailVerified,
    });
  }

  // Update user profile
  Future<void> updateUserProfile(
    String uid,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _firestore.collection('users').doc(uid).update(updates);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Get user data
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  // Add other auth methods as needed...
  Future<void> setRememberMe(bool remember) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool('remember_me', remember);
  }

  Future<bool> refreshEmailVerificationStatus() async {
    await _auth.currentUser?.reload();
    final verified = _auth.currentUser?.emailVerified ?? false;
    if (_auth.currentUser != null) {
      await _firestore.collection('users').doc(_auth.currentUser!.uid).set({
        'isEmailVerified': verified,
        'lastVerificationCheckAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return verified;
  }

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;
}
