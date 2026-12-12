import 'package:flutter/material.dart';

class BahasaApp {
  // 'id' = Bahasa Indonesia, 'en' = English
  static final ValueNotifier<String> kodeBahasa = ValueNotifier<String>('id');

  static bool get isInggris => kodeBahasa.value == 'en';

  static void aturBahasa(String kode) {
    if (kode == 'id' || kode == 'en') {
      kodeBahasa.value = kode;
    }
  }

  static String teks(String id, String en) {
    return isInggris ? en : id;
  }
}