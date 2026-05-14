import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../model/user_model.dart';

class authService {
  static const _base_url = 'https://task.itprojects.web.id';

  static const _store = FlutterSecureStorage();
  static const _key = 'token';

  static Future<void> simpanToken(String t) async =>
      await _store.write(key: _key, value: t);

  static Future<String?> ambilToken() async =>
      await _store.read(key: _key);

  static Future<void> hapusToken() async =>
      await _store.delete(key: _key);

  static Future<Map<String, dynamic>> masuk(String nim, String pass) async {
    final endpoint = Uri.parse('$_base_url/api/auth/login');

    final res = await http.post(
      endpoint,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'username': nim, 'password': pass}),
    );

    final json = jsonDecode(res.body);

    if (res.statusCode == 200 && json['success'] == true) {
      await simpanToken(json['data']['token']); 
      return {
        'success': true,
        'token': json['data']['token'],
        'user': UserData.fromJson(json['data']['user']),
      };
    }

    return {'success': false, 'message': json['message'] ?? 'Login gagal'};
  }
}