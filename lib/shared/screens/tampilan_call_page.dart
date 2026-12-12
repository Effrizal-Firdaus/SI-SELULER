import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../features/tunanetra/screens/panggilan_berakhir_page.dart';
import '../../features/relawan/screens/bantuan_selesai_page.dart';
import '../services/bahasa_app.dart';
import '../services/call_service.dart';

class VideoCallPage extends StatefulWidget {
  const VideoCallPage({
    super.key,
    this.isRelawan = false,
    this.callId,
    this.namaLawankomunikasi,
  });

  final bool isRelawan;
  final String? callId;
  final String? namaLawankomunikasi;

  @override
  State<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage> {
  final CallService _callService = CallService();

  bool _micAktif = true;
  bool _kameraAktif = true;
  bool _speakerAktif = true;
  bool _kameraDepan = false;
  bool _sudahSelesai = false;

  String? _namaLawanRealtime;
  int _detikBerjalan = 0;
  Timer? _timerDurasi;
  StreamSubscription<DocumentSnapshot>? _callSub;

  @override
  void initState() {
    super.initState();
    _timerDurasi = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _detikBerjalan++);
      }
    });

    if (widget.callId != null) {
      _callSub =
          _callService.streamPanggilan(widget.callId!).listen((snapshot) {
        if (!mounted || _sudahSelesai || !snapshot.exists) return;
        final data = snapshot.data()!;
        final status = data['status'] as String?;
        final kameraDepanDb = data['kameraDepan'] as bool? ?? false;

        // Relawan melihat nama Tunanetra; Tunanetra melihat nama Relawan
        final namaDariDb = widget.isRelawan
            ? (data['tunanetraNama'] as String?)
            : (data['relawanNama'] as String?);

        setState(() {
          _kameraDepan = kameraDepanDb;
          if (namaDariDb != null && namaDariDb.trim().isNotEmpty) {
            _namaLawanRealtime = namaDariDb.trim();
          }
        });

        if (status == 'selesai') {
          _pindahKeHalamanSelesai();
        }
      });
    }
  }

  String get _namaTampil {
    if (_namaLawanRealtime != null && _namaLawanRealtime!.isNotEmpty) {
      return _namaLawanRealtime!;
    }
    if (widget.namaLawankomunikasi != null &&
        widget.namaLawankomunikasi!.trim().isNotEmpty) {
      return widget.namaLawankomunikasi!.trim();
    }
    return widget.isRelawan ? 'Pengguna Tunanetra' : 'Relawan';
  }

  String get _formatDurasi {
    final menit = (_detikBerjalan ~/ 60).toString().padLeft(2, '0');
    final detik = (_detikBerjalan % 60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  Future<void> _gantiKameraTunanetra() async {
    if (widget.isRelawan) return;
    final arahBaru = !_kameraDepan;
    setState(() => _kameraDepan = arahBaru);
    if (widget.callId != null) {
      await _callService.ubahArahKamera(
        callId: widget.callId!,
        kameraDepan: arahBaru,
      );
    }
  }

  Future<void> _akhiriPanggilan() async {
    if (_sudahSelesai) return;
    if (widget.callId != null) {
      await _callService.akhiriPanggilan(
        callId: widget.callId!,
        durasiDetik: _detikBerjalan,
      );
    }
    _pindahKeHalamanSelesai();
  }

  void _pindahKeHalamanSelesai() {
    if (_sudahSelesai || !mounted) return;
    _sudahSelesai = true;
    _timerDurasi?.cancel();
    _callSub?.cancel();

    final lawan = _namaTampil;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => widget.isRelawan
            ? BantuanSelesaiPage(
                callId: widget.callId,
                durasi: _formatDurasi,
                namaPengguna: lawan,
              )
            : PanggilanBerakhirPage(
                callId: widget.callId,
                durasi: _formatDurasi,
                namaRelawan: lawan,
              ),
      ),
    );
  }

  @override
  void dispose() {
    _timerDurasi?.cancel();
    _callSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final namaLawan = _namaTampil;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      body: Stack(
        children: [
          Positioned.fill(
            child: _kameraAktif
                ? Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _kameraDepan
                            ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                            : const [Color(0xFF162032), Color(0xFF0B1017)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF1E293B),
                                border: Border.all(
                                  color: const Color(0xFF3B62F6),
                                  width: 2.5,
                                ),
                              ),
                              child: Icon(
                                _kameraDepan
                                    ? Icons.face_retouching_natural_rounded
                                    : Icons.videocam_rounded,
                                size: 52,
                                color: const Color(0xFF60A5FA),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.45),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.isRelawan
                                    ? (_kameraDepan
                                        ? BahasaApp.teks(
                                            'Melihat Kamera Depan $namaLawan',
                                            'Viewing $namaLawan\'s Front Camera',
                                          )
                                        : BahasaApp.teks(
                                            'Melihat Kamera Belakang $namaLawan',
                                            'Viewing $namaLawan\'s Rear Camera',
                                          ))
                                    : (_kameraDepan
                                        ? BahasaApp.teks(
                                            'Kamera Depan Anda Aktif',
                                            'Your Front Camera is Active',
                                          )
                                        : BahasaApp.teks(
                                            'Kamera Belakang Anda Aktif',
                                            'Your Rear Camera is Active',
                                          )),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF93C5FD),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.isRelawan
                                  ? BahasaApp.teks(
                                      'Membantu Tunanetra $namaLawan',
                                      'Assisting Blind User $namaLawan',
                                    )
                                  : BahasaApp.teks(
                                      'Dibantu oleh Relawan $namaLawan',
                                      'Assisted by Volunteer $namaLawan',
                                    ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Container(
                    color: const Color(0xFF0F131A),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_off_outlined,
                            size: 64,
                            color: Colors.white38,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.isRelawan
                                ? BahasaApp.teks(
                                    'Tampilan Video Dijeda',
                                    'Video Feed Paused',
                                  )
                                : BahasaApp.teks(
                                    'Kamera Anda Dimatikan',
                                    'Your Camera is Off',
                                  ),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          color: Color(0xFF60A5FA),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDurasi,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4ADE80),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '$namaLawan — ${BahasaApp.teks('Terhubung', 'Connected')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 20.0,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131722),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildControlItem(
                            icon: _micAktif
                                ? Icons.mic_none_rounded
                                : Icons.mic_off_outlined,
                            label: BahasaApp.teks('Mikrofon', 'Mic'),
                            aktif: _micAktif,
                            onTap: () =>
                                setState(() => _micAktif = !_micAktif),
                          ),
                          _buildControlItem(
                            icon: _kameraAktif
                                ? Icons.videocam_outlined
                                : Icons.videocam_off_outlined,
                            label: BahasaApp.teks('Kamera', 'Camera'),
                            aktif: _kameraAktif,
                            onTap: () =>
                                setState(() => _kameraAktif = !_kameraAktif),
                          ),
                          _buildControlItem(
                            icon: _speakerAktif
                                ? Icons.volume_up_outlined
                                : Icons.volume_off_outlined,
                            label: 'Speaker',
                            aktif: _speakerAktif,
                            onTap: () =>
                                setState(() => _speakerAktif = !_speakerAktif),
                          ),
                          if (!widget.isRelawan)
                            _buildControlItem(
                              icon: Icons.cameraswitch_outlined,
                              label: BahasaApp.teks(
                                _kameraDepan ? 'Kamera Depan' : 'Kamera Blkng',
                                _kameraDepan ? 'Front Cam' : 'Rear Cam',
                              ),
                              aktif: _kameraDepan,
                              onTap: _gantiKameraTunanetra,
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _akhiriPanggilan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE54D4D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.phone_disabled_outlined,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                BahasaApp.teks(
                                  'AKHIRI PANGGILAN',
                                  'END CALL',
                                ),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlItem({
    required IconData icon,
    required String label,
    required bool aktif,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: aktif ? const Color(0xFF232936) : const Color(0xFF3B1D26),
              shape: BoxShape.circle,
              border: Border.all(
                color: aktif ? Colors.transparent : const Color(0xFFEF4444),
              ),
            ),
            child: Icon(
              icon,
              color: aktif ? Colors.white : const Color(0xFFF87171),
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}