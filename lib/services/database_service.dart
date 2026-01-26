import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final String uid;
  DatabaseService({required this.uid});

  final CollectionReference userCollection =
      FirebaseFirestore.instance.collection('users');
  final CollectionReference categoriesCollection = 
      FirebaseFirestore.instance.collection('categories');
  final CollectionReference colorsCollection = 
      FirebaseFirestore.instance.collection('colors');

  // --- 1. AMBIL KATEGORI (Untuk Home Page Chips) ---
  Stream<List<String>> get categories {
    return categoriesCollection
        .orderBy('priority') // Kita akan beri nomor urut agar rapi
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc['name'] as String).toList();
    });
  }

  // --- 2. AMBIL WARNA BERDASARKAN KATEGORI (Untuk Halaman Search/Detail) ---
  Stream<List<Map<String, dynamic>>> getColorsByCategory(String category) {
    Query query = colorsCollection;

    if (category != "Semua") {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'name': data['name'],
          'hex': data['hex'],
          'desc': data['desc'],
          'category': data['category'],
        };
      }).toList();
    });
  }

  // --- 3. SEEDING DATA (Jalankan Sekali Saja untuk Isi Database) ---
  Future<void> seedInitialData() async {
    // Data Dummy yang sudah kita siapkan
    final List<Map<String, dynamic>> allColorData = [
      {"category": "Minimalis", "name": "Chantilly Lace", "hex": 0xFFF5F5F5, "desc": "Putih bersih lembut."},
      {"category": "Minimalis", "name": "White Dove", "hex": 0xFFF0EFE9, "desc": "Putih krem hangat."},
      {"category": "Minimalis", "name": "Edgecomb Gray", "hex": 0xFFDCD6C9, "desc": "Abu-abu kecoklatan modern."},
      {"category": "Minimalis", "name": "Black Tar", "hex": 0xFF2B2B2B, "desc": "Hitam arang aksen kuat."},
      {"category": "Pastel", "name": "Honeydew", "hex": 0xFFD6EADF, "desc": "Hijau melon segar."},
      {"category": "Pastel", "name": "Pastel Pink", "hex": 0xFFFFD1DC, "desc": "Merah muda klasik."},
      {"category": "Pastel", "name": "Baby Blue", "hex": 0xFF89CFF0, "desc": "Biru langit cerah."},
      {"category": "Bold", "name": "Prussian Blue", "hex": 0xFF003153, "desc": "Biru laut mewah."},
      {"category": "Bold", "name": "Emerald Green", "hex": 0xFF50C878, "desc": "Hijau permata tajam."},
      {"category": "Bold", "name": "Tangerine", "hex": 0xFFF28500, "desc": "Oranye jeruk energik."},
      {"category": "Vintage", "name": "Moss Green", "hex": 0xFF8A9A5B, "desc": "Hijau lumut klasik."},
      {"category": "Vintage", "name": "Peach Yellow", "hex": 0xFFFADFAD, "desc": "Kuning pucat retro."},
    ];

    final List<String> categoryList = ["Minimalis", "Pastel", "Bold", "Vintage"];

    // A. Upload Kategori
    for (var i = 0; i < categoryList.length; i++) {
      // Gunakan nama kategori sebagai ID dokumen agar tidak duplikat
      await categoriesCollection.doc(categoryList[i]).set({
        'name': categoryList[i],
        'priority': i + 1,
      });
    }

    // B. Upload Warna
    for (var color in allColorData) {
      // Gunakan nama warna sebagai ID
      await colorsCollection.doc(color['name']).set(color);
    }
  }
  
  // --- EXISTING CODE ---
  Future<void> updateUserData(String name, String email, {String? photoUrl}) async {
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
    };
    
    // Jika ada photoUrl baru, tambahkan ke data yang akan disimpan
    if (photoUrl != null) {
      data['photo_url'] = photoUrl;
    }

    return await userCollection.doc(uid).set(data, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot> get userData {
    return userCollection.doc(uid).snapshots();
  }

  // Referensi ke sub-collection 'favorites' milik user tertentu
  CollectionReference get favoritesCollection {
    return userCollection.doc(uid).collection('favorites');
  }

  // 1. Tambah Warna ke Favorit
  Future<void> addFavorite(String colorName, int colorValue) async {
    // colorName sebagai ID dokumen agar tidak ada duplikat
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

  Future<void> updateHistory({
    required String docId,
    required String imageUrl,
    required String colorName,
    required int colorValue,
  }) async {
    try {
      await historyCollection.doc(docId).update({
        'image_url': imageUrl,
        'color_name': colorName,
        'color_value': colorValue,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Error updating history: $e");
      rethrow;
    }
  }
}