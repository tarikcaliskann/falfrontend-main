import 'dart:convert';
import 'package:flutter/foundation.dart'; // kIsWeb için
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Web ve Mobile için farklı base URL
  static const String _baseUrl = kIsWeb
      ? 'http://localhost:8080'       // Chrome/Web
      : 'http://192.168.115.36:8080'; // Mobile (aynı Wi-Fi'de)

  static Future<bool> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print('REGISTER ERROR: ${response.statusCode} - ${response.body}');
      return false;
    }
  }

  static Future<bool> login(String identifier, String password) async {
    final body = {
      'password': password,
    };

    // Eğer identifier '@' içeriyorsa email olarak gönder
    if (identifier.contains('@')) {
      body['email'] = identifier;
    } else {
      body['username'] = identifier;
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['accessToken']);
      await prefs.setString('refreshToken', data['refreshToken']);
      return true;
    } else {
      print('LOGIN ERROR: ${response.statusCode} - ${response.body}');
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('refreshToken');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');

    if (refreshToken == null) return;

    final response = await http.post(
      Uri.parse('$_baseUrl/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await prefs.setString('token', data['accessToken']);
    } else {
      print('REFRESH TOKEN ERROR: ${response.statusCode} - ${response.body}');
    }
  }
}
