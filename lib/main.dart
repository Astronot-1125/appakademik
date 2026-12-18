import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'views/homescreen.dart';
import 'views/mahasiswa_view01.dart';
import 'views/matakuliah_view.dart';
import 'views/jadwal_view.dart';
import 'views/tambah_mahasiswa.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Mahasiswa App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const HomeScreen()),
        GetPage(name: '/MahasiswaView', page: () => MahasiswaView()),
        GetPage(name: '/MatakuliahView', page: () => const MatakuliahView()),
        GetPage(name: '/JadwalPage', page: () => const JadwalPage()),
        GetPage(
          name: '/TambahMahasiswaView',
          page: () => TambahMahasiswaView(),
        ),
      ],
    );
  }
}
