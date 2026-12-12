class PesanRelawan {
  const PesanRelawan({
    required this.namaRelawan,
    required this.isiPesan,
    required this.tanggal,
    required this.jam,
  });

  final String namaRelawan;
  final String isiPesan;
  final String tanggal;
  final String jam;
}

class PenyimpananPesan {
  PenyimpananPesan._();

  static final List<PesanRelawan> daftarPesan = [
    const PesanRelawan(
      namaRelawan: 'Jordan Lee',
      isiPesan:
          'Rak untuk teh ada di sebelah kanan wastafel. Saya juga melihat satu kotak teh cadangan di rak tengah.',
      tanggal: '24 November 2026',
      jam: '14.32',
    ),
    const PesanRelawan(
      namaRelawan: 'Maya Putri',
      isiPesan:
          'Buku catatan yang Anda cari ada di meja dekat jendela, di samping kotak pensil.',
      tanggal: '24 November 2026',
      jam: '09.18',
    ),
    const PesanRelawan(
      namaRelawan: 'Rafi Pratama',
      isiPesan:
          'Paketnya sudah saya bantu identifikasi. Nama penerima pada label tertulis Alex Morgan.',
      tanggal: '22 November 2026',
      jam: '16.45',
    ),
  ];

  static void tambahPesan({
    required String namaRelawan,
    required String isiPesan,
  }) {
    final now = DateTime.now();
    const namaBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final tanggalFormatted =
        '${now.day} ${namaBulan[now.month - 1]} ${now.year}';
    final jamFormatted =
        '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}';

    daftarPesan.insert(
      0,
      PesanRelawan(
        namaRelawan: namaRelawan,
        isiPesan: isiPesan.trim(),
        tanggal: tanggalFormatted,
        jam: jamFormatted,
      ),
    );
  }
}