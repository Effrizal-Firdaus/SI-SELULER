import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../shared/models/pesan_relawan_model.dart';
import '../../auth/services/auth_service.dart';
import 'detail_pesan_user_page.dart';
import 'minta_bantuan_page.dart';
import 'setting_user.dart';

class PesanUserPage extends StatelessWidget {
  const PesanUserPage({super.key});

  Map<String, List<PesanRelawan>> _kelompokkanBerdasarkanTanggal(
    List<PesanRelawan> daftar,
  ) {
    final Map<String, List<PesanRelawan>> hasil = {};
    for (final pesan in daftar) {
      hasil.putIfAbsent(pesan.tanggal, () => []).add(pesan);
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final uid = authService.currentUser?.uid;

    return StreamBuilder<DocumentSnapshot>(
      stream: authService.streamProfilUser(),
      builder: (context, userSnapshot) {
        String namaUser = 'Pengguna';
        if (userSnapshot.hasData && userSnapshot.data!.exists) {
          final data = userSnapshot.data!.data() as Map<String, dynamic>?;
          final namaDb = (data?['nama'] as String? ?? '').trim();
          if (namaDb.isNotEmpty) namaUser = namaDb;
        }

        return Scaffold(
          backgroundColor: const Color(0xFF0B1017),
          body: SafeArea(
            child: StreamBuilder<QuerySnapshot>(
              stream: uid == null
                  ? const Stream<QuerySnapshot>.empty()
                  : FirebaseFirestore.instance
                      .collection('pesan')
                      .where('penerimaUid', isEqualTo: uid)
                      .snapshots(),
              builder: (context, pesanSnapshot) {
                final List<PesanRelawan> daftarPesanFirestore = [];
                if (pesanSnapshot.hasData) {
                  for (final doc in pesanSnapshot.data!.docs) {
                    final d = doc.data() as Map<String, dynamic>;
                    daftarPesanFirestore.add(
                      PesanRelawan(
                        namaRelawan: d['namaRelawan'] as String? ?? 'Relawan',
                        isiPesan: d['isiPesan'] as String? ?? '',
                        tanggal: d['tanggal'] as String? ?? '-',
                        jam: d['jam'] as String? ?? '-',
                      ),
                    );
                  }
                }

                final pesanTerkelompok =
                    _kelompokkanBerdasarkanTanggal(daftarPesanFirestore);

                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 16.0,
                  ),
                  children: [
                    const Text(
                      'Pesan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kotak masuk untuk $namaUser setelah panggilan\nbantuan selesai.',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (pesanSnapshot.connectionState ==
                        ConnectionState.waiting)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(
                            color: Color(0xFF3B62F6),
                          ),
                        ),
                      )
                    else if (pesanTerkelompok.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131B2A),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: const Text(
                          'Belum ada pesan dari relawan untuk akun Anda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                        ),
                      )
                    else
                      ...pesanTerkelompok.entries.map((entry) {
                        final tanggal = entry.key;
                        final daftarPesanPerTanggal = entry.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: 12.0,
                                top: 4.0,
                              ),
                              child: Text(
                                tanggal,
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            ...daftarPesanPerTanggal.map(
                              (pesan) => Padding(
                                padding: const EdgeInsets.only(bottom: 14.0),
                                child: _buildKartuPesan(context, pesan),
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                        );
                      }),
                  ],
                );
              },
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF0B1017),
              border: Border(
                top: BorderSide(color: Color(0xFF1A2332), width: 1),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: 1,
              backgroundColor: const Color(0xFF0B1017),
              elevation: 0,
              selectedItemColor: const Color(0xFF3B62F6),
              unselectedItemColor: const Color(0xFF64748B),
              selectedFontSize: 12,
              unselectedFontSize: 12,
              type: BottomNavigationBarType.fixed,
              onTap: (index) {
                if (index == 0) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MyHomePage()),
                  );
                } else if (index == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingUserPage(),
                    ),
                  );
                }
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.0),
                    child: Icon(Icons.home_outlined),
                  ),
                  label: 'Beranda',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.0),
                    child: Icon(Icons.mail_outline_rounded),
                  ),
                  label: 'Pesan',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4.0),
                    child: Icon(Icons.settings_outlined),
                  ),
                  label: 'Pengaturan',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKartuPesan(BuildContext context, PesanRelawan pesan) {
    return Semantics(
      button: true,
      label:
          'Pesan dari ${pesan.namaRelawan}, pukul ${pesan.jam}. Ketuk untuk membuka detail pesan.',
      child: Material(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPesanUserPage(pesan: pesan),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF1E293B),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF192742),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.mail_outline_rounded,
                        color: Color(0xFF60A5FA),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        pesan.namaRelawan,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      pesan.jam,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  pesan.isiPesan,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Lihat detail',
                      style: TextStyle(
                        color: Color(0xFF60A5FA),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF60A5FA),
                      size: 12,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}