import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/mahasiswa.dart';

class MahasiswaController extends GetxController {
  var mahasiswaList = <Mahasiswa>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var isDarkGlow = true.obs;
  String? _resolvedUrl;

  void toggleTheme() {
    isDarkGlow.value = !isDarkGlow.value;
  }

  List<String> get _candidateUrls {
    if (!kIsWeb && Platform.isAndroid) {
      return [
        'http://10.0.2.2/mahasiswa-api/public/api/mahasiswa',
        'http://10.0.2.2:8000/api/mahasiswa',
        'http://10.0.2.2:8001/api/mahasiswa',
      ];
    }
    return [
      'http://mahasiswa-api.test/api/mahasiswa',
      'http://127.0.0.1:8000/api/mahasiswa',
      'http://127.0.0.1:8001/api/mahasiswa',
    ];
  }

  String get apiUrl => _resolvedUrl ?? _candidateUrls.first;

  Map<String, dynamic> _normalizePayload(Mahasiswa mahasiswa) {
    final payload = mahasiswa.toJson();
    final rawSex = (payload['sex'] ?? '').toString().trim().toLowerCase();
    if (rawSex.startsWith('l')) {
      payload['sex'] = 'L';
    } else if (rawSex.startsWith('p')) {
      payload['sex'] = 'P';
    }
    return payload;
  }

  @override
  void onInit() {
    super.onInit();
    tangkapDataMahasiswa();
  }

  Future<void> tangkapDataMahasiswa() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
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
        List<dynamic> data = json.decode(response.body);
        mahasiswaList.value =
            data.map((item) => Mahasiswa.fromJson(item)).toList();
      } else {
        errorMessage.value = 'Gagal memuat data mahasiswa dari server API.';
      }
    } catch (e) {
      errorMessage.value = 'Tidak dapat terhubung ke server API.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addMahasiswa(Mahasiswa mahasiswa) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: json.encode(_normalizePayload(mahasiswa)),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      mahasiswaList.add(Mahasiswa.fromJson(json.decode(response.body)));
    } else {
      throw Exception('Gagal Simpan Data mahasiswa: ${response.body}');
    }
  }

  Future<void> updateMahasiswa(int id, Mahasiswa mahasiswa) async {
    final response = await http.put(
      Uri.parse('$apiUrl/$id'),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: json.encode(_normalizePayload(mahasiswa)),
    );

    if (response.statusCode == 200) {
      final index = mahasiswaList.indexWhere((m) => m.id == id);
      if (index != -1) {
        mahasiswaList[index] =
            Mahasiswa.fromJson(json.decode(response.body));
      }
    } else {
      throw Exception('Gagal Ubah Data mahasiswa: ${response.body}');
    }
  }

  Future<void> deleteMahasiswa(int id) async {
    final response = await http.delete(
      Uri.parse('$apiUrl/$id'),
      headers: {"Accept": "application/json"},
    );

    if (response.statusCode == 204 || response.statusCode == 200) {
      mahasiswaList.removeWhere((m) => m.id == id);
    } else {
      throw Exception('Gagal Hapus Data mahasiswa');
    }
  }

  Future<void> simpanMahasiswa(Mahasiswa mahasiswa) async {
    await addMahasiswa(mahasiswa);
  }

  Future<void> ubahMahasiswa(int id, Mahasiswa mahasiswa) async {
    await updateMahasiswa(id, mahasiswa);
  }

  Future<void> hapusMahasiswa(int id) async {
    await deleteMahasiswa(id);
  }
}
