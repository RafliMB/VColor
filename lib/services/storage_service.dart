import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

class StorageService {
  // GANTI DENGAN DATA DARI DASHBOARD CLOUDINARY ANDA
  final String cloudName = "dhqs0a0bh";
  final String uploadPreset = "vcolor_preset"; // Pastikan mode UNSIGNED

  Future<String?> uploadImage(File file, String folderName) async {
    try {
      // URL API Cloudinary
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      // Siapkan Request Multipart
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] =
            folderName // Cloudinary support folder otomatis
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

  Future<String?> uploadImageFromUrl(String url, String folderName) async {
    try {
      // A. Download gambar dari Server Sementara (Hugging Face)
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // B. Simpan ke file sementara di HP
        final tempDir = await getTemporaryDirectory();
        final tempFile = File(
          '${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        await tempFile.writeAsBytes(response.bodyBytes);

        // C. Upload ke Cloudinary menggunakan fungsi yang sudah ada
        return await uploadImage(tempFile, folderName);
      } else {
        print("[Storage] Gagal download gambar: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("[Storage] Error upload from URL: $e");
      return null;
    }
  }
}
