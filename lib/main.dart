import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pages/halaman_daftar_doa.dart';
import 'pages/halaman_kategori.dart';
import 'services/doa_api.dart';
import 'tema.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    final teks = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Noto Naskh Arabic'], teks);
  });
  runApp(const AplikasiDoaApp());
}

class AplikasiDoaApp extends StatelessWidget {
  const AplikasiDoaApp({super.key, this.api = const DoaApi()});

  final DoaApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kumpulan Doa Harian',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F7F6),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)
            .copyWith(primary: hijau, onSurface: tinta),
        appBarTheme: const AppBarTheme(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      home: HalamanDaftarDoa(api: api),
      routes: {HalamanKategori.rute: (context) => HalamanKategori(api: api)},
    );
  }
}
