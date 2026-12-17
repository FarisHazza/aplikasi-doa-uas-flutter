import 'dart:io';

import 'package:aplikasi_doa_uts/models/doa.dart';
import 'package:aplikasi_doa_uts/services/doa_api.dart';

// Pemeriksaan pilihan. Gunakan sekali saat terhubung ke internet.
Future<void> main() async {
  const api = DoaApi();
  for (final kategori in [false, true]) {
    final url = kategori ? DoaApi.urlKategori : DoaApi.urlHarian;
    try {
      final hasil = await (kategori ? api.kategori() : api.harian());
      if (hasil.isEmpty) throw const GagalMemuat('Daftar kosong.');
      final grup = KategoriDoa.kelompokkan(hasil);
      final tambahan = kategori ? ', ${grup.length} kategori' : '';
      stdout.writeln('$url | HTTP 200 | ${hasil.length} bacaan$tambahan');
    } catch (e) {
      stderr.writeln('$url | $e');
      exitCode = 1;
    }
  }
}
