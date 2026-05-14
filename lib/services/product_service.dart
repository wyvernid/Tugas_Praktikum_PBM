import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/product_model.dart';
import 'auth_service.dart';

class productService {
  static const _base_url = 'https://task.itprojects.web.id';

  static Future<Map<String, String>> _headers() async {
    final tkn = await authService.ambilToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $tkn', 
    };
  }

  static Future<List<ProductData>> ambilProduk() async {
    final res = await http.get(
      Uri.parse('$_base_url/api/products'),
      headers: await _headers(),
    );

    final json = jsonDecode(res.body);

    if (res.statusCode == 200 && json['success'] == true) {
      final List raw = json['data']['products'];
      return raw.map((e) => ProductData.fromJson(e)).toList();
    }

    throw Exception(json['message'] ?? 'Gagal mengambil data');
  }

  static Future<bool> tambahProduk({
    required String nama,
    required int harga,
    required String deskripsi,
  }) async {
    final res = await http.post(
      Uri.parse('$_base_url/api/products'),
      headers: await _headers(),
      body: jsonEncode({
        'name': nama,
        'price': harga,
        'description': deskripsi,
      }),
    );

    final json = jsonDecode(res.body);
    return res.statusCode == 201 && json['success'] == true;
  }

  // Hapus produk (soft delete)
  static Future<bool> hapusProduk(int id) async {
    final res = await http.delete(
      Uri.parse('$_base_url/api/products/$id'),
      headers: await _headers(),
    );

    final json = jsonDecode(res.body);
    return json['success'] == true;
  }

  static Future<Map<String, dynamic>> kumpulkanTugas({
    required String nama,
    required int harga,
    required String deskripsi,
    required String urlGithub,
  }) async {
    final res = await http.post(
      Uri.parse('$_base_url/api/products/submit'),
      headers: await _headers(),
      body: jsonEncode({
        'name': nama,
        'price': harga,
        'description': deskripsi,
        'github_url': urlGithub,
      }),
    );

    final json = jsonDecode(res.body);

    if (res.statusCode == 201 && json['success'] == true) {
      return {'success': true, 'message': json['message']};
    }

    return {'success': false, 'message': json['message'] ?? 'Gagal submit'};
  }
}