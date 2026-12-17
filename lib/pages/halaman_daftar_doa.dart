import 'package:flutter/material.dart';

import '../services/doa_api.dart';
import '../tema.dart';
import '../widgets/komponen.dart';
import '../widgets/koleksi_daring.dart';
import 'halaman_kategori.dart';

class HalamanDaftarDoa extends StatelessWidget {
  const HalamanDaftarDoa({super.key, required this.api});
  final DoaApi api;

  @override
  Widget build(BuildContext context) {
    return KoleksiDaring(
      judul: 'Kumpulan Doa Harian',
      petunjuk: 'Cari judul doa atau terjemahan...',
      ambil: api.harian,
      // Navigasi tetap aktif jika server doa harian tidak dapat dijangkau.
      pintasan: Material(
        color: const Color(0xFFDDF2EC),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            FocusScope.of(context).unfocus();
            Navigator.pushNamed(context, HalamanKategori.rute);
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.grid_view_rounded, size: 21),
                ),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jelajahi Kategori',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: hijau,
                        ),
                      ),
                      Text(
                        'Temukan doa sesuai situasi',
                        style: TextStyle(fontSize: 13, color: tinta),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: hijau, size: 21),
              ],
            ),
          ),
        ),
      ),
      tampilkan: (context, daftar, kueri, hapus) =>
          DaftarBacaan(daftar: daftar, kueri: kueri, hapus: hapus),
    );
  }
}
