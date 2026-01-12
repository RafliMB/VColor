import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:developer';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Fungsi untuk upload gambar kamera
  Future<String?> uploadImage(File imageFile, String folderName) async {
    try {
      // Buat nama file unik berdasarkan waktu (timestamp)
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Referensi path di Firebase Storage: images/scan_history/1709823.jpg
      Reference ref = _storage.ref().child('images/$folderName/$fileName');

      // Mulai upload
      UploadTask uploadTask = ref.putFile(imageFile);

      // Tunggu hingga selesai
      TaskSnapshot snapshot = await uploadTask;

      // Ambil URL download agar bisa disimpan di database
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      log(
        "Error uploading image",
        error: e,
        name: "StorageService", // Tag agar mudah difilter
      );
      return null;
    }
  }
}
