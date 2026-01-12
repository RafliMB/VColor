import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:camera/camera.dart';

class ApiService {
  final String baseUrl = "http://10.233.82.178:5000/api/mobile";

  Future<Map<String, dynamic>> uploadAndProcess(
    XFile imageFile,
    String hexColor,
  ) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/process'));

    request.fields['color'] = hexColor;
    final bytes = await imageFile.readAsBytes();

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: imageFile.name.isNotEmpty ? imageFile.name : "upload_camera.jpg",
      ),
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal memproses gambar: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> recolorImage({
    required String maskId,
    required String sourceId,
    required String hexColor,
  }) async {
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
  }
}
