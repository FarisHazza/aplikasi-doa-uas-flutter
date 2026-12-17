import 'package:flutter/material.dart';

import '../models/doa.dart';
import '../tema.dart';
import '../widgets/komponen.dart';

// Gunakan daftar yang sudah diambil. Mengetik dan membuka detail tidak memanggil API.
class HalamanIsiKategori extends StatefulWidget {
  const HalamanIsiKategori({super.key, required this.kategori});
  final KategoriDoa kategori;

  @override
  State<HalamanIsiKategori> createState() => _HalamanIsiKategoriState();
}

class _HalamanIsiKategoriState extends State<HalamanIsiKategori> {
  final _cari = TextEditingController();
  final _gulir = ScrollController();

  @override
  void dispose() {
    _cari.dispose();
    _gulir.dispose();
    super.dispose();
  }

  void _ubah(String teks) {
    if (_gulir.hasClients) _gulir.jumpTo(0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final grup = widget.kategori;
    return Scaffold(
      appBar: AppBar(title: const Text('Doa per Kategori')),
      body: SafeArea(
        child: Column(
          children: [
            KolomCari(
              controller: _cari,
              petunjuk: 'Cari doa dalam kategori ini',
              ubah: _ubah,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    controller: _gulir,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 20, 18, 13),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                grup.nama,
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${grup.bacaan.length} bacaan dalam kategori · EQuran.id',
                                style: const TextStyle(
                                  color: sekunder,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        sliver: DaftarBacaan(
                          daftar: grup.bacaan,
                          kueri: _cari.text,
                          hapus: () {
                            _cari.clear();
                            _ubah('');
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
