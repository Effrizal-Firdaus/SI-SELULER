import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../auth/services/auth_service.dart';
import 'edit_profil_relawan_page.dart';

class ProfilRelawanPage extends StatefulWidget {
  const ProfilRelawanPage({super.key});

  @override
  State<ProfilRelawanPage> createState() => _ProfilRelawanPageState();
}

class _ProfilRelawanPageState extends State<ProfilRelawanPage> {
  final AuthService _authService = AuthService();

  String _formatWaktuRelawan(int totalDetik) {
    if (totalDetik < 60) {
      return '${totalDetik}d';
    }
    final jam = totalDetik ~/ 3600;
    final menit = (totalDetik % 3600) ~/ 60;
    final detik = totalDetik % 60;
    if (jam > 0) {
      return '${jam}j ${menit}m';
    }
    return '${menit}m ${detik}d';
  }

  Future<void> _bukaEditProfil(String namaSaatIni) async {
    await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilRelawanPage(namaAwal: namaSaatIni),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _authService.streamProfilUser(),
      builder: (context, snapshot) {
        String nama = 'Relawan';
        int tahunBergabung = DateTime.now().year;
        int orangDibantu = 0;
        int totalPanggilan = 0;
        int totalDetikRelawan = 0;
        double totalRating = 0.0;
        int jumlahPenilai = 0;
        String? fotoBase64;

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          nama = data?['nama'] as String? ?? 'Relawan';
          tahunBergabung =
              (data?['tahunBergabung'] as num?)?.toInt() ?? DateTime.now().year;
          orangDibantu = (data?['orangDibantu'] as num?)?.toInt() ?? 0;
          totalPanggilan = (data?['totalPanggilan'] as num?)?.toInt() ?? 0;
          totalDetikRelawan =
              (data?['totalDetikRelawan'] as num?)?.toInt() ?? 0;
          totalRating = (data?['totalRating'] as num?)?.toDouble() ?? 0.0;
          jumlahPenilai = (data?['jumlahPenilai'] as num?)?.toInt() ?? 0;
          fotoBase64 = data?['fotoBase64'] as String?;
        }

        final double rataRataRating =
            jumlahPenilai > 0 ? totalRating / jumlahPenilai : 5.0;
        final bool isRelawanTerpercaya = rataRataRating >= 4.0;
        final ratingFormatKoma =
            rataRataRating.toStringAsFixed(1).replaceAll('.', ',');
        final ratingFormatTitik = rataRataRating.toStringAsFixed(1);

        return Scaffold(
          backgroundColor: const Color(0xFF0B1017),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Color(0xFF171F2C),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _bukaEditProfil(nama),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Color(0xFF171F2C),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Profil Relawan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1E293B),
                            border: Border.all(
                              color: const Color(0xFF3B62F6),
                              width: 2.5,
                            ),
                          ),
                          child: ClipOval(
                            child: (fotoBase64 != null && fotoBase64.isNotEmpty)
                                ? Image.memory(
                                    base64Decode(fotoBase64),
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(
                                    Icons.person,
                                    color: Color(0xFF60A5FA),
                                    size: 48,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          nama,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Menjadi relawan sejak $tahunBergabung',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF171F2C),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_outline_rounded,
                                color: Color(0xFFFBBF24),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Penilaian $ratingFormatKoma',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'DAMPAK ANDA',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.people_outline_rounded,
                          value: '$orangDibantu',
                          label: 'Orang Dibantu',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.phone_outlined,
                          value: '$totalPanggilan',
                          label: 'Total Panggilan',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.access_time_rounded,
                          value: _formatWaktuRelawan(totalDetikRelawan),
                          label: 'Waktu Relawan',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.star_outline_rounded,
                          value: ratingFormatTitik,
                          label: 'Penilaian',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B2A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF1E293B),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isRelawanTerpercaya
                                ? const Color(0xFF142A22)
                                : const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.workspace_premium_outlined,
                            color: isRelawanTerpercaya
                                ? const Color(0xFF22C55E)
                                : const Color(0xFF94A3B8),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRelawanTerpercaya
                                    ? 'Relawan Terpercaya'
                                    : 'Relawan Aktif',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isRelawanTerpercaya
                                    ? 'Terima kasih telah membantu dengan tulus.'
                                    : 'Terus tingkatkan penilaian bantuan Anda.',
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E293B), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF192742),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF60A5FA),
              size: 20,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}