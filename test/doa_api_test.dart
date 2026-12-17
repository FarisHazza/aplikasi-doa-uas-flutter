import 'dart:async';

import 'package:aplikasi_doa_uts/models/doa.dart';
import 'package:aplikasi_doa_uts/services/doa_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'contoh_data.dart';

Matcher gagal(String pesan) => throwsA(
  isA<GagalMemuat>().having((e) => e.pesan, 'pesan', contains(pesan)),
);

void main() {
  test('A01 GET harian, JSON UTS dan teks UTF-8', () async {
    final api = DoaApi(
      client: MockClient((r) async {
        expect(r.method, 'GET');
        expect(
          r.url.toString(),
          'https://doa-doa-api-ahmadramadhan.fly.dev/api',
        );
        return balasan(harian);
      }),
    );
    final daftar = await api.harian();
    expect(daftar.first.ayat, 'نَصٌّ');
    expect(daftar.first.id, '1');
    expect(daftar.first.latin, 'Latin A');
    expect(daftar.first.cocok('  PAgI  '), isTrue);
    expect(daftar.last.cocok('kedua'), isTrue);
  });

  test('A02 EQuran.id, pengelompokan, tag dan kolom opsional', () async {
    final api = DoaApi(
      client: MockClient((r) async {
        expect(r.method, 'GET');
        expect(r.url.toString(), 'https://equran.id/api/doa');
        return balasan(kategori);
      }),
    );
    final hasil = await api.kategori();
    final grup = KategoriDoa.kelompokkan(hasil);
    expect(grup.map((g) => g.nama), ['Perjalanan', 'Tidur']);
    expect(grup.first.bacaan.map((d) => d.id), ['10', '12']);
    expect(hasil.first.cocok('KENDARAAN'), isTrue);
    expect(hasil.first.tentang, 'Catatan C');
    expect(hasil[1].arti, isEmpty);
    expect(hasil[1].latin, isEmpty);
  });

  test('A03 HTTP gagal diperiksa sebelum JSON', () async {
    final api = DoaApi(
      client: MockClient((_) async => http.Response('Tidak tersedia', 503)),
    );
    await expectLater(api.harian(), gagal('HTTP 503'));
    await expectLater(api.kategori(), gagal('HTTP 503'));
  });

  test(
    'A04 JSON rusak, status gagal, bentuk salah dan kolom wajib kosong',
    () async {
      for (final response in [
        http.Response('{', 200),
        balasan({'status': 'failed', 'data': []}),
        balasan({'status': 'success', 'data': {}}),
        balasan({
          'status': 'success',
          'data': [null],
        }),
        balasan({
          'status': 'success',
          'data': [
            {...isi.first, 'ar': ' '},
          ],
        }),
        balasan({
          'status': 'success',
          'data': [
            {...isi.first, 'tag': 123},
          ],
        }),
      ]) {
        final api = DoaApi(client: MockClient((_) async => response));
        await expectLater(api.kategori(), gagal('Format data'));
      }
      final api = DoaApi(client: MockClient((_) async => balasan(kategori)));
      await expectLater(api.harian(), gagal('Format data'));
    },
  );

  test('A05 Koneksi terputus', () async {
    final api = DoaApi(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(api.kategori(), gagal('koneksi internet'));
  });

  test('A06 Batas waktu benar-benar menghentikan penantian', () async {
    final tunggu = Completer<http.Response>();
    final api = DoaApi(
      client: MockClient((_) => tunggu.future),
      batasWaktu: const Duration(milliseconds: 15),
    );
    await expectLater(api.harian(), gagal('Waktu tunggu habis'));
    tunggu.complete(balasan(harian));
  });

  test('A07 Daftar kosong valid', () async {
    final api = DoaApi(
      client: MockClient(
        (_) async => balasan({'status': 'success', 'data': []}),
      ),
    );
    expect(await api.kategori(), isEmpty);
  });
}
