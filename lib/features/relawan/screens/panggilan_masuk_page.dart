import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/screens/tampilan_call_page.dart';
import '../../../shared/services/bahasa_app.dart';
import '../../../shared/services/call_service.dart';
import '../../../shared/widgets/notifikasi_atas.dart';

class PanggilanMasukPage extends StatefulWidget {
  const PanggilanMasukPage({
    super.key,
    required this.callId,
    required this.tunanetraNama,
    required this.relawanNama,
  });

  final String callId;
  final String tunanetraNama;
  final String relawanNama;

  @override
  State<PanggilanMasukPage> createState() => _PanggilanMasukPageState();
}

class _PanggilanMasukPageState extends State<PanggilanMasukPage>
    with SingleTickerProviderStateMixin {
  final CallService _callService = CallService();
  late final AnimationController _pulseController;
  StreamSubscription<DocumentSnapshot>? _callSub;
  Timer? _ringTimer;
  bool _sedangMemproses = false;
  bool _sudahDitutup = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    // Getar / bunyi sistem berkala sebagai tanda panggilan masuk
    HapticFeedback.heavyImpact();
    _ringTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && !_sudahDitutup) {
        HapticFeedback.heavyImpact();
      }
    });

    // Jika Tunanetra membatalkan atau relawan lain sudah mengangkat, tutup layar otomatis
    _callSub =
        _callService.streamPanggilan(widget.callId).listen((snapshot) {
      if (!mounted || _sudahDitutup) return;
      if (!snapshot.exists) {
        _tutupLayar();
        return;
      }
      final status = snapshot.data()?['status'] as String?;
      if (status != 'menunggu' && !_sedangMemproses) {
        _tutupLayar();
      }
    });
  }

  void _tutupLayar() {
    if (_sudahDitutup || !mounted) return;
    _sudahDitutup = true;
    _ringTimer?.cancel();
    _callSub?.cancel();
    Navigator.of(context).pop();
  }

  Future<void> _tolakPanggilan() async {
    if (_sedangMemproses) return;
    setState(() => _sedangMemproses = true);
    try {
      await _callService.batalkanPermintaan(widget.callId);
    } finally {
      _tutupLayar();
    }
  }

  Future<void> _angkatPanggilan() async {
    if (_sedangMemproses) return;
    setState(() => _sedangMemproses = true);

    try {
      await _callService.terimaPanggilan(
        callId: widget.callId,
        relawanNama: widget.relawanNama,
      );

      if (!mounted) return;
      _sudahDitutup = true;
      _ringTimer?.cancel();
      _callSub?.cancel();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => VideoCallPage(
            isRelawan: true,
            callId: widget.callId,
            namaLawankomunikasi: widget.tunanetraNama,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemproses = false);
      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Panggilan Tidak Tersedia', 'Call Unavailable'),
        pesan: e.toString().replaceFirst('Exception: ', ''),
        tipe: TipeNotifikasi.info,
      );
      _tutupLayar();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ringTimer?.cancel();
    _callSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF090E17),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 32.0),
            child: Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF172554),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF3B82F6).withOpacity(0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: Color(0xFF60A5FA),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        BahasaApp.teks(
                          'PANGGILAN BANTUAN MASUK',
                          'INCOMING ASSISTANCE CALL',
                        ),
                        style: const TextStyle(
                          color: Color(0xFF93C5FD),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseController.value * 0.12);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 126,
                        height: 126,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF172554).withOpacity(0.6),
                          border: Border.all(
                            color: const Color(0xFF3B82F6),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF3B82F6).withOpacity(0.35),
                              blurRadius: 28,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.ring_volume_rounded,
                          color: Color(0xFF60A5FA),
                          size: 56,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
                Text(
                  BahasaApp.teks(
                    'Tunanetra Membutuhkan Bantuan',
                    'A Blind User Needs Assistance',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  BahasaApp.teks(
                    'Angkat panggilan untuk mulai membantu melalui kamera langsung.',
                    'Answer the call to start assisting via live camera.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 14.5,
                    height: 1.45,
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Tombol Tolak
                    Column(
                      children: [
                        InkWell(
                          onTap: _sedangMemproses ? null : _tolakPanggilan,
                          borderRadius: BorderRadius.circular(40),
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.call_end_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          BahasaApp.teks('Tolak', 'Decline'),
                          style: const TextStyle(
                            color: Color(0xFFF87171),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    // Tombol Angkat
                    Column(
                      children: [
                        InkWell(
                          onTap: _sedangMemproses ? null : _angkatPanggilan,
                          borderRadius: BorderRadius.circular(40),
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: Color(0xFF22C55E),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x6622C55E),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: _sedangMemproses
                                ? const Center(
                                    child: SizedBox(
                                      width: 26,
                                      height: 26,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.videocam_rounded,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          BahasaApp.teks('Angkat', 'Answer'),
                          style: const TextStyle(
                            color: Color(0xFF4ADE80),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}