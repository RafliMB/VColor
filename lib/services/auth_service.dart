import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // PERUBAHAN 1: Gunakan .instance (Singleton), bukan constructor ()
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance; 

  Stream<User?> get user => _auth.authStateChanges();

  // --- FUNGSI LOGIN GOOGLE VERSI 7.2.0 ---
  Future<User?> signInWithGoogle() async {
    try {
      // PERUBAHAN 2: Wajib Initialize dulu
      await _googleSignIn.initialize();

      // PERUBAHAN 3: Gunakan authenticate(), bukan signIn()
      // Method ini akan melempar error jika user membatalkan (cancel)
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // Dapatkan token (Langkah ini masih sama)
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: null,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;

    } catch (e) {
      // PERUBAHAN 4: Tangkap error jika user membatalkan login
      debugPrint("Error / Batal Login: $e");
      return null;
    }
  }

  // --- SIGN OUT ---
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ... (Fungsi signIn/signUp email tetap sama) ...
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } catch (e) {
      rethrow;
    }
  }
}