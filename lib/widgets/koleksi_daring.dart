import 'package:flutter/material.dart';

import '../models/doa.dart';
import '../services/doa_api.dart';
import 'komponen.dart';

typedef PembuatDaftar = Widget Function(
  BuildContext context,
  List<Doa> data,
  String kueri,
  VoidCallback hapus,
);

// Dipakai oleh Home dan Jelajahi Kategori. Tiap route menyimpan Future sendiri.
class KoleksiDaring extends StatefulWidget {
  const KoleksiDaring({
    super.key,
    required this.judul,
    required this.petunjuk,
    required this.ambil,
    required this.tampilkan,
    this.pintasan,
  });
  final String judul, petunjuk;
  final Future<List<Doa>> Function() ambil;
  final PembuatDaftar tampilkan;
  final Widget? pintasan;

  @override
  State<KoleksiDaring> createState() => _KoleksiDaringState();
}

class _KoleksiDaringState extends State<KoleksiDaring> {
  final _cari = TextEditingController();
  final _gulir = ScrollController();
  late Future<List<Doa>> _data;
  bool _sedangMemuat = false;

  @override
  void initState() {
    super.initState();
    _data = _muat();
  }

  Future<List<Doa>> _muat() async {
    _sedangMemuat = true;
    try {
      return await widget.ambil();
    } finally {
      _sedangMemuat = false;
    }
  }

  Future<void> _muatUlang() async {
    if (!_sedangMemuat) {
      final permintaan = _muat();
      setState(() {
        _data = permintaan;
      });
    }
    try {
      // Jika sudah memuat, tunggu permintaan yang sama.
      await _data;
    } catch (_) {
      // FutureBuilder menampilkan pesan galat pada area daftar.
    }
  }

  void _ubahKueri(String teks) {
    if (_gulir.hasClients) _gulir.jumpTo(0);
    setState(() {});
  }

  void _hapus() {
    _cari.clear();
    _ubahKueri('');
  }

  @override
  void dispose() {
    _cari.dispose();
    _gulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.pintasan == null
            ? null
            : const Icon(Icons.menu_book_rounded),
        title: Text(widget.judul),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data',
            icon: const Icon(Icons.refresh),
            onPressed: _muatUlang,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            KolomCari(
              controller: _cari,
              petunjuk: widget.petunjuk,
              ubah: _ubahKueri,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: RefreshIndicator(
                    onRefresh: _muatUlang,
                    child: CustomScrollView(
                      controller: _gulir,
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        if (widget.pintasan != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
                              child: widget.pintasan,
                            ),
                          ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                          sliver: FutureBuilder<List<Doa>>(
                            future: _data,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState !=
                                  ConnectionState.done) {
                                return const SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircularProgressIndicator(),
                                        SizedBox(height: 14),
                                        Text('Memuat bacaan...'),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              if (snapshot.hasError) {
                                final error = snapshot.error;
                                return PesanDaftar(
                                  error is GagalMemuat ? error.pesan : 'Data gagal dimuat. Periksa koneksi Anda.',
                                  ikon: Icons.cloud_off_outlined,
                                  tombol: 'Coba Lagi',
                                  aksi: _muatUlang,
                                );
                              }
                              final daftar = snapshot.data ?? const <Doa>[];
                              if (daftar.isEmpty) {
                                return PesanDaftar(
                                  'Belum ada bacaan dari sumber ini.',
                                  tombol: 'Muat ulang',
                                  aksi: _muatUlang,
                                  ikon: Icons.inbox_outlined,
                                );
                              }
                              return widget.tampilkan(
                                context,
                                daftar,
                                _cari.text,
                                _hapus,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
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
