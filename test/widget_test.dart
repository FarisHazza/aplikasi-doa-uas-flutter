import 'dart:async';

import 'package:aplikasi_doa_uts/main.dart';
import 'package:aplikasi_doa_uts/services/doa_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'contoh_data.dart';

Future<void> buka(
  WidgetTester t,
  MockClientHandler handler, {
  double lebar = 412,
}) async {
  t.view.physicalSize = Size(lebar, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(AplikasiDoaApp(api: DoaApi(client: MockClient(handler))));
}

Future<void> cari(WidgetTester t, String teks) async {
  await t.enterText(find.byType(TextField), teks);
  await t.pumpAndSettle();
}

Future<void> ketuk(WidgetTester t, String teks) async {
  await t.tap(find.text(teks));
  await t.pumpAndSettle();
}

Future<void> kembali(WidgetTester t) async {
  await t.pageBack();
  await t.pumpAndSettle();
}

Future<http.Response> normal(http.Request r) async =>
    balasan(r.url == DoaApi.urlHarian ? harian : kategori);

void main() {
  testWidgets(
    'W01 Home menunggu, mencari terjemahan, membuka detail dan kembali',
    (t) async {
      final tunggu = Completer<http.Response>();
      var hit = 0;
      await buka(t, (r) {
        hit++;
        return tunggu.future;
      });
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Jelajahi Kategori'), findsOneWidget);
      tunggu.complete(balasan(harian));
      await t.pumpAndSettle();
      expect(find.text('Contoh Pagi'), findsOneWidget);
      await cari(t, 'keDUA');
      expect(find.text('Contoh Pagi'), findsNothing);
      await ketuk(t, 'Contoh Malam');
      expect(find.text('Detail Doa'), findsOneWidget);
      expect(find.text('Latin B'), findsOneWidget);
      expect(find.text('Arti kedua'), findsOneWidget);
      expect(
        t.widget<Text>(find.text('نَصٌّ')).textDirection,
        TextDirection.rtl,
      );
      await kembali(t);
      expect(find.text('keDUA'), findsOneWidget);
      await t.tap(find.byTooltip('Hapus pencarian'));
      await t.pumpAndSettle();
      expect(find.text('Contoh Pagi'), findsOneWidget);
      expect(hit, 1);
    },
  );

  testWidgets(
    'W02 Home mencari judul, hasil kosong, reset, ikon dan tarik untuk memuat ulang',
    (t) async {
      var hit = 0;
      await buka(t, (r) {
        hit++;
        return normal(r);
      });
      await t.pumpAndSettle();
      await cari(t, 'zzz');
      expect(find.text('Doa yang dicari tidak ditemukan.'), findsOneWidget);
      await ketuk(t, 'Tampilkan semua');
      await cari(t, 'pagi');
      await t.tap(find.byTooltip('Muat Ulang Data'));
      await t.pumpAndSettle();
      expect(hit, 2);
      expect(find.text('Contoh Malam'), findsNothing);
      await t.drag(find.byType(CustomScrollView), const Offset(0, 450));
      await t.pumpAndSettle();
      expect(hit, 3);
      expect(find.text('Contoh Pagi'), findsOneWidget);
    },
  );

  testWidgets(
    'W03 Kategori menunggu, sukses, cari grup, cari tag, detail dan tiga kali kembali',
    (t) async {
      final tunggu = Completer<http.Response>();
      final urls = <Uri>[];
      await buka(t, (r) {
        urls.add(r.url);
        return r.url == DoaApi.urlHarian ? normal(r) : tunggu.future;
      });
      await t.pumpAndSettle();
      await t.tap(find.text('Jelajahi Kategori'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('Memuat bacaan...'), findsOneWidget);
      tunggu.complete(balasan(kategori));
      await t.pumpAndSettle();
      expect(find.text('2 kategori · 3 bacaan'), findsOneWidget);
      await cari(t, 'JALAN');
      expect(find.text('1 kategori · 2 bacaan'), findsOneWidget);
      await ketuk(t, 'Perjalanan');
      expect(find.text('Contoh Pulang'), findsOneWidget);
      expect(find.text('Contoh Tidur'), findsNothing);
      await cari(t, 'kendaraan');
      expect(find.text('Contoh Pulang'), findsNothing);
      await ketuk(t, 'Contoh Naik');
      expect(find.text('Latin C'), findsOneWidget);
      expect(find.text('Catatan C'), findsOneWidget);
      await kembali(t);
      expect(find.text('kendaraan'), findsOneWidget);
      await kembali(t);
      expect(find.text('JALAN'), findsOneWidget);
      await kembali(t);
      expect(find.text('Kumpulan Doa Harian'), findsOneWidget);
      expect(urls, [DoaApi.urlHarian, DoaApi.urlKategori]);
    },
  );

  testWidgets('W04 HTTP 503 di kategori, coba lagi sukses', (t) async {
    var hit = 0;
    await buka(t, (r) async {
      if (r.url == DoaApi.urlHarian) return balasan(harian);
      if (++hit == 1) return http.Response('err', 503);
      return balasan(kategori);
    });
    await t.pumpAndSettle();
    await ketuk(t, 'Jelajahi Kategori');
    expect(find.textContaining('HTTP 503'), findsOneWidget);
    await ketuk(t, 'Coba Lagi');
    expect(find.text('Perjalanan'), findsOneWidget);
    expect(hit, 2);
  });

  testWidgets(
    'W05 Gangguan Home tidak mengunci kategori dan Home dapat pulih',
    (t) async {
      var hit = 0;
      await buka(t, (r) async {
        if (r.url == DoaApi.urlHarian && ++hit == 1) {
          throw http.ClientException('offline');
        }
        return normal(r);
      });
      await t.pumpAndSettle();
      expect(find.textContaining('koneksi internet'), findsOneWidget);
      await ketuk(t, 'Jelajahi Kategori');
      expect(find.text('Perjalanan'), findsOneWidget);
      await kembali(t);
      await ketuk(t, 'Coba Lagi');
      expect(find.text('Contoh Pagi'), findsOneWidget);
    },
  );

  testWidgets('W06 Data kosong, JSON rusak dan pemulihan pada kategori', (
    t,
  ) async {
    var hit = 0;
    await buka(t, (r) async {
      if (r.url == DoaApi.urlHarian) return balasan(harian);
      return switch (++hit) {
        1 => balasan({'status': 'success', 'data': []}),
        2 => http.Response('rusak', 200),
        _ => balasan(kategori),
      };
    });
    await t.pumpAndSettle();
    await ketuk(t, 'Jelajahi Kategori');
    expect(find.text('Belum ada bacaan dari sumber ini.'), findsOneWidget);
    await ketuk(t, 'Muat ulang');
    expect(find.textContaining('Format data'), findsOneWidget);
    await ketuk(t, 'Coba Lagi');
    expect(find.text('Perjalanan'), findsOneWidget);
  });

  testWidgets(
    'W07 Lebar 320, pencarian kosong dan bacaan tanpa Latin atau terjemahan',
    (t) async {
      await buka(t, normal, lebar: 320);
      await t.pumpAndSettle();
      await ketuk(t, 'Jelajahi Kategori');
      await cari(t, 'xxx');
      expect(find.text('Kategori tidak ditemukan.'), findsOneWidget);
      await ketuk(t, 'Semua kategori');
      await ketuk(t, 'Tidur');
      await cari(t, 'zzz');
      await ketuk(t, 'Tampilkan semua');
      await ketuk(t, 'Contoh Tidur');
      expect(find.text('Transliterasi belum tersedia.'), findsOneWidget);
      expect(find.text('Terjemahan belum tersedia.'), findsOneWidget);
      expect(find.text('نَصٌّ'), findsOneWidget);
      expect(find.text('Keterangan dan rujukan'), findsNothing);
    },
  );

  testWidgets(
    'W08 Ketukan berulang tidak menggandakan permintaan yang masih aktif',
    (t) async {
      final tunggu = Completer<http.Response>();
      var hit = 0;
      await buka(t, (r) {
        hit++;
        return tunggu.future;
      });
      for (var i = 0; i < 3; i++) {
        await t.tap(find.byTooltip('Muat Ulang Data'));
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(hit, 1);
      tunggu.complete(balasan(harian));
      await t.pumpAndSettle();
      expect(find.text('Contoh Pagi'), findsOneWidget);
    },
  );
}
