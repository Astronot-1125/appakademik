import 'package:flutter/material.dart';
import 'mahasiswa_view01.dart';
import 'matakuliah_view.dart';
import 'jadwal_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D4ED8),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Home',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFFFFFFFF),
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF1E40AF),
              ),
              child: Column(
                children: [
                  Image.network(
                    'https://uniska-bjm.ac.id/wp-content/uploads/2021/08/logo-uniska-ok-300x300.png',
                    fit: BoxFit.fill,
                    width: 100,
                    height: 90,
                    semanticLabel: 'Logo UNISKA',
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.school,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(
                Icons.emoji_people_rounded,
                color: Color(0xFF1C1B1F),
              ),
              title: const Text(
                'Mahasiswa',
                style: TextStyle(
                  color: Color(0xFF1C1B1F),
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MahasiswaView()),
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(
                Icons.verified_user_sharp,
                color: Color(0xFF1C1B1F),
              ),
              title: const Text(
                'Mata Kuliah',
                style: TextStyle(
                  color: Color(0xFF1C1B1F),
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MatakuliahView(),
                  ),
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(
                Icons.schedule,
                color: Color(0xFF1C1B1F),
              ),
              title: const Text(
                'Jadwal Kuliah',
                style: TextStyle(
                  color: Color(0xFF1C1B1F),
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const JadwalPage()),
                );
              },
            ),
          ],
        ),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'PRAKTIKUM MOBILE SEMESTER 7/8',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF1C1B1F),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
