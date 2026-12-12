import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../auth/services/auth_service.dart';
import '../../../shared/screens/tampilan_call_page.dart' show VideoCallPage;
import '../../../shared/services/bahasa_app.dart';
import '../../../shared/services/call_service.dart';
import '../../../shared/widgets/notifikasi_atas.dart';

class FindingVolunteerPage extends StatefulWidget {
  const FindingVolunteerPage({super.key});

  @override
  State<FindingVolunteerPage> createState() => _FindingVolunteerPageState();
}

class _FindingVolunteerPageState extends State<FindingVolunteerPage> {
  final AuthService _authService = AuthService();
  final CallService _callService = CallService();

  String? _callId;
  StreamSubscription<DocumentSnapshot>? _callSub;
  bool _sudahPindahLayar = false;

  @override
  void initState() {
    super.initState();
    _mulaiPencarianRelawan();
  }

  Future<void> _mulaiPencarianRelawan() async {
    try {
      final profil = await _authService.streamProfilUser().first;
      final data = profil.data() as Map<String, dynamic>?;
      final namaTunanetra = (data?['nama'] as String? ?? 'Pengguna').trim();

      final idBaru = await _callService.buatPermintaanPanggilan(
        tunanetraNama: namaTunanetra.isEmpty ? 'Pengguna' : namaTunanetra,
      );

      if (!mounted) return;
      setState(() => _callId = idBaru);

      _callSub = _callService.streamPanggilan(idBaru).listen((snapshot) {
        if (!mounted || _sudahPindahLayar || !snapshot.exists) return;
        final callData = snapshot.data()!;
        final status = callData['status'] as String?;

        if (status == 'terhubung') {
          _sudahPindahLayar = true;
          final namaRelawan =
              callData['relawanNama'] as String? ?? 'Relawan';
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => VideoCallPage(
                isRelawan: false,
                callId: idBaru,
                namaLawankomunikasi: namaRelawan,
              ),
            ),
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Gagal Menghubungi', 'Connection Failed'),
        pesan: e.toString().replaceFirst('Exception: ', ''),
        tipe: TipeNotifikasi.error,
      );
      Navigator.maybePop(context);
    }
  }

  Future<void> _batalkanPanggilan() async {
    _sudahPindahLayar = true;
    await _callSub?.cancel();
    if (_callId != null) {
      await _callService.batalkanPermintaan(_callId!);
    }
    if (!mounted) return;
    Navigator.maybePop(context);
  }

  @override
  void dispose() {
    _callSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF131B2A),
                  border: Border.all(
                    color: const Color(0xFF3B62F6),
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.people_outline_rounded,
                  color: Color(0xFF60A5FA),
                  size: 48,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                BahasaApp.teks('Mencari relawan...', 'Finding a volunteer...'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  BahasaApp.teks(
                    'Permintaan bantuan Anda sudah dikirim. Menunggu relawan yang aktif menerima panggilan...',
                    'Your assistance request has been sent. Waiting for an active volunteer to accept...',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 15,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF192338),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF3B62F6),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      BahasaApp.teks(
                        'Menunggu respon relawan...',
                        'Waiting for volunteer response...',
                      ),
                      style: const TextStyle(
                        color: Color(0xFF818CF8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _batalkanPanggilan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF171F2C),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(
                        color: Color(0xFF222D3D),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Text(
                    BahasaApp.teks(
                      'Batalkan Permintaan',
                      'Cancel Request',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}