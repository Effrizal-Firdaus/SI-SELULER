import 'package:flutter/material.dart';
import '../../../shared/services/bahasa_app.dart';
import '../../../shared/services/call_service.dart';
import '../../../shared/widgets/notifikasi_atas.dart';
import 'menu_relawan_page.dart';

class BantuanSelesaiPage extends StatefulWidget {
  const BantuanSelesaiPage({
    super.key,
    this.callId,
    this.durasi = '00:00',
    this.namaPengguna = 'Pengguna Tunanetra',
  });

  final String? callId;
  final String durasi;
  final String namaPengguna;

  @override
  State<BantuanSelesaiPage> createState() => _BantuanSelesaiPageState();
}

class _BantuanSelesaiPageState extends State<BantuanSelesaiPage> {
  final CallService _callService = CallService();
  final TextEditingController _pesanController = TextEditingController();

  bool _isPesanTerisi = false;
  bool _sedangMengirim = false;
  bool _pesanTerkirim = false;

  @override
  void initState() {
    super.initState();
    _pesanController.addListener(() {
      final terisi = _pesanController.text.trim().isNotEmpty;
      if (terisi != _isPesanTerisi) {
        setState(() {
          _isPesanTerisi = terisi;
        });
      }
    });
  }

  @override
  void dispose() {
    _pesanController.dispose();
    super.dispose();
  }

  Future<void> _kirimPesanKeTunanetra() async {
    if (!_isPesanTerisi || _sedangMengirim || _pesanTerkirim) return;

    setState(() => _sedangMengirim = true);
    try {
      if (widget.callId != null) {
        await _callService.kirimPesanSetelahPanggilan(
          callId: widget.callId!,
          isiPesan: _pesanController.text,
        );
      }

      if (!mounted) return;
      setState(() {
        _sedangMengirim = false;
        _pesanTerkirim = true;
      });

      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Pesan Terkirim', 'Message Sent'),
        pesan: BahasaApp.teks(
          'Pesan berhasil dikirim ke kotak masuk ${widget.namaPengguna}.',
          'Message successfully sent to ${widget.namaPengguna}\'s inbox.',
        ),
        tipe: TipeNotifikasi.sukses,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMengirim = false);
      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Gagal Mengirim', 'Failed to Send'),
        pesan: e.toString().replaceFirst('Exception: ', ''),
        tipe: TipeNotifikasi.error,
      );
    }
  }

  void _kembaliKeBeranda() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const MenuRelawanPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 24.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Color(0xFF142A22),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.volunteer_activism_outlined,
                              color: Color(0xFF22C55E),
                              size: 38,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        BahasaApp.teks('Bantuan Selesai', 'Assistance Completed'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.durasi,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF171F2C),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          BahasaApp.teks(
                            'Anda telah membantu ${widget.namaPengguna}\nhari ini.',
                            'You have assisted ${widget.namaPengguna}\ntoday.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        BahasaApp.teks(
                          'Pesan untuk ${widget.namaPengguna}',
                          'Message for ${widget.namaPengguna}',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _pesanController,
                        enabled: !_pesanTerkirim,
                        maxLines: 4,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: BahasaApp.teks(
                            'Tulis catatan atau pesan lanjutan di sini...',
                            'Write a note or follow-up message here...',
                          ),
                          hintStyle: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF131A26),
                          contentPadding: const EdgeInsets.all(16),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF273140),
                              width: 1.2,
                            ),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF22C55E),
                              width: 1.2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF3B62F6),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: (_isPesanTerisi && !_pesanTerkirim)
                              ? _kirimPesanKeTunanetra
                              : null,
                          icon: _sedangMengirim
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _pesanTerkirim
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.send_rounded,
                                  size: 19,
                                ),
                          label: Text(
                            _pesanTerkirim
                                ? BahasaApp.teks(
                                    'Pesan Terkirim ke Pengguna',
                                    'Message Sent to User',
                                  )
                                : BahasaApp.teks(
                                    'Kirim Pesan',
                                    'Send Message',
                                  ),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _pesanTerkirim
                                ? const Color(0xFF16A34A)
                                : const Color(0xFF3B62F6),
                            disabledBackgroundColor: _pesanTerkirim
                                ? const Color(0xFF16A34A)
                                : const Color(0xFF273140),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: _pesanTerkirim
                                ? Colors.white
                                : const Color(0xFF64748B),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _kembaliKeBeranda,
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
                              'Kembali ke Beranda',
                              'Back to Home',
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}