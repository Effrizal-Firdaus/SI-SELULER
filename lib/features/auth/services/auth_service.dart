import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // 1. CREATE: Daftar akun baru & simpan profil ke Firestore
  Future<void> daftarAkun({
    required String nama,
    required String email,
    required String password,
    required String peran, // 'tunanetra' atau 'relawan'
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user!.uid;

    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'nama': nama.trim(),
      'email': email.trim(),
      'peran': peran,
      'isOnline': peran == 'relawan',
      'tahunBergabung': DateTime.now().year,
      'orangDibantu': 0,
      'totalPanggilan': 0,
      'totalDetikRelawan': 0,
      'totalRating': 0.0,
      'jumlahPenilai': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 2. LOGIN & READ PERAN: Cek apakah sudah register, lalu masuk & validasi peran
  Future<Map<String, dynamic>> masukAkun({
    required String email,
    required String password,
    required String peranDipilih,
  }) async {
    final emailBersih = email.trim();

    // Cek terlebih dahulu di koleksi 'users' apakah email sudah pernah register
    final cekUser = await _firestore
        .collection('users')
        .where('email', isEqualTo: emailBersih)
        .limit(1)
        .get();

    if (cekUser.docs.isEmpty) {
      throw FirebaseAuthException(
        code: 'belum-register',
        message:
            'Anda belum register, silakan register terlebih dahulu untuk melanjutkan login.',
      );
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: emailBersih,
      password: password,
    );

    final uid = credential.user!.uid;
    final doc = await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'belum-register',
        message:
            'Anda belum register, silakan register terlebih dahulu untuk melanjutkan login.',
      );
    }

    final data = doc.data()!;
    if (data['peran'] != peranDipilih) {
      await _auth.signOut();
      throw Exception(
        'Akun ini terdaftar sebagai ${data['peran']}, bukan $peranDipilih.',
      );
    }

    return data;
  }

  // 3. READ: Stream data profil pengguna secara realtime
  Stream<DocumentSnapshot> streamProfilUser() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const Stream<DocumentSnapshot>.empty();
    }
    return _firestore.collection('users').doc(uid).snapshots();
  }

  // 4. UPDATE: Ubah nama profil (dan foto jika ada) di Firestore
  Future<void> updateNamaProfil(String namaBaru, {String? fotoBase64}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final Map<String, dynamic> dataUpdate = {
      'nama': namaBaru.trim(),
    };

    if (fotoBase64 != null) {
      dataUpdate['fotoBase64'] = fotoBase64;
    }

    await _firestore.collection('users').doc(uid).update(dataUpdate);
  }

  // 5. UPDATE: Ubah status Online/Offline Relawan di Firestore
  Future<void> updateStatusRelawan(bool isOnline) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).update({
      'isOnline': isOnline,
    });
  }

  // 5B. UPDATE: Simpan preferensi pengaturan (bahasa & notifikasi) ke Firestore
  Future<void> updatePengaturanUser({
    String? bahasa,
    bool? notifPanggilan,
    bool? notifSuara,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final Map<String, dynamic> dataUpdate = {};
    if (bahasa != null) dataUpdate['bahasa'] = bahasa;
    if (notifPanggilan != null) dataUpdate['notifPanggilan'] = notifPanggilan;
    if (notifSuara != null) dataUpdate['notifSuara'] = notifSuara;

    if (dataUpdate.isNotEmpty) {
      await _firestore.collection('users').doc(uid).update(dataUpdate);
    }
  }

  // 6. UPDATE: Ubah kata sandi & catat waktu pembaruan di Firestore
  Future<void> ubahKataSandi({
    required String kataSandiLama,
    required String kataSandiBaru,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: kataSandiLama,
    );

    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(kataSandiBaru);

    // Mencatat timestamp perubahan sandi di Firestore (aman, tanpa menyimpan password)
    await _firestore.collection('users').doc(user.uid).update({
      'passwordUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 6B. LUPA KATA SANDI: Cek email terdaftar di Firestore lalu kirim link reset via Firebase Auth
  Future<void> kirimResetKataSandi(String email) async {
    final emailBersih = email.trim();

    final cekUser = await _firestore
        .collection('users')
        .where('email', isEqualTo: emailBersih)
        .limit(1)
        .get();

    if (cekUser.docs.isEmpty) {
      throw FirebaseAuthException(
        code: 'belum-register',
        message:
            'Email ini belum terdaftar. Silakan register terlebih dahulu.',
      );
    }

    await _auth.sendPasswordResetEmail(email: emailBersih);
  }

  // 7. LOGOUT
  Future<void> keluar() async {
    await _auth.signOut();
  }

  // 8. DELETE: Verifikasi sandi, hapus dokumen Firestore & akun Authentication
  Future<void> hapusAkun({required String password}) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    // Re-autentikasi agar Firebase Auth mengizinkan penghapusan akun permanen
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(cred);

    final uid = user.uid;

    // 1. Hapus data profil di Cloud Firestore
    await _firestore.collection('users').doc(uid).delete();

    // 2. Hapus akun dari Firebase Authentication
    await user.delete();
  }
}