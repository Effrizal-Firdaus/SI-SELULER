import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../features/auth/services/auth_service.dart';
import '../widgets/notifikasi_atas.dart';

class UbahKataSandiPage extends StatefulWidget {
  const UbahKataSandiPage({super.key});

  @override
  State<UbahKataSandiPage> createState() => _UbahKataSandiPageState();
}

class _UbahKataSandiPageState extends State<UbahKataSandiPage> {
  final AuthService _authService = AuthService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _sandiLamaController = TextEditingController();
  final TextEditingController _sandiBaruController = TextEditingController();
  final TextEditingController _konfirmasiSandiController =
      TextEditingController();

  bool _lihatSandiLama = false;
  bool _lihatSandiBaru = false;
  bool _lihatKonfirmasiSandi = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _sandiLamaController.dispose();
    _sandiBaruController.dispose();
    _konfirmasiSandiController.dispose();
    super.dispose();
  }

  Future<void> _simpanKataSandi() async {
    // Memicu border merah & pesan error di bawah tiap kolom jika belum valid
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final sandiLama = _sandiLamaController.text;
    final sandiBaru = _sandiBaruController.text;

    setState(() => _isLoading = true);

    try {
      await _authService.ubahKataSandi(
        kataSandiLama: sandiLama,
        kataSandiBaru: sandiBaru,
      );

      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Berhasil',
        pesan: 'Kata sandi Anda berhasil diperbarui.',
        tipe: TipeNotifikasi.sukses,
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String pesanError = 'Gagal memperbarui kata sandi.';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        pesanError = 'Kata sandi lama tidak sesuai.';
      } else if (e.code == 'weak-password') {
        pesanError = 'Kata sandi baru terlalu lemah.';
      } else if (e.code == 'requires-recent-login') {
        pesanError = 'Silakan keluar dan masuk ulang sebelum mengubah sandi.';
      }
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Gagal Ubah Sandi',
        pesan: pesanError,
        tipe: TipeNotifikasi.error,
      );
    } catch (e) {
      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Gagal Ubah Sandi',
        pesan: e.toString().replaceFirst('Exception: ', ''),
        tipe: TipeNotifikasi.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _dekorasiInput({
    required String hint,
    required bool terlihat,
    required VoidCallback onToggle,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
      prefixIcon: const Icon(
        Icons.lock_outline_rounded,
        color: Color(0xFF8C96A5),
        size: 20,
      ),
      suffixIcon: IconButton(
        onPressed: onToggle,
        icon: Icon(
          terlihat ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: const Color(0xFF8C96A5),
          size: 20,
        ),
      ),
      filled: true,
      fillColor: const Color(0xFF131B2A),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      errorStyle: const TextStyle(
        color: Color(0xFFEF4444),
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF273140), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF3B62F6), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.8),
      ),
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
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF171F2C),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Kembali',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Ubah Kata Sandi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masukkan kata sandi lama dan kata sandi baru Anda.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Kata Sandi Lama',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _sandiLamaController,
                          obscureText: !_lihatSandiLama,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kata sandi lama wajib diisi';
                            }
                            return null;
                          },
                          decoration: _dekorasiInput(
                            hint: 'Masukkan kata sandi lama',
                            terlihat: _lihatSandiLama,
                            onToggle: () => setState(
                              () => _lihatSandiLama = !_lihatSandiLama,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Kata Sandi Baru',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _sandiBaruController,
                          obscureText: !_lihatSandiBaru,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kata sandi baru wajib diisi';
                            }
                            if (value.length < 8) {
                              return 'Kata sandi baru minimal 8 karakter';
                            }
                            if (value == _sandiLamaController.text) {
                              return 'Kata sandi baru tidak boleh sama dengan yang lama';
                            }
                            return null;
                          },
                          decoration: _dekorasiInput(
                            hint: 'Minimal 8 karakter',
                            terlihat: _lihatSandiBaru,
                            onToggle: () => setState(
                              () => _lihatSandiBaru = !_lihatSandiBaru,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Ulangi Kata Sandi Baru',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _konfirmasiSandiController,
                          obscureText: !_lihatKonfirmasiSandi,
                          textInputAction: TextInputAction.done,
                          style: const TextStyle(color: Colors.white),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Konfirmasi kata sandi baru wajib diisi';
                            }
                            if (value != _sandiBaruController.text) {
                              return 'Konfirmasi kata sandi baru tidak cocok';
                            }
                            return null;
                          },
                          decoration: _dekorasiInput(
                            hint: 'Ulangi kata sandi baru',
                            terlihat: _lihatKonfirmasiSandi,
                            onToggle: () => setState(
                              () => _lihatKonfirmasiSandi =
                                  !_lihatKonfirmasiSandi,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF131B2A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFF1E293B),
                              width: 1,
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                color: Color(0xFF60A5FA),
                                size: 18,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Kata sandi lama harus benar agar perubahan bisa disimpan.',
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _simpanKataSandi,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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
                                : const Text(
                                    'Simpan Kata Sandi',
                                    style: TextStyle(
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
              ),
            );
          },
        ),
      ),
    );
  }
}