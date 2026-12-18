import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/jadwal.dart';

class JadwalService {
  static String? _resolvedUrl;

  List<String> get _candidateUrls {
    if (!kIsWeb && Platform.isAndroid) {
      return [
        'http://10.0.2.2:8000/api/jadwal',
        'http://10.0.2.2/mahasiswa-api/public/api/jadwal',
        'http://10.0.2.2:8001/api/jadwal',
      ];
    }
    return [
      'http://127.0.0.1:8000/api/jadwal',
      'http://mahasiswa-api.test/api/jadwal',
      'http://127.0.0.1:8001/api/jadwal',
    ];
  }

  String get baseUrl => _resolvedUrl ?? _candidateUrls.first;

  Future<List<Jadwal>> getJadwal() async {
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
      return jsonResponse.map((data) => Jadwal.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<Jadwal> createJadwal(Jadwal jadwal) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
      body: json.encode(jadwal.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Jadwal.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create jadwal');
    }
  }

  Future<Jadwal> updateJadwal(int id, Jadwal jadwal) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
      body: json.encode(jadwal.toJson()),
    );

    if (response.statusCode == 200) {
      return Jadwal.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update jadwal');
    }
  }

  Future<void> deleteJadwal(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete jadwal');
    }
  }
}
