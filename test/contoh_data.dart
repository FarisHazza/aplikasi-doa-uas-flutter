import 'dart:convert';

import 'package:http/http.dart' as http;

// Contoh buatan khusus pengujian. Tidak menjadi sumber bacaan aplikasi.
const harian = [
  {
    'id': '1',
    'doa': 'Contoh Pagi',
    'ayat': 'نَصٌّ',
    'latin': 'Latin A',
    'artinya': 'Arti pertama',
  },
  {
    'id': '2',
    'doa': 'Contoh Malam',
    'ayat': 'نَصٌّ',
    'latin': 'Latin B',
    'artinya': 'Arti kedua',
  },
];
const isi = [
  {
    'id': 10,
    'grup': 'Perjalanan',
    'nama': 'Contoh Naik',
    'ar': 'نَصٌّ',
    'tr': 'Latin C',
    'idn': 'Arti ketiga',
    'tentang': 'Catatan C',
    'tag': ['kendaraan'],
  },
  {'id': 11, 'grup': 'Tidur', 'nama': 'Contoh Tidur', 'ar': 'نَصٌّ'},
  {
    'id': 12,
    'grup': 'Perjalanan',
    'nama': 'Contoh Pulang',
    'ar': 'نَصٌّ',
    'tr': 'Latin D',
    'idn': 'Arti keempat',
  },
];
const kategori = {'status': 'success', 'data': isi};

http.Response balasan(Object data) =>
    http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
