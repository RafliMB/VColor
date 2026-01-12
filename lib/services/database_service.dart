import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final String uid;
  DatabaseService({required this.uid});

  final CollectionReference userCollection =
      FirebaseFirestore.instance.collection('users');

  // --- EXISTING CODE ---
  Future<void> updateUserData(String name, String email) async {
    return await userCollection.doc(uid).set({
      'name': name,
      'email': email,
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot> get userData {
    return userCollection.doc(uid).snapshots();
  }
  // ---------------------

  // --- KODE BARU UNTUK BACKEND FAVORIT ---

  // Referensi ke sub-collection 'favorites' milik user tertentu
  CollectionReference get favoritesCollection {
    return userCollection.doc(uid).collection('favorites');
  }

  // 1. Tambah Warna ke Favorit
  Future<void> addFavorite(String colorName, int colorValue) async {
    // Kita gunakan colorName sebagai ID dokumen agar tidak ada duplikat
    return await favoritesCollection.doc(colorName).set({
      'name': colorName,
      'color_value': colorValue, // Simpan integer warna (misal: 0xFFFFFF00)
      'added_at': FieldValue.serverTimestamp(),
    });
  }

  // 2. Hapus Warna dari Favorit
  Future<void> removeFavorite(String colorName) async {
    return await favoritesCollection.doc(colorName).delete();
  }

  Future<void> deleteScanHistory(String docId) async {
    return await historyCollection.doc(docId).delete();
  }

  // 3. Ambil List Warna Favorit (Stream)
  Stream<List<Map<String, dynamic>>> get favoriteColors {
    return favoritesCollection
        .orderBy('added_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'name': data['name'] ?? '',
          'color_value': data['color_value'] ?? 0xFFFFFFFF,
        };
      }).toList();
    });
  }

  // 4. Cek apakah warna sudah difavoritkan (untuk UI icon)
  Stream<bool> isFavorite(String colorName) {
    return favoritesCollection.doc(colorName).snapshots().map((doc) => doc.exists);
  }
CollectionReference get historyCollection {
    return userCollection.doc(uid).collection('history');
  }

  // Simpan hasil scan kamera ke database
  Future<DocumentReference<Object?>> saveScanHistory({
    required String imageUrl,
    required String originalUrl,
    required String maskId,
    required String sourceId,
    required String colorName,
    required int colorValue,
  }) async {
    return await historyCollection.add({
      'image_url': imageUrl,
      'original_url': originalUrl,
      'mask_id': maskId,
      'source_id': sourceId,
      'color_name': colorName,
      'color_value': colorValue,
      'scanned_at': FieldValue.serverTimestamp(),
    });
  }

  // Ambil data riwayat scan (untuk halaman History nanti)
  Stream<List<Map<String, dynamic>>> get scanHistory {
    return historyCollection
        .orderBy('scanned_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'image_url': data['image_url'] ?? '',
          'original_url': data['original_url'] ?? '',
          'mask_id': data['mask_id'] ?? '',
          'source_id': data['source_id'] ?? '',
          'color_name': data['color_name'] ?? 'Unknown',
          'color_value': data['color_value'] ?? 0xFFFFFFFF,
          'scanned_at': data['scanned_at'],
        };
      }).toList();
    });
  }
}