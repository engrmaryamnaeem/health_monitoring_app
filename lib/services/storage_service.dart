import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants/api_config.dart';

/// Handles wound image uploads to Cloudinary.
///
/// Cloud name and upload preset live in lib/core/constants/api_config.dart
/// (gitignored) — see api_config.dart.example.
class StorageService {
  Future<String> uploadWoundImage({
    required File file,
    required String userId,
  }) async {
    if (ApiConfig.cloudinaryCloudName.startsWith('YOUR_') ||
        ApiConfig.cloudinaryUploadPreset.startsWith('YOUR_')) {
      throw Exception(
        'Cloudinary is not configured. Add your cloud name and upload '
        'preset in lib/core/constants/api_config.dart.',
      );
    }

    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/${ApiConfig.cloudinaryCloudName}/upload',
    );

    final request = http.MultipartRequest('POST', url);

    // Required for unsigned Cloudinary upload
    request.fields['upload_preset'] = ApiConfig.cloudinaryUploadPreset;

    // Wound image
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
      ),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception(
        'Cloudinary upload failed: ${response.statusCode}\n$responseBody',
      );
    }

    final data = jsonDecode(responseBody);

    final secureUrl = data['secure_url'];

    if (secureUrl == null) {
      throw Exception('Cloudinary did not return an image URL.');
    }

    return secureUrl;
  }
}
