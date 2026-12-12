import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'pilih_peran_page.dart' show PeranPengguna;
import '../services/auth_service.dart';
import '../../tunanetra/screens/minta_bantuan_page.dart' show MyHomePage;
import '../../relawan/screens/menu_relawan_page.dart';
import '../../../shared/widgets/notifikasi_atas.dart';

class HalamanAkunPage extends StatefulWidget {
  const HalamanAkunPage({super.key, required this.peran});

  final PeranPengguna peran;

  @override
  State<HalamanAkunPage> createState() => _HalamanAkunPageState();
}

class _HalamanAkunPageState extends State<HalamanAkunPage> {
  final AuthService _authService = AuthService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _buatAkun = false;
  bool _kataSandiTerlihat = false;
  bool _isLoading = false;

  String? _errorEmailServer;
  String? _errorPasswordServer;

  // Regex khusus memastikan email memiliki username valid dan wajib berakhiran @gmail.com
  static final RegExp _regexGmail = RegExp(
    r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
  );

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String get _peranString =>
      widget.peran == PeranPengguna.inginMembantu ? 'relawan' : 'tunanetra';

  void _tampilkanError(String pesan, {String judul = 'Gagal Masuk / Daftar'}) {
    if (!mounted) return;
    NotifikasiAtas.tampilkan(
      context,
      judul: judul,
      pesan: pesan,
      tipe: TipeNotifikasi.error,
    );
  }

  String? _validasiEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_regexGmail.hasMatch(email)) {
      return 'Format email salah (wajib berakhiran @gmail.com)';
    }
    return null;
  }

  String _terjemahkanErrorFirebase(FirebaseAuthException e) {
    switch (e.code) {
      case 'belum-register':
        return 'Anda belum register, silakan register terlebih dahulu untuk melanjutkan login.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format email salah, wajib menggunakan @gmail.com.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 8 karakter).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Kata sandi yang Anda masukkan salah.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }

  Future<void> _prosesSubmit() async {
    setState(() {
      _errorEmailServer = null;
      _errorPasswordServer = null;
    });

    // Memicu border merah & pesan error pada tiap kolom
    if (!_formKey.currentState!.validate()) {
      final emailTeks = _emailController.text.trim();
      final adaKosong = (_buatAkun && _namaController.text.trim().isEmpty) ||
          emailTeks.isEmpty ||
          _passwordController.text.isEmpty ||
          (_buatAkun && _confirmPasswordController.text.isEmpty);

      if (adaKosong) {
        _tampilkanError(
          'Silakan lengkapi semua kolom yang belum diisi.',
          judul: 'Data Belum Lengkap',
        );
      } else if (!_regexGmail.hasMatch(emailTeks)) {
        _tampilkanError(
          'Email yang Anda masukkan salah. Pastikan menggunakan akhiran @gmail.com.',
          judul: 'Email Salah',
        );
      } else {
        _tampilkanError(
          'Silakan periksa kembali kolom yang ditandai merah.',
          judul: 'Periksa Input',
        );
      }
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    setState(() => _isLoading = true);

    try {
      if (_buatAkun) {
        await _authService.daftarAkun(
          nama: _namaController.text,
          email: email,
          password: password,
          peran: _peranString,
        );

        // Tutup sesi otomatis bawaan Firebase setelah register agar user harus login manual
        await _authService.keluar();

        if (!mounted) return;
        _namaController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();
        _formKey.currentState?.reset();

        setState(() {
          _buatAkun = false;
          _errorEmailServer = null;
          _errorPasswordServer = null;
        });

        NotifikasiAtas.tampilkan(
          context,
          judul: 'Registrasi Berhasil',
          pesan: 'Akun berhasil dibuat. Silakan masuk menggunakan akun Anda.',
          tipe: TipeNotifikasi.sukses,
        );
        return;
      } else {
        await _authService.masukAkun(
          email: email,
          password: password,
          peranDipilih: _peranString,
        );
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => widget.peran == PeranPengguna.inginMembantu
              ? const MenuRelawanPage()
              : const MyHomePage(),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          if (e.code == 'belum-register') {
            _errorEmailServer = 'Email belum terdaftar';
          } else if (e.code == 'wrong-password' ||
              e.code == 'invalid-credential') {
            _errorPasswordServer = 'Kata sandi salah';
          }
        });
      }
      _tampilkanError(_terjemahkanErrorFirebase(e));
    } catch (e) {
      _tampilkanError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _tampilkanDialogLupaSandi() {
    final TextEditingController resetEmailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    final GlobalKey<FormState> resetFormKey = GlobalKey<FormState>();
    bool sedangMengirim = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF131B2A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFF1E293B)),
              ),
              title: const Text(
                'Reset Kata Sandi',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: resetFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masukkan email akun (@gmail.com) yang terdaftar. Kami akan mengirimkan tautan untuk membuat kata sandi baru.',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: resetEmailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      validator: _validasiEmail,
                      decoration: _dekorasiKolom(
                        petunjuk: 'nama@gmail.com',
                        awalan: const Icon(
                          Icons.mail_outline,
                          color: Color(0xFF8C96A5),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: sedangMengirim
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                ElevatedButton(
                  onPressed: sedangMengirim
                      ? null
                      : () async {
                          if (!resetFormKey.currentState!.validate()) return;

                          setStateDialog(() => sedangMengirim = true);
                          try {
                            final emailTarget =
                                resetEmailController.text.trim().toLowerCase();
                            await _authService.kirimResetKataSandi(emailTarget);

                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            NotifikasiAtas.tampilkan(
                              this.context,
                              judul: 'Email Terkirim',
                              pesan:
                                  'Tautan reset kata sandi telah dikirim ke $emailTarget. Periksa kotak masuk atau folder Spam.',
                              tipe: TipeNotifikasi.sukses,
                              durasi: const Duration(seconds: 4),
                            );
                          } on FirebaseAuthException catch (e) {
                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            NotifikasiAtas.tampilkan(
                              this.context,
                              judul: 'Gagal Reset Sandi',
                              pesan: _terjemahkanErrorFirebase(e),
                              tipe: TipeNotifikasi.error,
                            );
                          } catch (e) {
                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            NotifikasiAtas.tampilkan(
                              this.context,
                              judul: 'Gagal Reset Sandi',
                              pesan:
                                  'Terjadi kendala saat mengirim email reset.',
                              tipe: TipeNotifikasi.error,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B62F6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: sedangMengirim
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Kirim Tautan',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  InputDecoration _dekorasiKolom({
    required String petunjuk,
    Widget? awalan,
    Widget? akhiran,
  }) {
    return InputDecoration(
      hintText: petunjuk,
      hintStyle: const TextStyle(color: Color(0xFF8C96A5)),
      prefixIcon: awalan,
      suffixIcon: akhiran,
      filled: true,
      fillColor: const Color(0xFF171E28),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      errorStyle: const TextStyle(
        color: Color(0xFFEF4444),
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF273140)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3B62F6), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0C1015),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0C1015),
          foregroundColor: Colors.white,
          leading: const BackButton(),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _buatAkun
                            ? widget.peran == PeranPengguna.inginMembantu
                                ? 'Menjadi Relawan'
                                : 'Menjadi Tuna Netra'
                            : 'Selamat Datang Kembali',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _buatAkun
                            ? 'Daftar sebagai ${widget.peran == PeranPengguna.membutuhkanBantuan ? 'pengguna' : 'relawan'} untuk melanjutkan.'
                            : 'Silakan masuk untuk melanjutkan.',
                        style: const TextStyle(color: Color(0xFF9AA4B2)),
                      ),
                      const SizedBox(height: 28),
                      if (_buatAkun) ...[
                        const Text(
                          'Nama Lengkap',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const Key('nameField'),
                          controller: _namaController,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          validator: (value) {
                            if (_buatAkun &&
                                (value == null || value.trim().isEmpty)) {
                              return 'Nama lengkap wajib diisi';
                            }
                            return null;
                          },
                          decoration: _dekorasiKolom(
                            petunjuk: 'Masukkan nama lengkap',
                            awalan: const Icon(
                              Icons.person_outline,
                              color: Color(0xFF8C96A5),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      const Text(
                        'Email',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('emailField'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        style: const TextStyle(color: Colors.white),
                        onChanged: (_) {
                          if (_errorEmailServer != null) {
                            setState(() => _errorEmailServer = null);
                          }
                        },
                        validator: _validasiEmail,
                        decoration: _dekorasiKolom(
                          petunjuk: 'nama@gmail.com',
                          awalan: const Icon(
                            Icons.mail_outline,
                            color: Color(0xFF8C96A5),
                            size: 20,
                          ),
                        ).copyWith(errorText: _errorEmailServer),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _buatAkun ? 'Kata Sandi Baru' : 'Kata Sandi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('passwordField'),
                        controller: _passwordController,
                        obscureText: !_kataSandiTerlihat,
                        textInputAction: _buatAkun
                            ? TextInputAction.next
                            : TextInputAction.done,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (_) {
                          if (_errorPasswordServer != null) {
                            setState(() => _errorPasswordServer = null);
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi wajib diisi';
                          }
                          if (_buatAkun && value.length < 8) {
                            return 'Kata sandi minimal 8 karakter';
                          }
                          return null;
                        },
                        decoration: _dekorasiKolom(
                          petunjuk:
                              _buatAkun ? 'Minimal 8 karakter' : 'Kata sandi',
                          awalan: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF8C96A5),
                            size: 20,
                          ),
                          akhiran: IconButton(
                            tooltip: _kataSandiTerlihat
                                ? 'Sembunyikan kata sandi'
                                : 'Tampilkan kata sandi',
                            onPressed: () => setState(
                              () => _kataSandiTerlihat = !_kataSandiTerlihat,
                            ),
                            icon: Icon(
                              _kataSandiTerlihat
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: const Color(0xFF8C96A5),
                              size: 20,
                            ),
                          ),
                        ).copyWith(errorText: _errorPasswordServer),
                      ),
                      if (_buatAkun) ...[
                        const SizedBox(height: 18),
                        const Text(
                          'Konfirmasi Kata Sandi',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          key: const Key('confirmPasswordField'),
                          controller: _confirmPasswordController,
                          obscureText: !_kataSandiTerlihat,
                          textInputAction: TextInputAction.done,
                          style: const TextStyle(color: Colors.white),
                          validator: (value) {
                            if (_buatAkun) {
                              if (value == null || value.isEmpty) {
                                return 'Konfirmasi kata sandi wajib diisi';
                              }
                              if (value != _passwordController.text) {
                                return 'Konfirmasi kata sandi tidak cocok';
                              }
                            }
                            return null;
                          },
                          decoration: _dekorasiKolom(
                            petunjuk: 'Ulangi kata sandi baru',
                            awalan: const Icon(
                              Icons.lock_outline,
                              color: Color(0xFF8C96A5),
                              size: 20,
                            ),
                          ),
                        ),
                      ] else
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _isLoading
                                ? null
                                : _tampilkanDialogLupaSandi,
                            child: const Text('Lupa Kata Sandi?'),
                          ),
                        ),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          key: const Key('accountSubmitButton'),
                          onPressed: _isLoading ? null : _prosesSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B62F6),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _buatAkun ? 'BUAT AKUN' : 'MASUK',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: Color(0xFF273140)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              _buatAkun
                                  ? 'SUDAH PUNYA AKUN?'
                                  : 'PENGGUNA BARU?',
                              style: const TextStyle(
                                color: Color(0xFF9AA4B2),
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: Color(0xFF273140)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                _formKey.currentState?.reset();
                                setState(() {
                                  _errorEmailServer = null;
                                  _errorPasswordServer = null;
                                  _buatAkun = !_buatAkun;
                                });
                              },
                        child: Text(
                          _buatAkun ? 'Masuk' : 'Buat Akun',
                          style: const TextStyle(
                            color: Color(0xFF3B62F6),
                            fontWeight: FontWeight.w600,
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
      );
}