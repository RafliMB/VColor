import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:vcolor_app/services/database_service.dart';
import 'package:flutter/foundation.dart'; // Untuk debugPrint

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // VERSI 7.2.0: Wajib pakai .instance (Singleton)
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance; 

  Stream<User?> get user => _auth.authStateChanges();

  // --- SIGN IN WITH GOOGLE (Versi 7.2.0) ---
  Future<String?> signInWithGoogle() async {
    try {
      // 1. Inisialisasi (Wajib di v7)
      await _googleSignIn.initialize();

      // 2. Mulai Login Interaktif
      // v7 mengganti signIn() menjadi authenticate()
      // Method ini akan melempar error (catch) jika user membatalkan login
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // Cek null safety (meski v7 biasanya throw error, jaga-jaga)
      // if (googleUser == null) {
      //   return "Login dibatalkan user";
      // }

      // 3. Dapatkan Token
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // 4. Buat Credential Firebase
      // accessToken diset NULL karena v7 sudah menghapusnya dari objek authentication
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: null, 
        idToken: googleAuth.idToken,
      );

      // 5. Masuk ke Firebase
      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;

      // 6. Simpan Data ke Firestore
      if (user != null) {
        await DatabaseService(uid: user.uid).updateUserData(
          user.displayName ?? "Google User", 
          user.email ?? ""
        );
      }

      return null; // Berhasil
    } catch (e) {
      debugPrint("Google Sign In Error: $e");
      
      // Deteksi jika user membatalkan login (biasanya error code 'canceled')
      if (e.toString().toLowerCase().contains("canceled")) {
        return "Login dibatalkan";
      }
      
      return "Gagal login: $e";
    }
  }

  // --- SIGN IN EMAIL ---
  Future<String?> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return "$e";
    }
  }

  // --- SIGN UP EMAIL ---
  Future<String?> signUp({required String email, required String password, required String name}) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      if (user != null) {
        await user.updateDisplayName(name);
        await DatabaseService(uid: user.uid).updateUserData(name, email);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return "$e";
    }
  }

  // --- SIGN OUT ---
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint("Logout error: $e");
    }
  }
}