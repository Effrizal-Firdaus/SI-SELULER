import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../features/auth/services/auth_service.dart';
import '../services/bahasa_app.dart';
import '../widgets/notifikasi_atas.dart';

class NotifikasiSettingPage extends StatefulWidget {
  const NotifikasiSettingPage({super.key});

  @override
  State<NotifikasiSettingPage> createState() => _NotifikasiSettingPageState();
}

class _NotifikasiSettingPageState extends State<NotifikasiSettingPage> {
  final AuthService _authService = AuthService();

  Future<void> _simpanPengaturan(String field, bool value) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      field: value,
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BahasaApp.kodeBahasa,
      builder: (context, _, __) {
        return StreamBuilder<DocumentSnapshot>(
          stream: _authService.streamProfilUser(),
          builder: (context, snapshot) {
            bool notifPanggilan = true;
            bool notifSuara = true;
            bool notifGetar = true;
            bool notifSistem = true;

            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>?;
              notifPanggilan = data?['notifPanggilan'] as bool? ?? true;
              notifSuara = data?['notifSuara'] as bool? ?? true;
              notifGetar = data?['notifGetar'] as bool? ?? true;
              notifSistem = data?['notifSistem'] as bool? ?? true;
            }

            return Scaffold(
              backgroundColor: const Color(0xFF0B1017),
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B1017),
                foregroundColor: Colors.white,
                elevation: 0,
                title: Text(
                  BahasaApp.teks('Notifikasi', 'Notifications'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131B2A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF192744),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: Color(0xFF60A5FA),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            BahasaApp.teks(
                              'Setiap perubahan preferensi notifikasi otomatis tersimpan ke akun Anda secara real-time.',
                              'Every notification preference change is automatically saved to your account in real-time.',
                            ),
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    BahasaApp.teks('PANGGILAN & KONEKSI', 'CALLS & CONNECTION'),
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchCard(
                    icon: Icons.video_call_outlined,
                    judul: BahasaApp.teks(
                      'Notifikasi Panggilan Bantuan',
                      'Assistance Call Alerts',
                    ),
                    deskripsi: BahasaApp.teks(
                      'Tampilkan pemberitahuan segera saat ada permintaan bantuan visual masuk atau tersambung.',
                      'Show immediate alerts when an incoming visual assistance request arrives or connects.',
                    ),
                    nilai: notifPanggilan,
                    onChanged: (val) =>
                        _simpanPengaturan('notifPanggilan', val),
                  ),
                  const SizedBox(height: 12),
                  _buildSwitchCard(
                    icon: Icons.volume_up_outlined,
                    judul: BahasaApp.teks(
                      'Nada Dering & Isyarat Suara',
                      'Ringtone & Audio Cues',
                    ),
                    deskripsi: BahasaApp.teks(
                      'Putar efek suara penanda saat panggilan dimulai, terhubung, atau berakhir.',
                      'Play audio cues when a call starts, connects, or ends.',
                    ),
                    nilai: notifSuara,
                    onChanged: (val) => _simpanPengaturan('notifSuara', val),
                  ),
                  const SizedBox(height: 12),
                  _buildSwitchCard(
                    icon: Icons.vibration_rounded,
                    judul: BahasaApp.teks(
                      'Umpan Balik Getar (Haptik)',
                      'Vibration Feedback (Haptics)',
                    ),
                    deskripsi: BahasaApp.teks(
                      'Berikan getaran fisik pada perangkat sebagai penanda aksesibilitas tanpa melihat layar.',
                      'Provide physical device vibration as a non-visual accessibility cue.',
                    ),
                    nilai: notifGetar,
                    onChanged: (val) => _simpanPengaturan('notifGetar', val),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    BahasaApp.teks('INFORMASI & SISTEM', 'INFORMATION & SYSTEM'),
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchCard(
                    icon: Icons.campaign_outlined,
                    judul: BahasaApp.teks(
                      'Pembaruan & Tips Penggunaan',
                      'Updates & Usage Tips',
                    ),
                    deskripsi: BahasaApp.teks(
                      'Terima informasi pembaruan fitur keamanan dan peningkatan layanan Teman Netra.',
                      'Receive updates on security features and Teman Netra service improvements.',
                    ),
                    nilai: notifSistem,
                    onChanged: (val) => _simpanPengaturan('notifSistem', val),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSwitchCard({
    required IconData icon,
    required String judul,
    required String deskripsi,
    required bool nilai,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFF192338),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: const Color(0xFF60A5FA), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  deskripsi,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: nilai,
            activeThumbColor: const Color(0xFF3B62F6),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class BahasaSettingPage extends StatefulWidget {
  const BahasaSettingPage({super.key});

  @override
  State<BahasaSettingPage> createState() => _BahasaSettingPageState();
}

class _BahasaSettingPageState extends State<BahasaSettingPage> {
  final AuthService _authService = AuthService();

  Future<void> _pilihBahasa(String kode) async {
    BahasaApp.aturBahasa(kode);
    await _authService.updatePengaturanUser(bahasa: kode);
    if (!mounted) return;
    NotifikasiAtas.tampilkan(
      context,
      judul: kode == 'en' ? 'Language Updated' : 'Bahasa Diperbarui',
      pesan: kode == 'en'
          ? 'Application display language is now set to English.'
          : 'Bahasa tampilan aplikasi sekarang menggunakan Bahasa Indonesia.',
      tipe: TipeNotifikasi.sukses,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BahasaApp.kodeBahasa,
      builder: (context, kodeAktif, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0B1017),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B1017),
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              BahasaApp.teks('Bahasa', 'Language'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                BahasaApp.teks('BAHASA ANTARMUKA', 'INTERFACE LANGUAGE'),
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              _buildKartuBahasa(
                kode: 'id',
                aktif: kodeAktif == 'id',
                lencana: 'ID',
                judul: 'Bahasa Indonesia',
                subjudul: 'Bahasa utama antarmuka dan menu aplikasi',
              ),
              const SizedBox(height: 12),
              _buildKartuBahasa(
                kode: 'en',
                aktif: kodeAktif == 'en',
                lencana: 'EN',
                judul: 'English',
                subjudul: 'International user interface and navigation labels',
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFF60A5FA),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        BahasaApp.teks(
                          'Pengaturan ini hanya mengubah bahasa teks menu dan tombol di dalam aplikasi. Saat sesi panggilan video berlangsung, Anda tetap bebas berkomunikasi secara lisan dalam bahasa apa pun yang disepakati dengan lawan bicara.',
                          'This setting only changes the text language of menus and buttons within the app. During a live video call, you are free to communicate verbally in any language agreed upon with the other person.',
                        ),
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKartuBahasa({
    required String kode,
    required bool aktif,
    required String lencana,
    required String judul,
    required String subjudul,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _pilihBahasa(kode),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: aktif ? const Color(0xFF192744) : const Color(0xFF131B2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: aktif ? const Color(0xFF3B62F6) : const Color(0xFF1E293B),
            width: 1.6,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF0B1017),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF273140)),
              ),
              child: Text(
                lencana,
                style: const TextStyle(
                  color: Color(0xFF60A5FA),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subjudul,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              aktif
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: aktif ? const Color(0xFF3B62F6) : const Color(0xFF64748B),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class PrivasiKeamananPage extends StatelessWidget {
  const PrivasiKeamananPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pilarKeamanan = [
      (
        Icons.lock_outline_rounded,
        BahasaApp.teks(
          'Enkripsi Kata Sandi & Autentikasi',
          'Password & Authentication Encryption',
        ),
        BahasaApp.teks(
          'Seluruh kredensial login dan kata sandi dikelola serta dienkripsi oleh Firebase Authentication. Kata sandi asli tidak pernah disimpan dalam bentuk teks terbuka di database.',
          'All login credentials and passwords are managed and encrypted by Firebase Authentication. Plain-text passwords are never stored in the database.',
        ),
      ),
      (
        Icons.videocam_outlined,
        BahasaApp.teks(
          'Izin Kamera & Mikrofon Berbasis Sesi',
          'Session-Based Camera & Microphone Access',
        ),
        BahasaApp.teks(
          'Kamera dan mikrofon hanya diaktifkan saat sesi panggilan bantuan berlangsung. Begitu panggilan diakhiri, akses perangkat keras langsung diputus otomatis.',
          'Camera and microphone are only enabled during an active assistance call. As soon as the call ends, hardware access is immediately terminated.',
        ),
      ),
      (
        Icons.visibility_off_outlined,
        BahasaApp.teks(
          'Larangan Perekaman & Penyebaran Data',
          'Prohibition of Recording & Data Sharing',
        ),
        BahasaApp.teks(
          'Relawan maupun pengguna dilarang keras mengambil tangkapan layar, merekam video, atau menyebarluaskan dokumen pribadi (seperti kartu identitas, obat, atau informasi finansial) yang terlihat selama panggilan.',
          'Volunteers and users are strictly prohibited from taking screenshots, recording video, or sharing personal documents (such as ID cards, medications, or financial info) shown during a call.',
        ),
      ),
      (
        Icons.cloud_done_outlined,
        BahasaApp.teks(
          'Penyimpanan Profil Terproteksi',
          'Protected Profile Storage',
        ),
        BahasaApp.teks(
          'Data profil dan preferensi Anda disimpan pada server Cloud Firestore dengan kontrol akses berbasis identitas akun (UID) yang terverifikasi.',
          'Your profile data and preferences are stored on Cloud Firestore servers with verified account identity (UID) access controls.',
        ),
      ),
      (
        Icons.delete_forever_outlined,
        BahasaApp.teks(
          'Hak Penghapusan Data Permanen',
          'Right to Permanent Data Deletion',
        ),
        BahasaApp.teks(
          'Anda memegang kendali penuh atas akun Anda. Melalui fitur Hapus Akun di Pengaturan, seluruh data profil di Firestore dan akun autentikasi dapat dihapus permanen kapan saja.',
          'You have full control over your account. Through the Delete Account feature in Settings, all profile data in Firestore and authentication records can be permanently deleted anytime.',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1017),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          BahasaApp.teks('Privasi & Keamanan', 'Privacy & Security'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF162544), Color(0xFF131B2A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF28427B)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    color: Color(0xFF22C55E),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BahasaApp.teks(
                          'Perlindungan Akun Aktif',
                          'Account Protection Active',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        BahasaApp.teks(
                          'Standar keamanan Teman Netra menjaga kerahasiaan identitas dan sesi bantuan visual Anda.',
                          'Teman Netra security standards protect your identity and visual assistance sessions.',
                        ),
                        style: const TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...pilarKeamanan.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF192338),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.$1,
                        color: const Color(0xFF60A5FA),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.$3,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PanduanRelawanPage extends StatelessWidget {
  const PanduanRelawanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final langkah = [
      (
        '1',
        BahasaApp.teks(
          'Atur Ketersediaan Status Online',
          'Set Your Online Availability Status',
        ),
        BahasaApp.teks(
          'Aktifkan tombol Online di Beranda Relawan hanya ketika Anda berada di tempat tenang dan siap menjawab panggilan. Ubah ke Offline saat sedang sibuk agar panggilan tidak terlewat.',
          'Turn on the Online toggle on Volunteer Home only when you are in a quiet place and ready to answer calls. Switch to Offline when busy so requests are routed to available volunteers.',
        ),
      ),
      (
        '2',
        BahasaApp.teks(
          'Sapa dengan Ramah & Sebutkan Nama',
          'Greet Warmly & Introduce Yourself',
        ),
        BahasaApp.teks(
          'Begitu panggilan terhubung, segera sapa pengguna tunanetra dengan suara jelas dan tanyakan apa yang sedang mereka butuhkan.',
          'Once connected, greet the blind user clearly and ask what visual assistance they need.',
        ),
      ),
      (
        '3',
        BahasaApp.teks(
          'Gunakan Orientasi Arah yang Presisi',
          'Use Precise Directional Guidance',
        ),
        BahasaApp.teks(
          'Hindari kata "di situ" atau "sebelah sana". Gunakan arah jarum jam (misal: "di arah jam 2") atau patokan tubuh pengguna (misal: "15 cm di sebelah kiri tangan kanan Anda").',
          'Avoid vague phrases like "over there". Use clock positions (e.g., "at 2 o\'clock") or body references (e.g., "15 cm to the left of your right hand").',
        ),
      ),
      (
        '4',
        BahasaApp.teks(
          'Bantu Arahkan Sudut Kamera dengan Sabar',
          'Guide Camera Framing Patiently',
        ),
        BahasaApp.teks(
          'Jika objek terpotong atau buram, beri instruksi singkat seperti "geser kamera sedikit ke atas" atau "mundurkan ponsel sekitar satu jengkal".',
          'If an object is cut off or blurry, give concise cues such as "tilt the camera slightly up" or "move the phone back about a handspan".',
        ),
      ),
      (
        '5',
        BahasaApp.teks(
          'Jaga Etika, Empati & Kerahasiaan',
          'Maintain Ethics, Empathy & Confidentiality',
        ),
        BahasaApp.teks(
          'Bacakan informasi sensitif (seperti nominal uang, tanggal kedaluwarsa obat, atau dokumen) secara objektif tanpa menghakimi dan jaga kerahasiaannya sepenuhnya.',
          'Read sensitive details (such as currency bills, medicine expiration dates, or documents) objectively without judgment and keep them strictly confidential.',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1017),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          BahasaApp.teks('Panduan Relawan', 'Volunteer Guide'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...langkah.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B62F6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.$3,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF131B2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BahasaApp.teks(
                    'Contoh Komunikasi Efektif',
                    'Effective Communication Examples',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  BahasaApp.teks(
                    'Kurang Tepat: "Obatnya ada di sebelah situ dekat botol."',
                    'Avoid: "The medicine is over there near the bottle."',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFF87171),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  BahasaApp.teks(
                    'Tepat: "Strip obat parasetamol berada tepat di sebelah kanan gelas air Anda, sekitar 10 sentimeter."',
                    'Recommended: "The paracetamol blister pack is right next to your water glass, about 10 centimeters to the right."',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF4ADE80),
                    fontSize: 13,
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
}

class PusatBantuanPage extends StatelessWidget {
  const PusatBantuanPage({super.key, this.isRelawan = false});

  final bool isRelawan;

  @override
  Widget build(BuildContext context) {
    final faqs = isRelawan
        ? [
            (
              BahasaApp.teks(
                'Bagaimana cara menerima panggilan bantuan dari pengguna tunanetra?',
                'How do I answer an assistance call from a blind user?',
              ),
              BahasaApp.teks(
                'Pastikan tombol status di Beranda Relawan berada pada posisi Online. Ketika ada pengguna meminta bantuan, notifikasi panggilan masuk beserta nama pemanggil akan muncul di layar Anda—tekan tombol Terima untuk langsung terhubung.',
                'Make sure the status toggle on Volunteer Home is set to Online. When a user requests assistance, an incoming call card with their name will appear—tap Accept to connect immediately.',
              ),
            ),
            (
              BahasaApp.teks(
                'Apakah saya wajib aktif sepanjang hari?',
                'Do I need to stay online all day?',
              ),
              BahasaApp.teks(
                'Tidak. Layanan ini bersifat sukarela dan fleksibel. Anda bebas mengubah status ke Offline kapan pun sedang bekerja, beristirahat, atau berada di tempat bising.',
                'No. Volunteering is completely flexible. You can switch your status to Offline whenever you are working, resting, or in a noisy environment.',
              ),
            ),
            (
              BahasaApp.teks(
                'Bagaimana jika koneksi internet terputus saat membantu?',
                'What if my internet connection drops during a call?',
              ),
              BahasaApp.teks(
                'Jika koneksi terputus, sesi panggilan akan otomatis berakhir dan pengguna tunanetra dapat menekan kembali tombol Minta Bantuan untuk terhubung dengan relawan berikutnya.',
                'If the connection drops, the call session ends automatically and the blind user can tap Request Assistance again to connect with the next available volunteer.',
              ),
            ),
            (
              BahasaApp.teks(
                'Bagaimana cara memperbarui foto profil dan nama saya?',
                'How do I update my profile photo and display name?',
              ),
              BahasaApp.teks(
                'Buka menu Pengaturan → tekan tombol Edit Profil di kartu bagian atas → ubah nama atau pilih foto dari galeri, lalu tekan Simpan Perubahan.',
                'Open Settings → tap Edit Profile on the top card → update your name or select a photo from gallery, then tap Save Changes.',
              ),
            ),
            (
              BahasaApp.teks(
                'Bagaimana cara mengubah kata sandi akun relawan?',
                'How do I change my volunteer account password?',
              ),
              BahasaApp.teks(
                'Masuk ke Pengaturan → pilih Ubah Kata Sandi → masukkan kata sandi lama dan kata sandi baru minimal 8 karakter, lalu simpan.',
                'Go to Settings → select Change Password → enter your current password and a new password of at least 8 characters, then save.',
              ),
            ),
          ]
        : [
            (
              BahasaApp.teks(
                'Bagaimana cara meminta bantuan visual kepada relawan?',
                'How do I request visual assistance from a volunteer?',
              ),
              BahasaApp.teks(
                'Di layar Beranda, tekan tombol biru besar "MINTA BANTUAN". Sistem akan mencarikan relawan yang sedang Online dan menghubungkan panggilan video satu arah dari kamera belakang ponsel Anda.',
                'On the Home screen, tap the large blue "REQUEST ASSISTANCE" button. The system will find an Online volunteer and connect a live video call from your rear camera.',
              ),
            ),
            (
              BahasaApp.teks(
                'Apa saja hal yang bisa dibantu oleh relawan Teman Netra?',
                'What kinds of tasks can Teman Netra volunteers help with?',
              ),
              BahasaApp.teks(
                'Relawan dapat membantu membacakan label obat, tanggal kedaluwarsa makanan, nominal uang kertas, petunjuk arah ruangan, warna pakaian, hingga memeriksa layar perangkat elektronik.',
                'Volunteers can help read medicine labels, food expiration dates, banknote denominations, indoor directions, clothing colors, or check electronic appliance displays.',
              ),
            ),
            (
              BahasaApp.teks(
                'Apakah saya bisa mengganti kamera depan dan belakang saat panggilan?',
                'Can I switch between front and rear cameras during a call?',
              ),
              BahasaApp.teks(
                'Ya, Anda dapat beralih antara kamera depan dan kamera belakang kapan saja selama panggilan berlangsung. Gunakan kamera depan untuk mengecek pakaian atau menunjukkan barang di depan Anda, dan kamera belakang untuk melihat objek atau arah di sekitar.',
                'Yes, you can switch between the front and rear cameras anytime during a call. Use the front camera to check your outfit or show items in front of you, and the rear camera to view surrounding objects or directions.',
              ),
            ),
            (
              BahasaApp.teks(
                'Bagaimana jika saya lupa kata sandi saat ingin masuk?',
                'What if I forget my password when trying to log in?',
              ),
              BahasaApp.teks(
                'Pada layar Masuk, tekan tautan "Lupa Kata Sandi?", masukkan alamat email @gmail.com yang terdaftar, lalu buka tautan pemulihan sandi yang dikirim ke kotak masuk atau folder Spam email Anda.',
                'On the Login screen, tap "Forgot Password?", enter your registered @gmail.com address, and open the reset link sent to your inbox or Spam folder.',
              ),
            ),
            (
              BahasaApp.teks(
                'Bagaimana cara mengganti bahasa tampilan aplikasi?',
                'How do I change the app display language?',
              ),
              BahasaApp.teks(
                'Buka menu Pengaturan → pilih Bahasa → pilih antara Bahasa Indonesia atau English. Seluruh menu akan langsung menyesuaikan secara otomatis.',
                'Open Settings → select Language → choose between Bahasa Indonesia or English. All menus will update automatically.',
              ),
            ),
          ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1017),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          BahasaApp.teks('Pusat Bantuan', 'Help Center'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF131B2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF192744),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.support_agent_rounded,
                    color: Color(0xFF60A5FA),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BahasaApp.teks(
                          'Pertanyaan yang Sering Diajukan',
                          'Frequently Asked Questions',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        BahasaApp.teks(
                          'Temukan jawaban cepat seputar penggunaan aplikasi Teman Netra.',
                          'Find quick answers about using the Teman Netra application.',
                        ),
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF131B2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    iconColor: const Color(0xFF60A5FA),
                    collapsedIconColor: const Color(0xFF94A3B8),
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    title: Text(
                      faq.$1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          faq.$2,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF131B2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BahasaApp.teks(
                    'Kontak Dukungan Teknis',
                    'Technical Support Contact',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  BahasaApp.teks(
                    'Email Layanan: bantuan.temannetra@gmail.com\nVersi Aplikasi: 1.0.0 (Terintegrasi Firebase)',
                    'Support Email: bantuan.temannetra@gmail.com\nApp Version: 1.0.0 (Firebase Integrated)',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}