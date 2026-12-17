import 'package:flutter/material.dart';

import '../models/doa.dart';
import '../tema.dart';
import '../pages/halaman_detail_doa.dart';

class KolomCari extends StatelessWidget {
  const KolomCari({
    super.key,
    required this.controller,
    required this.petunjuk,
    required this.ubah,
  });

  final TextEditingController controller;
  final String petunjuk;
  final ValueChanged<String> ubah;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: hijau,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 3, 16, 16),
        child: TextField(
          controller: controller,
          onChanged: ubah,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded, color: hijau),
            suffixIcon: controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      controller.clear();
                      ubah('');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
            hintText: petunjuk,
            hintStyle: const TextStyle(fontSize: 14, color: sekunder),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}

class PesanDaftar extends StatelessWidget {
  const PesanDaftar(
    this.pesan, {
    super.key,
    this.tombol,
    this.aksi,
    this.ikon = Icons.search_off_rounded,
  });
  final String pesan;
  final String? tombol;
  final VoidCallback? aksi;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ikon, size: 45, color: hijau),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            if (tombol != null) ...[
              const SizedBox(height: 15),
              FilledButton(onPressed: aksi, child: Text(tombol!)),
            ],
          ],
        ),
      ),
    );
  }
}

class DaftarBacaan extends StatelessWidget {
  const DaftarBacaan({
    super.key,
    required this.daftar,
    required this.kueri,
    required this.hapus,
  });
  final List<Doa> daftar;
  final String kueri;
  final VoidCallback hapus;

  @override
  Widget build(BuildContext context) {
    final hasil = daftar.where((d) => d.cocok(kueri)).toList();
    if (hasil.isEmpty) {
      return PesanDaftar(
        'Doa yang dicari tidak ditemukan.',
        tombol: 'Tampilkan semua',
        aksi: hapus,
      );
    }
    return SliverList.builder(
      itemCount: hasil.length,
      itemBuilder: (context, index) {
        final doa = hasil[index];
        return Card(
          color: Colors.white,
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          margin: const EdgeInsets.only(bottom: 12),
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
                  settings: const RouteSettings(name: '/detail'),
                  builder: (_) => HalamanDetailDoa(doa: doa),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: mint,
                        foregroundColor: hijau,
                        child: FittedBox(
                          child: Text(
                            doa.id,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          doa.judul,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: sekunder),
                    ],
                  ),
                  const Divider(height: 26, color: Color(0xFFE5EFED)),
                  Text(
                    doa.ayat,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    maxLines: doa.grup == null ? null : 3,
                    overflow: doa.grup == null
                        ? TextOverflow.clip
                        : TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'NotoNaskhArabic',
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 23,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    doa.arti.isEmpty ? 'Terjemahan belum tersedia.' : doa.arti,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: sekunder,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
