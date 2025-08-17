import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  final String _baseUrl;

  ApiService(this._baseUrl);

  Future<Uint8List> processImage({
    required File modelImage,
    required File clothImage,
    String modelType = 'hd', 
    int category = 0,     
  }) async {
    final url = Uri.parse('$_baseUrl/process_image');
    final headers = {'Content-Type': 'application/json'};

    final modelImageBytes = await modelImage.readAsBytes();
    final clothImageBytes = await clothImage.readAsBytes();

    // Mã hóa bytes thành chuỗi Base64
    final String modelImageBase64 = base64Encode(modelImageBytes);
    final String clothImageBase64 = base64Encode(clothImageBytes);

    final body = jsonEncode({
      'model_image': modelImageBase64,
      'cloth_image': clothImageBase64,
      'model_type': modelType,
      'category': category,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // Giả sử API trả về dữ liệu bytes của ảnh kết quả trực tiếp
        return response.bodyBytes;
      } else {
        String errorMessage = 'Lỗi không xác định từ máy chủ';
        try {
          final errorJson = jsonDecode(response.body);
          errorMessage = errorJson['error'] ?? 'Không có thông báo lỗi.';
        } catch (e) {
          // Nếu body phản hồi không phải là JSON, sử dụng body thô
          errorMessage = response.body;
        }
        throw Exception(
          'Xử lý ảnh thất bại. Trạng thái: ${response.statusCode}, Tin nhắn: $errorMessage',
        );
      }
    } catch (e) {
      throw Exception('Không thể kết nối đến máy chủ hoặc xử lý yêu cầu: $e');
    }
  }
}