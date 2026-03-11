import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kategori_dto.dart';

class KategoriService {
  static const String _baseUrl = 'http://localhost:5112';
  static const String _endpoint = '$_baseUrl/api/kategori';

  Future<List<KategoriDto>> getAll() async {
    final response = await http.get(Uri.parse(_endpoint));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => KategoriDto.fromJson(e)).toList();
    }
    throw Exception('Kategoriler yüklenemedi: ${response.statusCode}');
  }

  Future<KategoriDto> getById(int id) async {
    final response = await http.get(Uri.parse('$_endpoint/$id'));
    if (response.statusCode == 200) {
      return KategoriDto.fromJson(jsonDecode(response.body));
    }
    throw Exception('Kategori bulunamadı: ${response.statusCode}');
  }

  Future<void> create(String ad, String? aciklama) async {
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'ad': ad, 'aciklama': aciklama}),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Eklenemedi: ${response.statusCode}');
    }
  }

  Future<void> update(int id, String ad, String? aciklama) async {
    final response = await http.put(
      Uri.parse('$_endpoint/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'ad': ad, 'aciklama': aciklama}),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Güncellenemedi: ${response.statusCode}');
    }
  }

  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_endpoint/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Silinemedi: ${response.statusCode}');
    }
  }
}
