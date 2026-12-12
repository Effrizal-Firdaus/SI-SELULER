import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _callsRef =>
      _firestore.collection('calls');

  Future<String> buatPermintaanPanggilan({
    required String tunanetraNama,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    final docRef = await _callsRef.add({
      'tunanetraUid': user.uid,
      'tunanetraNama': tunanetraNama,
      'relawanUid': null,
      'relawanNama': null,
      'status': 'menunggu',
      'kameraDepan': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamPanggilan(
    String callId,
  ) {
    return _callsRef.doc(callId).snapshots();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> ambilDetailPanggilan(
    String callId,
  ) {
    return _callsRef.doc(callId).get();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamPanggilanMenunggu() {
    return _callsRef.where('status', isEqualTo: 'menunggu').snapshots();
  }

  Future<void> terimaPanggilan({
    required String callId,
    required String relawanNama,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Sesi relawan tidak ditemukan.');
    }

    final docRef = _callsRef.doc(callId);
    await _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(docRef);
      if (!snap.exists) {
        throw Exception('Permintaan panggilan sudah tidak tersedia.');
      }
      final statusSaatIni = snap.data()?['status'] as String?;
      if (statusSaatIni != 'menunggu') {
        throw Exception(
          'Panggilan sudah diterima relawan lain atau dibatalkan.',
        );
      }

      transaction.update(docRef, {
        'status': 'terhubung',
        'relawanUid': user.uid,
        'relawanNama': relawanNama,
        'connectedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> ubahArahKamera({
    required String callId,
    required bool kameraDepan,
  }) async {
    await _callsRef.doc(callId).update({
      'kameraDepan': kameraDepan,
    });
  }

  Future<void> batalkanPermintaan(String callId) async {
    await _callsRef.doc(callId).update({
      'status': 'dibatalkan',
      'endedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> akhiriPanggilan({
    required String callId,
    required int durasiDetik,
  }) async {
    final docRef = _callsRef.doc(callId);
    final snap = await docRef.get();
    if (!snap.exists) return;

    final data = snap.data()!;
    if (data['status'] == 'selesai') return;

    await docRef.update({
      'status': 'selesai',
      'durasiDetik': durasiDetik,
      'endedAt': FieldValue.serverTimestamp(),
    });

    final tunanetraUid = data['tunanetraUid'] as String?;
    final relawanUid = data['relawanUid'] as String?;

    if (tunanetraUid != null && tunanetraUid.isNotEmpty) {
      await _firestore.collection('users').doc(tunanetraUid).update({
        'totalPanggilan': FieldValue.increment(1),
      });
    }

    if (relawanUid != null && relawanUid.isNotEmpty) {
      await _firestore.collection('users').doc(relawanUid).update({
        'orangDibantu': FieldValue.increment(1),
        'totalPanggilan': FieldValue.increment(1),
        'totalDetikRelawan': FieldValue.increment(durasiDetik),
      });
    }
  }

  // Simpan rating dari Tunanetra ke profil Relawan di Firestore
  Future<void> kirimRatingRelawan({
    required String callId,
    required int rating,
  }) async {
    final snap = await _callsRef.doc(callId).get();
    if (!snap.exists) return;

    final data = snap.data()!;
    final relawanUid = data['relawanUid'] as String?;
    final sudahDinilai = data['sudahDinilai'] as bool? ?? false;

    if (sudahDinilai || relawanUid == null || relawanUid.isEmpty) return;

    await _firestore.collection('users').doc(relawanUid).update({
      'totalRating': FieldValue.increment(rating),
      'jumlahPenilai': FieldValue.increment(1),
    });

    await _callsRef.doc(callId).update({
      'rating': rating,
      'sudahDinilai': true,
    });
  }

  // Kirim pesan dari Relawan ke koleksi 'pesan' milik Tunanetra di Firestore
  Future<void> kirimPesanSetelahPanggilan({
    required String callId,
    required String isiPesan,
  }) async {
    final snap = await _callsRef.doc(callId).get();
    if (!snap.exists) {
      throw Exception('Data panggilan tidak ditemukan.');
    }

    final data = snap.data()!;
    final penerimaUid = data['tunanetraUid'] as String?;
    final namaRelawan = data['relawanNama'] as String? ?? 'Relawan';

    if (penerimaUid == null || penerimaUid.isEmpty) {
      throw Exception('Akun penerima tunanetra tidak ditemukan.');
    }

    final sekarang = DateTime.now();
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
    final tanggalFormat =
        '${sekarang.day} ${namaBulan[sekarang.month - 1]} ${sekarang.year}';
    final jamFormat =
        '${sekarang.hour.toString().padLeft(2, '0')}:${sekarang.minute.toString().padLeft(2, '0')}';

    await _firestore.collection('pesan').add({
      'callId': callId,
      'penerimaUid': penerimaUid,
      'pengirimUid': _auth.currentUser?.uid ?? '',
      'namaRelawan': namaRelawan,
      'isiPesan': isiPesan.trim(),
      'tanggal': tanggalFormat,
      'jam': jamFormat,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}