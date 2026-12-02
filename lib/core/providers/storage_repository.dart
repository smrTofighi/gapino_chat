import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageRepositoryProvider = Provider((ref) => StorageRepository());

class StorageRepository {
  // Set this to the API key obtained from the service.
  final String apiKey = '111f56eb2ccc9b6429184a77ad89f9fc';

  Future<String> storeFileToFirebase(String path, File file) async {
    try {
      // Create a multipart file-upload request.
      final request = http.MultipartRequest(
        'POST', 
        Uri.parse('https://api.imgbb.com/1/upload?key=$apiKey'),
      );
      
      // Add the image file to the request.
      request.files.add(await http.MultipartFile.fromPath('image', file.path));

      // Send the request and read the server response.
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final result = json.decode(responseData);

      if (result['success'] == true) {
        // The server returns a permanent direct URL for the image.
        return result['data']['url']; 
      } else {
        throw Exception('خطا در آپلود عکس');
      }
    } catch (e) {
      throw Exception('خطا در ارتباط با سرور آپلود: $e');
    }
  }
}