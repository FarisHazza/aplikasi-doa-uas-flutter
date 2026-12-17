import 'package:flutter/material.dart';

import '../models/doa.dart';
import '../services/doa_api.dart';
import '../tema.dart';
import '../widgets/komponen.dart';
import '../widgets/koleksi_daring.dart';
import 'halaman_isi_kategori.dart';

class HalamanKategori extends StatelessWidget {
  const HalamanKategori({super.key, required this.api});
  static const rute = '/kategori';
  final DoaApi api;

  @override
  Widget build(BuildContext context) {
    return KoleksiDaring(
      judul: 'Jelajahi Kategori',
      petunjuk: 'Cari kategori, misalnya perjalanan',
      ambil: api.kategori,
      tampilkan: (context, daftar, kueri, hapus) {
        final grup = KategoriDoa.kelompokkan(daftar);
        final q = kueri.trim().toLowerCase();
        final hasil = grup
            .where((g) => g.nama.toLowerCase().contains(q))
            .toList();
        if (hasil.isEmpty) {
          return PesanDaftar(
            'Kategori tidak ditemukan.',
            tombol: 'Semua kategori',
            aksi: hapus,
          );
        }
        final jumlah = hasil.fold<int>(
          0,
          (total, g) => total + g.bacaan.length,
        );
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 2, 4, 14),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(
                      '${hasil.length} kategori · $jumlah bacaan',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: tinta,
                      ),
                    ),
                    const Text(
                      'EQuran.id',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: hijau,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList.builder(
              itemCount: hasil.length,
              itemBuilder: (context, i) {
                final grup = hasil[i];
                final (ikon, warna) = _simbol(grup.nama.toLowerCase());
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: Colors.white,
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFDBE8E5)),
                  ),
                  child: InkWell(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          settings: const RouteSettings(
                            name: '/kategori/bacaan',
                          ),
                          builder: (_) => HalamanIsiKategori(kategori: grup),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: warna.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Icon(ikon, color: warna),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  grup.nama,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${grup.bacaan.length} bacaan',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: sekunder,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: sekunder,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Ikon hanya memperjelas kategori. Nama grup baru tetap dapat ditampilkan.
  (IconData, Color) _simbol(String nama) {
    const biru = Color(0xFF27689C);
    const ungu = Color(0xFF6B5BA6);
    const bata = Color(0xFFA14F40);
    if (nama.contains('tidur')) return (Icons.bedtime_outlined, ungu);
    if (nama.contains('mandi')) return (Icons.shower_outlined, biru);
    if (nama.contains('wudhu')) return (Icons.water_drop_outlined, hijau);
    if (nama.contains('pakaian')) return (Icons.checkroom_rounded, bata);
    if (nama.contains('lindung')) return (Icons.shield_outlined, hijau);
    if (nama.contains('alam')) return (Icons.wb_sunny_outlined, bata);
    if (nama.contains('perjalanan')) return (Icons.route_rounded, biru);
    if (nama.contains('ilmu')) return (Icons.school_outlined, biru);
    if (nama.contains('sakit')) {
      return (Icons.health_and_safety_outlined, hijau);
    }
    if (nama.contains('sedih') || nama.contains('nikah')) {
      return (Icons.favorite_outline, bata);
    }
    if (nama.contains('makan')) return (Icons.restaurant_outlined, bata);
    if (nama.contains('shalat')) return (Icons.mosque_outlined, ungu);
    if (nama.contains('anak') || nama.contains('orang tua')) {
      return (Icons.people_outline, ungu);
    }
    return (Icons.auto_stories_outlined, hijau);
  }
}
