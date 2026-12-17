import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/doa.dart';

class GagalMemuat implements Exception {
  const GagalMemuat(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

class DoaApi {
  // Client opsional membuat tes bisa berjalan tanpa menghubungi internet.
  const DoaApi({this.client, this.batasWaktu = const Duration(seconds: 12)});
  final http.Client? client;
  final Duration batasWaktu;

  static final urlHarian = Uri.https(
    'doa-doa-api-ahmadramadhan.fly.dev',
    '/api',
  );
  static final urlKategori = Uri.https('equran.id', '/api/doa');

  Future<List<Doa>> harian() => _ambil(urlHarian, kategori: false);
  Future<List<Doa>> kategori() => _ambil(urlKategori, kategori: true);

  Future<List<Doa>> _ambil(Uri url, {required bool kategori}) async {
    try {
      final response = await (client?.get(url) ?? http.get(url)).timeout(
        batasWaktu,
      );
      if (response.statusCode != 200) {
        throw GagalMemuat(
          'Server mengembalikan HTTP ${response.statusCode}. Silakan coba lagi.',
        );
      }
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      // API UTS mengirim larik langsung. EQuran.id membungkusnya dalam data.
      Object? items = json;
      if (kategori) {
        if (json is! Map<String, dynamic> || json['status'] != 'success') {
          throw const FormatException('Status EQuran.id tidak valid.');
        }
        items = json['data'];
      }
      if (items is! List) throw const FormatException('Daftar tidak valid.');
      return items
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Entri doa tidak valid.');
            }
            return kategori ? Doa.dariEQuran(item) : Doa.fromJson(item);
          })
          .toList(growable: false);
    } on TimeoutException {
      throw const GagalMemuat(
        'Waktu tunggu habis. Periksa koneksi lalu coba lagi.',
      );
    } on FormatException {
      throw const GagalMemuat(
        'Format data dari server tidak sesuai. Coba lagi nanti.',
      );
    } on http.ClientException {
      throw const GagalMemuat(
        'Tidak dapat terhubung. Periksa koneksi internet Anda.',
      );
    }
  }
}
