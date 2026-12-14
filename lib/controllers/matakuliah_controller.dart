import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/mata_kuliah.dart';

class ApiService {
  static String? _resolvedUrl;

  List<String> get _candidateUrls {
    if (!kIsWeb && Platform.isAndroid) {
      return [
        'http://10.0.2.2:8000/api/mata-kuliah',
        'http://10.0.2.2/mahasiswa-api/public/api/mata-kuliah',
        'http://10.0.2.2:8001/api/mata-kuliah',
      ];
    }
    return [
      'http://127.0.0.1:8000/api/mata-kuliah',
      'http://mahasiswa-api.test/api/mata-kuliah',
      'http://127.0.0.1:8001/api/mata-kuliah',
    ];
  }

  String get baseUrl => _resolvedUrl ?? _candidateUrls.first;

  Future<List<MataKuliah>> fetchMataKuliah() async {
    http.Response? response;

    for (final url in _candidateUrls) {
      try {
        final res = await http
            .get(Uri.parse(url), headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 3));
        if (res.statusCode == 200) {
          _resolvedUrl = url;
          response = res;
          break;
        }
      } catch (_) {}
    }

    if (response != null && response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => MataKuliah.fromJson(data)).toList();
    } else {
      throw Exception('Gagal untuk load mata kuliah');
    }
  }

  Future<MataKuliah> createMataKuliah(MataKuliah mataKuliah) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
      body: json.encode(mataKuliah.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return MataKuliah.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal Mengambil Data mata kuliah');
    }
  }

  Future<MataKuliah> updateMataKuliah(int id, MataKuliah mataKuliah) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
      body: json.encode(mataKuliah.toJson()),
    );

    if (response.statusCode == 200) {
      return MataKuliah.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal untuk update mata kuliah');
    }
  }

  Future<void> deleteMataKuliah(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Gagal untuk hapus mata kuliah');
    }
  }
}
