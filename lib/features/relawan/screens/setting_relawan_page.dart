import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../auth/screens/pilih_peran_page.dart';
import '../../auth/services/auth_service.dart';
import '../../../shared/screens/menu_pengaturan_detail.dart';
import '../../../shared/screens/ubah_kata_sandi_page.dart';
import '../../../shared/services/bahasa_app.dart';
import '../../../shared/widgets/notifikasi_atas.dart';
import 'edit_profil_relawan_page.dart';
import 'menu_relawan_page.dart';
import 'profil_relawan_page.dart';

class SettingRelawanPage extends StatefulWidget {
  const SettingRelawanPage({
    super.key,
    this.isEmbedded = false,
  });

  final bool isEmbedded;

  @override
  State<SettingRelawanPage> createState() => _SettingRelawanPageState();
}

class _SettingRelawanPageState extends State<SettingRelawanPage> {
  final AuthService _authService = AuthService();

  Future<void> _bukaEditProfil(String namaSaatIni) async {
    await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilRelawanPage(namaAwal: namaSaatIni),
      ),
    );
  }

  void _konfirmasiKeluar() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF131B2A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF1E293B)),
          ),
          title: Text(
            BahasaApp.teks('Keluar dari Akun?', 'Log Out of Account?'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            BahasaApp.teks(
              'Apakah Anda yakin ingin keluar dari akun ini?',
              'Are you sure you want to log out of this account?',
            ),
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                BahasaApp.teks('Batal', 'Cancel'),
                style: const TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _authService.keluar();
                if (!mounted) return;
                NotifikasiAtas.tampilkan(
                  context,
                  judul: BahasaApp.teks('Berhasil Keluar', 'Logged Out'),
                  pesan: BahasaApp.teks(
                    'Anda telah keluar dari akun.',
                    'You have been logged out of your account.',
                  ),
                  tipe: TipeNotifikasi.info,
                );
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const PilihPeranPage(),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                BahasaApp.teks('Ya, Keluar', 'Yes, Log Out'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _konfirmasiHapusAkun() {
    final TextEditingController sandiController = TextEditingController();
    final GlobalKey<FormState> formHapusKey = GlobalKey<FormState>();
    bool sedangMenghapus = false;
    bool lihatSandi = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF131B2A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFF1E293B)),
              ),
              title: Text(
                BahasaApp.teks(
                  'Hapus Akun Permanen?',
                  'Delete Account Permanently?',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: formHapusKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      BahasaApp.teks(
                        'Seluruh data profil Anda di database dan akun login akan dihapus permanen. Masukkan kata sandi untuk konfirmasi:',
                        'All of your profile data in the database and login account will be permanently deleted. Enter your password to confirm:',
                      ),
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: sandiController,
                      obscureText: !lihatSandi,
                      style: const TextStyle(color: Colors.white),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return BahasaApp.teks(
                            'Kata sandi wajib diisi',
                            'Password is required',
                          );
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: BahasaApp.teks(
                          'Masukkan kata sandi Anda',
                          'Enter your password',
                        ),
                        hintStyle: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          color: Color(0xFF8C96A5),
                          size: 20,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setStateDialog(() => lihatSandi = !lihatSandi),
                          icon: Icon(
                            lihatSandi
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: const Color(0xFF8C96A5),
                            size: 20,
                          ),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0B1017),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF273140)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1.5,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1.5,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFEF4444),
                            width: 1.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: sedangMenghapus
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: Text(
                    BahasaApp.teks('Batal', 'Cancel'),
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                ElevatedButton(
                  onPressed: sedangMenghapus
                      ? null
                      : () async {
                          if (!formHapusKey.currentState!.validate()) return;

                          setStateDialog(() => sedangMenghapus = true);
                          try {
                            await _authService.hapusAkun(
                              password: sandiController.text,
                            );

                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            NotifikasiAtas.tampilkan(
                              this.context,
                              judul: BahasaApp.teks(
                                'Akun Dihapus',
                                'Account Deleted',
                              ),
                              pesan: BahasaApp.teks(
                                'Akun dan data Anda telah dihapus permanen dari Firebase.',
                                'Your account and data have been permanently deleted from Firebase.',
                              ),
                              tipe: TipeNotifikasi.sukses,
                            );
                            Navigator.of(this.context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const PilihPeranPage(),
                              ),
                              (route) => false,
                            );
                          } on FirebaseAuthException catch (e) {
                            setStateDialog(() => sedangMenghapus = false);
                            if (!mounted) return;
                            String pesan = BahasaApp.teks(
                              'Gagal menghapus akun.',
                              'Failed to delete account.',
                            );
                            if (e.code == 'wrong-password' ||
                                e.code == 'invalid-credential') {
                              pesan = BahasaApp.teks(
                                'Kata sandi yang Anda masukkan salah.',
                                'The password you entered is incorrect.',
                              );
                            }
                            NotifikasiAtas.tampilkan(
                              this.context,
                              judul: BahasaApp.teks(
                                'Gagal Hapus Akun',
                                'Account Deletion Failed',
                              ),
                              pesan: pesan,
                              tipe: TipeNotifikasi.error,
                            );
                          } catch (e) {
                            setStateDialog(() => sedangMenghapus = false);
                            if (!mounted) return;
                            NotifikasiAtas.tampilkan(
                              this.context,
                              judul: BahasaApp.teks(
                                'Gagal Hapus Akun',
                                'Account Deletion Failed',
                              ),
                              pesan: e
                                  .toString()
                                  .replaceFirst('Exception: ', ''),
                              tipe: TipeNotifikasi.error,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: sedangMenghapus
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          BahasaApp.teks(
                            'Hapus Permanen',
                            'Delete Permanently',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BahasaApp.kodeBahasa,
      builder: (context, _, __) {
        return StreamBuilder<DocumentSnapshot>(
          stream: _authService.streamProfilUser(),
          builder: (context, snapshot) {
            String namaRelawan = BahasaApp.teks('Memuat...', 'Loading...');
            String emailRelawan = _authService.currentUser?.email ?? '';
            String? fotoBase64;

            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>?;
              namaRelawan = data?['nama'] as String? ??
                  BahasaApp.teks('Relawan', 'Volunteer');
              emailRelawan = data?['email'] as String? ?? emailRelawan;
              fotoBase64 = data?['fotoBase64'] as String?;
            }

            return Scaffold(
              backgroundColor: const Color(0xFF0B1017),
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B1017),
                elevation: 0,
                automaticallyImplyLeading: false,
                title: Text(
                  BahasaApp.teks('Pengaturan', 'Settings'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              body: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 12.0,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131B2A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF1E293B),
                                  border: Border.all(
                                    color: const Color(0xFF3B62F6),
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: (fotoBase64 != null &&
                                          fotoBase64.isNotEmpty)
                                      ? Image.memory(
                                          base64Decode(fotoBase64),
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.person,
                                          color: Color(0xFF60A5FA),
                                          size: 30,
                                        ),
                                ),
                              ),
                              Positioned(
                                right: 2,
                                bottom: 2,
                                child: Container(
                                  width: 13,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22C55E),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF131B2A),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  namaRelawan,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  emailRelawan,
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _bukaEditProfil(namaRelawan),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 15,
                              color: Color(0xFF60A5FA),
                            ),
                            label: Text(
                              BahasaApp.teks('Edit Profil', 'Edit Profile'),
                              style: const TextStyle(
                                color: Color(0xFF60A5FA),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFF192338),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildMenuItem(
                      icon: Icons.verified_outlined,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks(
                        'Profil Relawan',
                        'Volunteer Profile',
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfilRelawanPage(),
                          ),
                        );
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.notifications_none_rounded,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks('Notifikasi', 'Notifications'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotifikasiSettingPage(),
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      icon: Icons.translate_rounded,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks('Bahasa', 'Language'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BahasaSettingPage(),
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      icon: Icons.shield_outlined,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks(
                        'Privasi & Keamanan',
                        'Privacy & Security',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivasiKeamananPage(),
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      icon: Icons.menu_book_outlined,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks(
                        'Panduan Relawan',
                        'Volunteer Guide',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PanduanRelawanPage(),
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      icon: Icons.help_outline_rounded,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks('Pusat Bantuan', 'Help Center'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const PusatBantuanPage(isRelawan: true),
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      icon: Icons.vpn_key_outlined,
                      iconColor: const Color(0xFF60A5FA),
                      title: BahasaApp.teks(
                        'Ubah Kata Sandi',
                        'Change Password',
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UbahKataSandiPage(),
                          ),
                        );
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFEF4444),
                      iconBgColor: const Color(0xFF2A161D),
                      title: BahasaApp.teks('Keluar', 'Log Out'),
                      titleColor: const Color(0xFFEF4444),
                      onTap: _konfirmasiKeluar,
                    ),
                    _buildMenuItem(
                      icon: Icons.delete_outline_rounded,
                      iconColor: const Color(0xFFEF4444),
                      iconBgColor: const Color(0xFF2A161D),
                      title: BahasaApp.teks('Hapus Akun', 'Delete Account'),
                      titleColor: const Color(0xFFEF4444),
                      onTap: _konfirmasiHapusAkun,
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: widget.isEmbedded
                  ? null
                  : Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF0B1017),
                        border: Border(
                          top: BorderSide(color: Color(0xFF1A2332), width: 1),
                        ),
                      ),
                      child: BottomNavigationBar(
                        currentIndex: 1,
                        backgroundColor: const Color(0xFF0B1017),
                        elevation: 0,
                        selectedItemColor: const Color(0xFF3B62F6),
                        unselectedItemColor: const Color(0xFF64748B),
                        selectedFontSize: 12,
                        unselectedFontSize: 12,
                        type: BottomNavigationBarType.fixed,
                        onTap: (index) {
                          if (index == 0) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MenuRelawanPage(),
                              ),
                            );
                          }
                        },
                        items: [
                          BottomNavigationBarItem(
                            icon: const Padding(
                              padding: EdgeInsets.only(bottom: 4.0),
                              child: Icon(Icons.home_outlined),
                            ),
                            label: BahasaApp.teks('Beranda', 'Home'),
                          ),
                          BottomNavigationBarItem(
                            icon: const Padding(
                              padding: EdgeInsets.only(bottom: 4.0),
                              child: Icon(Icons.settings_outlined),
                            ),
                            label: BahasaApp.teks('Pengaturan', 'Settings'),
                          ),
                        ],
                      ),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    Color iconBgColor = const Color(0xFF131B2A),
    required String title,
    Color titleColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      onTap: onTap,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: iconBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor,
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        color: Color(0xFF64748B),
        size: 15,
      ),
    );
  }
}