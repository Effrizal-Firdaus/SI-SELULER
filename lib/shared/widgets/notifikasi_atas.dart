import 'dart:async';
import 'package:flutter/material.dart';

enum TipeNotifikasi { sukses, error, info }

class NotifikasiAtas {
  NotifikasiAtas._();

  static OverlayEntry? _overlayAktif;
  static Timer? _timerAktif;

  static void tampilkan(
    BuildContext context, {
    required String pesan,
    String? judul,
    TipeNotifikasi tipe = TipeNotifikasi.info,
    Duration durasi = const Duration(seconds: 3),
  }) {
    _timerAktif?.cancel();
    _overlayAktif?.remove();
    _overlayAktif = null;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _BannerNotifikasiAtas(
        judul: judul,
        pesan: pesan,
        tipe: tipe,
        durasi: durasi,
        onDismiss: () {
          _timerAktif?.cancel();
          if (_overlayAktif == entry) {
            entry.remove();
            _overlayAktif = null;
          }
        },
      ),
    );

    _overlayAktif = entry;
    overlay.insert(entry);
  }
}

class _BannerNotifikasiAtas extends StatefulWidget {
  const _BannerNotifikasiAtas({
    this.judul,
    required this.pesan,
    required this.tipe,
    required this.durasi,
    required this.onDismiss,
  });

  final String? judul;
  final String pesan;
  final TipeNotifikasi tipe;
  final Duration durasi;
  final VoidCallback onDismiss;

  @override
  State<_BannerNotifikasiAtas> createState() => _BannerNotifikasiAtasState();
}

class _BannerNotifikasiAtasState extends State<_BannerNotifikasiAtas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();

    Future.delayed(widget.durasi, () async {
      if (!mounted) return;
      await _controller.reverse();
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color aksenWarna;
    final Color latarIkon;
    final IconData ikon;
    final String judulDefault;

    switch (widget.tipe) {
      case TipeNotifikasi.sukses:
        aksenWarna = const Color(0xFF22C55E);
        latarIkon = const Color(0xFF142E22);
        ikon = Icons.check_circle_rounded;
        judulDefault = 'Berhasil';
        break;
      case TipeNotifikasi.error:
        aksenWarna = const Color(0xFFEF4444);
        latarIkon = const Color(0xFF2D161C);
        ikon = Icons.error_outline_rounded;
        judulDefault = 'Perhatian';
        break;
      case TipeNotifikasi.info:
        aksenWarna = const Color(0xFF3B62F6);
        latarIkon = const Color(0xFF182644);
        ikon = Icons.notifications_active_outlined;
        judulDefault = 'Info Teman Netra';
        break;
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onVerticalDragEnd: (details) {
                    if (details.primaryVelocity != null &&
                        details.primaryVelocity! < 0) {
                      widget.onDismiss();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161F2E),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: aksenWarna.withOpacity(0.55),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.45),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: latarIkon,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(ikon, color: aksenWarna, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.judul ?? judulDefault,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.pesan,
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: widget.onDismiss,
                          borderRadius: BorderRadius.circular(20),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.close_rounded,
                              color: Color(0xFF94A3B8),
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}