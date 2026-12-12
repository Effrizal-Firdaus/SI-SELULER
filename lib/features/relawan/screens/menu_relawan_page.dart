import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../auth/services/auth_service.dart';
import '../../../shared/screens/tampilan_call_page.dart';
import '../../../shared/services/bahasa_app.dart';
import '../../../shared/services/call_service.dart';
import '../../../shared/widgets/notifikasi_atas.dart';
import 'panggilan_masuk_page.dart';
import 'profil_relawan_page.dart';
import 'setting_relawan_page.dart';

class MenuRelawanPage extends StatefulWidget {
  const MenuRelawanPage({super.key});

  @override
  State<MenuRelawanPage> createState() => _MenuRelawanPageState();
}

class _MenuRelawanPageState extends State<MenuRelawanPage> {
  final AuthService _authService = AuthService();
  final CallService _callService = CallService();
  int _selectedIndex = 0;
  bool _sedangMenerima = false;

  bool _isOnlineSaatIni = true;
  String _namaRelawanSaatIni = 'Relawan';
  final Set<String> _callIdSudahDitampilkan = {};
  StreamSubscription<QuerySnapshot>? _incomingCallSub;

  @override
  void initState() {
    super.initState();
    _pasangListenerPanggilanMasuk();
  }

  void _pasangListenerPanggilanMasuk() {
    _incomingCallSub = _callService.streamPanggilanMenunggu().listen((snap) {
      if (!mounted || !_isOnlineSaatIni) return;
      if (snap.docs.isEmpty) return;

      for (final doc in snap.docs) {
        if (_callIdSudahDitampilkan.contains(doc.id)) continue;

        final data = doc.data() as Map<String, dynamic>? ?? {};
        final tunanetraUid = data['tunanetraUid'] as String? ?? '';
        final myUid = _authService.currentUser?.uid ?? '';

        // Abaikan jika UID sama (mencegah akun memanggil dirinya sendiri)
        if (tunanetraUid.isNotEmpty && tunanetraUid == myUid) continue;

        _callIdSudahDitampilkan.add(doc.id);
        final namaPemanggil =
            data['tunanetraNama'] as String? ?? 'Pengguna Tunanetra';

        // 1. Tampilkan notifikasi banner di bagian atas layar
        NotifikasiAtas.tampilkan(
          context,
          judul: BahasaApp.teks(
            'Panggilan Bantuan Masuk',
            'Incoming Assistance Call',
          ),
          pesan: BahasaApp.teks(
            'Tunanetra membutuhkan bantuan sekarang.',
            'A blind user needs assistance right now.',
          ),
          tipe: TipeNotifikasi.info,
        );

        // 2. Arahkan otomatis ke layar Panggilan Masuk (Angkat / Tolak)
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PanggilanMasukPage(
              callId: doc.id,
              tunanetraNama: namaPemanggil,
              relawanNama: _namaRelawanSaatIni,
            ),
          ),
        );
        break;
      }
    });
  }

  @override
  void dispose() {
    _incomingCallSub?.cancel();
    super.dispose();
  }

  Future<void> _ubahStatusOnline(bool nilaiBaru) async {
    setState(() => _isOnlineSaatIni = nilaiBaru);
    await _authService.updateStatusRelawan(nilaiBaru);
  }

  Future<void> _terimaPanggilanMasuk({
    required String callId,
    required String tunanetraNama,
    required String relawanNama,
  }) async {
    if (_sedangMenerima) return;
    setState(() => _sedangMenerima = true);

    try {
      await _callService.terimaPanggilan(
        callId: callId,
        relawanNama: relawanNama,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoCallPage(
            isRelawan: true,
            callId: callId,
            namaLawankomunikasi: tunanetraNama,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Panggilan Tidak Tersedia', 'Call Unavailable'),
        pesan: e.toString().replaceFirst('Exception: ', ''),
        tipe: TipeNotifikasi.info,
      );
    } finally {
      if (mounted) setState(() => _sedangMenerima = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BahasaApp.kodeBahasa,
      builder: (context, _, __) {
        return StreamBuilder<DocumentSnapshot>(
          stream: _authService.streamProfilUser(),
          builder: (context, snapshot) {
            String namaRelawan = BahasaApp.teks('Relawan', 'Volunteer');
            bool isOnline = true;

            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>?;
              final namaDb = (data?['nama'] as String? ?? '').trim();
              if (namaDb.isNotEmpty) namaRelawan = namaDb;
              isOnline = data?['isOnline'] as bool? ?? true;
            }

            _namaRelawanSaatIni = namaRelawan;
            _isOnlineSaatIni = isOnline;

            return Scaffold(
              backgroundColor: const Color(0xFF0C1015),
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  _buildBerandaTab(namaRelawan, isOnline),
                  const SettingRelawanPage(isEmbedded: true),
                ],
              ),
              bottomNavigationBar: _buildBottomNav(),
            );
          },
        );
      },
    );
  }

  Widget _buildBerandaTab(String namaRelawan, bool isOnline) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(namaRelawan),
            const SizedBox(height: 24),
            if (isOnline) ...[
              _buildOnlineContent(namaRelawan),
            ] else ...[
              _buildOfflineContent(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String namaRelawan) {
    final namaDepan = namaRelawan
        .trim()
        .split(RegExp(r'\s+'))
        .firstWhere(
          (kata) => RegExp(r'[a-zA-Z0-9]').hasMatch(kata),
          orElse: () => namaRelawan,
        );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                BahasaApp.teks('Beranda relawan', 'Volunteer home'),
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                '${BahasaApp.teks('Halo', 'Hello')}, $namaDepan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfilRelawanPage(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFF1E293B),
            child: Icon(Icons.person, color: Colors.blueAccent),
          ),
        ),
      ],
    );
  }

  Widget _buildOnlineContent(String namaRelawan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          BahasaApp.teks('Siap membantu?', 'Ready to help?'),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF131A26),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.green.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      BahasaApp.teks(
                        'Tersedia untuk Membantu',
                        'Available to Help',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          BahasaApp.teks(
                            'Anda sedang tersedia.',
                            'You are currently online.',
                          ),
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            BahasaApp.teks('AKTIF', 'ACTIVE'),
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: true,
                onChanged: (val) => _ubahStatusOnline(val),
                activeColor: Colors.white,
                activeTrackColor: Colors.green,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          BahasaApp.teks(
            'PERMINTAAN BANTUAN MASUK (REAL-TIME)',
            'INCOMING ASSISTANCE REQUESTS (REAL-TIME)',
          ),
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: _callService.streamPanggilanMenunggu(),
          builder: (context, callSnap) {
            final docs = callSnap.data?.docs ?? [];

            if (docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2638),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Color(0xFF0F1115),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            BahasaApp.teks(
                              'Belum ada panggilan masuk',
                              'No incoming calls yet',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            BahasaApp.teks(
                              'Layar panggilan masuk akan otomatis muncul saat pengguna tunanetra membutuhkan bantuan.',
                              'An incoming call screen will automatically appear when a blind user requests assistance.',
                            ),
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>? ?? {};
                final namaPemanggil =
                    data['tunanetraNama'] as String? ?? 'Pengguna Tunanetra';

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF19284C), Color(0xFF131B2A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF3B62F6),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B62F6).withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.ring_volume_rounded,
                              color: Color(0xFF60A5FA),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  BahasaApp.teks(
                                    'PANGGILAN BANTUAN MASUK',
                                    'INCOMING ASSISTANCE CALL',
                                  ),
                                  style: const TextStyle(
                                    color: Color(0xFF60A5FA),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  BahasaApp.teks(
                                    'Tunanetra membutuhkan bantuan',
                                    'A blind user needs assistance',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: _sedangMenerima
                                    ? null
                                    : () => _callService
                                        .batalkanPermintaan(doc.id),
                                icon: const Icon(
                                  Icons.call_end_rounded,
                                  color: Color(0xFFF87171),
                                  size: 20,
                                ),
                                label: Text(
                                  BahasaApp.teks('TOLAK', 'DECLINE'),
                                  style: const TextStyle(
                                    color: Color(0xFFF87171),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFFEF4444),
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: _sedangMenerima
                                    ? null
                                    : () => _terimaPanggilanMasuk(
                                          callId: doc.id,
                                          tunanetraNama: namaPemanggil,
                                          relawanNama: namaRelawan,
                                        ),
                                icon: const Icon(
                                  Icons.videocam_rounded,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  BahasaApp.teks(
                                    'TERIMA PANGGILAN',
                                    'ACCEPT CALL',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF22C55E),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildOfflineContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          BahasaApp.teks('Anda Sedang Offline', 'You Are Offline'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2638),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.do_not_disturb_on_outlined,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          BahasaApp.teks('Tidak Tersedia', 'Unavailable'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          BahasaApp.teks(
                            'Ketersediaan dinonaktifkan.',
                            'Availability is turned off.',
                          ),
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[700],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      BahasaApp.teks('NONAKTIF', 'INACTIVE'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                BahasaApp.teks(
                  'Aktifkan ketersediaan saat Anda siap membantu.',
                  'Enable availability when you are ready to help.',
                ),
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () => _ubahStatusOnline(true),
            icon: const Icon(Icons.power_settings_new, color: Colors.white),
            label: Text(
              BahasaApp.teks('JADIKAN AKTIF', 'GO ONLINE'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B62F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF0C1015),
        border: Border(top: BorderSide(color: Color(0xFF1E2638), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            Icons.home_filled,
            BahasaApp.teks('Beranda', 'Home'),
            _selectedIndex == 0,
            () => setState(() => _selectedIndex = 0),
          ),
          _buildNavItem(
            Icons.settings_outlined,
            BahasaApp.teks('Pengaturan', 'Settings'),
            _selectedIndex == 1,
            () => setState(() => _selectedIndex = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFF3B62F6) : Colors.grey[600],
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF3B62F6) : Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}