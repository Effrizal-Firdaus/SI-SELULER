import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/services/auth_service.dart';

import '../../../shared/widgets/notifikasi_atas.dart';

class EditProfilRelawanPage extends StatefulWidget {
  const EditProfilRelawanPage({
    super.key,
    required this.namaAwal,
  });

  final String namaAwal;

  @override
  State<EditProfilRelawanPage> createState() => _EditProfilRelawanPageState();
}

class _EditProfilRelawanPageState extends State<EditProfilRelawanPage> {
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _namaController;

  Uint8List? _fotoBytes;
  String? _fotoBase64Baru;
  bool _isLoading = false;
  bool _sudahMuatFotoAwal = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.namaAwal);
    _muatFotoSaatIni();
  }

  Future<void> _muatFotoSaatIni() async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!mounted) return;
    final base64Str = doc.data()?['fotoBase64'] as String?;
    if (base64Str != null && base64Str.isNotEmpty && !_sudahMuatFotoAwal) {
      setState(() {
        _fotoBytes = base64Decode(base64Str);
        _sudahMuatFotoAwal = true;
      });
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

Future<void> _pilihFotoDariPerangkat() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 75,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      if (!mounted) return;

      setState(() {
        _fotoBytes = bytes;
        _fotoBase64Baru = base64Encode(bytes);
      });

      NotifikasiAtas.tampilkan(
        context,
        judul: 'Foto Siap Digunakan',
        pesan: 'Tekan Simpan Perubahan untuk menerapkan foto profil.',
        tipe: TipeNotifikasi.info,
      );
    } catch (e) {
      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Gagal Memilih Foto',
        pesan: 'Terjadi kendala saat mengambil foto: $e',
        tipe: TipeNotifikasi.error,
      );
    }
  }

  Future<void> _simpanPerubahan() async {
    final namaBaru = _namaController.text.trim();
    if (namaBaru.isEmpty) {
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Nama Kosong',
        pesan: 'Nama lengkap tidak boleh kosong.',
        tipe: TipeNotifikasi.error,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.updateNamaProfil(
        namaBaru,
        fotoBase64: _fotoBase64Baru,
      );

      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Profil Diperbarui',
        pesan: 'Perubahan profil berhasil disimpan ke database.',
        tipe: TipeNotifikasi.sukses,
      );
      Navigator.pop(context, namaBaru);
    } catch (e) {
      if (!mounted) return;
      NotifikasiAtas.tampilkan(
        context,
        judul: 'Gagal Menyimpan',
        pesan: 'Gagal menyimpan profil: $e',
        tipe: TipeNotifikasi.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
                        'Edit Profil',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ubah foto profil dari perangkat dan nama Anda.',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF131B2A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF1E293B),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Foto Profil',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF1E293B),
                                border: Border.all(
                                  color: const Color(0xFF3B62F6),
                                  width: 2.5,
                                ),
                              ),
                              child: ClipOval(
                                child: _fotoBytes != null
                                    ? Image.memory(
                                        _fotoBytes!,
                                        fit: BoxFit.cover,
                                      )
                                    : const Icon(
                                        Icons.person,
                                        color: Color(0xFF60A5FA),
                                        size: 48,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            OutlinedButton.icon(
                              onPressed:
                                  _isLoading ? null : _pilihFotoDariPerangkat,
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 16,
                                color: Color(0xFF93C5FD),
                              ),
                              label: const Text(
                                'Pilih Foto dari Galeri / Folder',
                                style: TextStyle(
                                  color: Color(0xFF93C5FD),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFF192742),
                                side: const BorderSide(
                                  color: Color(0xFF283E6B),
                                  width: 1,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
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
                      const Text(
                        'Nama Lengkap',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _namaController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            color: Color(0xFF8C96A5),
                            size: 20,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF131B2A),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF273140),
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
                      const Spacer(),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _simpanPerubahan,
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
                                  'Simpan Perubahan',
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
            );
          },
        ),
      ),
    );
  }
}