import 'package:flutter/material.dart';
import '../../../shared/services/bahasa_app.dart';
import '../../../shared/services/call_service.dart';
import '../../../shared/widgets/notifikasi_atas.dart';
import 'minta_bantuan_page.dart';

class PanggilanBerakhirPage extends StatefulWidget {
  const PanggilanBerakhirPage({
    super.key,
    this.callId,
    this.namaRelawan = 'Relawan',
    this.durasi = '00:00',
  });

  final String? callId;
  final String namaRelawan;
  final String durasi;

  @override
  State<PanggilanBerakhirPage> createState() => _PanggilanBerakhirPageState();
}

class _PanggilanBerakhirPageState extends State<PanggilanBerakhirPage> {
  final CallService _callService = CallService();
  int _rating = 0;
  bool _ratingSubmitted = false;
  bool _sedangMengirim = false;

  String get _inisialRelawan {
    final bersih = widget.namaRelawan.trim();
    if (bersih.isEmpty) return 'R';
    final hurufPertama = bersih
        .split('')
        .firstWhere(
          (c) => RegExp(r'[a-zA-Z0-9]').hasMatch(c),
          orElse: () => bersih[0],
        );
    return hurufPertama.toUpperCase();
  }

  Future<void> _kirimPenilaian() async {
    if (_rating <= 0 || _ratingSubmitted || _sedangMengirim) return;
    setState(() => _sedangMengirim = true);

    try {
      if (widget.callId != null) {
        await _callService.kirimRatingRelawan(
          callId: widget.callId!,
          rating: _rating,
        );
      }
      if (!mounted) return;
      setState(() {
        _ratingSubmitted = true;
        _sedangMengirim = false;
      });
      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Terima Kasih', 'Thank You'),
        pesan: BahasaApp.teks(
          'Penilaian $_rating bintang untuk ${widget.namaRelawan} telah tersimpan.',
          'Your $_rating-star rating for ${widget.namaRelawan} has been saved.',
        ),
        tipe: TipeNotifikasi.sukses,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMengirim = false);
      NotifikasiAtas.tampilkan(
        context,
        judul: BahasaApp.teks('Gagal Menyimpan', 'Failed to Save'),
        pesan: e.toString().replaceFirst('Exception: ', ''),
        tipe: TipeNotifikasi.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A2E22),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: Color(0xFF4ADE80),
                      size: 44,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                BahasaApp.teks('Panggilan Berakhir', 'Call Ended'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B2330),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF3B62F6),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _inisialRelawan,
                      style: const TextStyle(
                        color: Color(0xFF60A5FA),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.namaRelawan,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.durasi,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF9AA4B2),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                BahasaApp.teks(
                  'Bagaimana pengalaman Anda?',
                  'How was your experience?',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: _ratingSubmitted
                        ? null
                        : () {
                            setState(() {
                              _rating = index + 1;
                            });
                          },
                    icon: Icon(
                      index < _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: const Color(0xFFFBBF24),
                      size: 36,
                    ),
                  );
                }),
              ),
              const Spacer(),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _rating > 0 && !_ratingSubmitted
                      ? _kirimPenilaian
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B62F6),
                    disabledBackgroundColor: const Color(0xFF273140),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white70,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _sedangMengirim
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _ratingSubmitted
                              ? BahasaApp.teks(
                                  'Penilaian Terkirim',
                                  'Rating Submitted',
                                )
                              : BahasaApp.teks('Selesai', 'Submit Rating'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const MyHomePage(),
                    ),
                    (route) => false,
                  ),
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
                    BahasaApp.teks('Kembali ke Beranda', 'Back to Home'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}