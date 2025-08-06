import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/fal_result.dart';

class FalApiService {
  static const String _baseUrl = kIsWeb
      ? 'http://localhost:8080'
      : 'http://192.168.115.36:8080';

  /// 🔑 Token getir (her fonksiyonda tekrar yazmamak için)
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  /// 🟢 Fotoğraf yükle ve AI analizi sonucu döndür
  static Future<FalResult?> analyzeImage(File imageFile) async {
    try {
      final token = await _getToken();

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/fortune/upload'),
      );
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final response = await request.send();
      final responseData = await http.Response.fromStream(response);

      if (responseData.statusCode == 200) {
        final data = jsonDecode(responseData.body);
        return FalResult.fromJson(data);
      } else {
        print('❌ ANALYZE API HATASI: ${responseData.statusCode} - '
              '${responseData.body.isNotEmpty ? responseData.body : 'No response body'}');
        return null;
      }
    } catch (e) {
      print('❌ ANALYZE API HATASI: $e');
      return null;
    }
  }

  /// 🟢 Fotoğraf yükle ve sadece yorum döndür (FalService.sendFal yerine)
  static Future<String?> sendFal(String imagePath) async {
    try {
      final token = await _getToken();

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/fortune/upload'),
      );
      request.files.add(await http.MultipartFile.fromPath('file', imagePath));

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final response = await request.send();
      final responseData = await http.Response.fromStream(response);

      if (responseData.statusCode == 200) {
        final data = jsonDecode(responseData.body);
        return data['comment'] ?? data['fortuneText'] ?? '';
      } else {
        print('❌ FAL API HATASI: ${responseData.statusCode} - '
              '${responseData.body.isNotEmpty ? responseData.body : 'No response body'}');
        return null;
      }
    } catch (e) {
      print('❌ FAL API HATASI: $e');
      return null;
    }
  }

  /// 🟢 Geçmiş falları getir
  static Future<List<FalResult>> getHistory() async {
    try {
      final token = await _getToken();

      final response = await http.get(
        Uri.parse('$_baseUrl/fortune/history'),
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => FalResult.fromJson(json)).toList();
      } else {
        print('❌ HISTORY API HATASI: ${response.statusCode} - '
              '${response.body.isNotEmpty ? response.body : 'No response body'}');
        return [];
      }
    } catch (e) {
      print('❌ HISTORY API HATASI: $e');
      return [];
    }
  }

  /// 🟢 Geçmiş fal yorumlarını sadece string olarak getir
  static Future<List<String>> getFalHistoryAsText() async {
    try {
      final token = await _getToken();

      final response = await http.get(
        Uri.parse('$_baseUrl/fortune/history'),
        headers: {
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          return data.map<String>((item) => item['comment']?.toString() ?? '').toList();
        }

        if (data is Map && data['history'] is List) {
          return (data['history'] as List)
              .map<String>((item) => item.toString())
              .toList();
        }
        return [];
      } else {
        print('❌ FAL GEÇMİŞİ HATASI: ${response.statusCode} - '
              '${response.body.isNotEmpty ? response.body : 'No response body'}');
        return [];
      }
    } catch (e) {
      print('❌ FAL GEÇMİŞİ HATASI: $e');
      return [];
    }
  }
}
