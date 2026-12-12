import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../auth/services/auth_service.dart';
import '../../../shared/services/bahasa_app.dart';
import 'cari_relawan_page.dart' show FindingVolunteerPage;
import 'pesan_user_page.dart';
import 'setting_user.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BahasaApp.kodeBahasa,
      builder: (context, _, __) {
        return StreamBuilder<DocumentSnapshot>(
          stream: _authService.streamProfilUser(),
          builder: (context, snapshot) {
            String namaDepan = BahasaApp.teks('Pengguna', 'User');
            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>?;
              final namaLengkap = (data?['nama'] as String? ?? '').trim();
              if (namaLengkap.isNotEmpty) {
                namaDepan = namaLengkap
                    .split(RegExp(r'\s+'))
                    .firstWhere(
                      (kata) => RegExp(r'[a-zA-Z0-9]').hasMatch(kata),
                      orElse: () => namaLengkap,
                    );
              }
            }

            return Scaffold(
              backgroundColor: const Color(0xFF0B1017),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 12.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              '${BahasaApp.teks('Halo', 'Hello')}, $namaDepan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingUserPage(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: Color(0xFF1B2330),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.settings_outlined,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const FindingVolunteerPage(),
                            ),
                          ),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B62F6),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  BahasaApp.teks(
                                    'MINTA BANTUAN',
                                    'REQUEST ASSISTANCE',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  BahasaApp.teks(
                                    'Terhubung dengan relawan',
                                    'Connect with a volunteer',
                                  ),
                                  style: const TextStyle(
                                    color: Color(0xFFE0E7FF),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0B1017),
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFF1A2332),
                      width: 1,
                    ),
                  ),
                ),
                child: BottomNavigationBar(
                  currentIndex: _selectedIndex,
                  onTap: (index) {
                    if (index == 1) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PesanUserPage(),
                        ),
                      );
                    } else if (index == 2) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingUserPage(),
                        ),
                      );
                    } else {
                      setState(() {
                        _selectedIndex = index;
                      });
                    }
                  },
                  backgroundColor: const Color(0xFF0B1017),
                  elevation: 0,
                  selectedItemColor: const Color(0xFF3B62F6),
                  unselectedItemColor: const Color(0xFF64748B),
                  selectedFontSize: 12,
                  unselectedFontSize: 12,
                  type: BottomNavigationBarType.fixed,
                  items: [
                    BottomNavigationBarItem(
                      icon: const Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        child: Icon(Icons.home_outlined),
                      ),
                      label: BahasaApp.teks('Beranda', 'Home'),
                    ),
                    BottomNavigationBarItem(
                      icon: const Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        child: Icon(Icons.mail_outline_rounded),
                      ),
                      label: BahasaApp.teks('Pesan', 'Messages'),
                    ),
                    BottomNavigationBarItem(
                      icon: const Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        child: Icon(Icons.settings_outlined),
                      ),
                      label: BahasaApp.teks('Pengaturan', 'Settings'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}