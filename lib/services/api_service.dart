import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ApiService {
  // final String baseUrl = "http://localhost:5000/api/mobile";
  final String baseUrl = "https://parablastic-etiologically-shin.ngrok-free.dev/api/mobile";

  Future<bool> sendRating({
    required String name,
    required String email,
    required String? photoUrl,
    required int rating,
    required String message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/rating'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "picture": photoUrl,
          "rating": rating,
          "message": message,
        }),
      );

      if (response.statusCode == 200) {
        print("Rating sukses dikirim!");
        return true;
      } else {
        print("Gagal rating: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error koneksi rating: $e");
      return false;
    }
  }

  // Mengirim gambar ke backend untuk segmentasi (Support Web & Mobile)
  Future<Map<String, dynamic>> uploadAndProcess(
    XFile imageFile,
    String hexColor,
  ) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/process'));

      // 1. Kirim data warna yang dipilih user
      request.fields['color'] = hexColor;

      // 2. Baca file sebagai Bytes (Universal: Web, Android, iOS)
      // Kita tidak menggunakan path karena di Web path tidak bisa diakses langsung.
      final Uint8List originalBytes = await imageFile.readAsBytes();

      // 3. Kompresi Gambar (Menggunakan Bytes/List)
      // compressWithList didukung di semua platform termasuk Web.
      final Uint8List compressedBytes = await FlutterImageCompress.compressWithList(
        originalBytes,
        minWidth: 800,
        minHeight: 800,
        quality: 75,
        rotate: 0,
        autoCorrectionAngle: true,
        keepExif: true,
      );
      // 4. Masukkan file hasil kompresi ke request
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          compressedBytes,
          filename: "compressed_upload.jpg", 
        ),
      );

      // 5. Kirim ke Server
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Server Error (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      throw Exception('Gagal memproses gambar: $e');
    }
  }

  /// Mengubah warna dinding berdasarkan Mask ID yang sudah ada
  Future<Map<String, dynamic>> recolorImage({
    required String maskId,
    required String sourceId,
    required String hexColor,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/recolor'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "mask_id": maskId,
          "source_id": sourceId,
          "color": hexColor,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Gagal recolor: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error koneksi recolor: $e');
    }
  }

  /// Mendapatkan estimasi komposisi campuran cat (CMYK/Mixing Ratio)
  Future<Map<String, dynamic>> getColorComposition(int r, int g, int b) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/color-composition'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "r": r,
          "g": g,
          "b": b,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        // Return nilai default (0) jika gagal, agar UI tidak crash
        return {"putih": 0, "merah": 0, "kuning": 0, "hitam": 0};
      }
    } catch (e) {
      print("Error fetching composition: $e");
      return {"putih": 0, "merah": 0, "kuning": 0, "hitam": 0};
    }
  }
}