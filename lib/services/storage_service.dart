import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StorageService {
  // GANTI DENGAN DATA DARI DASHBOARD CLOUDINARY ANDA
  final String cloudName = "dhqs0a0bh"; 
  final String uploadPreset = "vcolor_preset"; // Pastikan mode UNSIGNED

  Future<String?> uploadImage(File file, String folderName) async {
    try {
      // URL API Cloudinary
      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

      // Siapkan Request Multipart
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = folderName // Cloudinary support folder otomatis
        ..files.add(await http.MultipartFile.fromPath('file', file.path));
  
      // Kirim Request
      final response = await request.send();

      // Baca Respon
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonMap = jsonDecode(responseString);

      if (response.statusCode == 200) {
        // Ambil URL aman (https)
        return jsonMap['secure_url'];
      } else {
        print("[Cloudinary] Upload Failed: ${jsonMap['error']['message']}");
        return null;
      }
    } catch (e) {
      print("[Cloudinary] Error: $e");
      return null;
    }
  }

  // Fungsi delete (Opsional, API delete butuh signature khusus, 
  // untuk project mahasiswa biasanya skip saja atau biarkan file menumpuk karena gratis)
  Future<void> deleteImage(String imageUrl) async {
    // Kosongkan saja agar tidak error saat dipanggil
    print("Delete image di-skip untuk Cloudinary Unsigned mode");
  }
}