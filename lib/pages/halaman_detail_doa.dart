import 'package:flutter/material.dart';

import '../models/doa.dart';
import '../tema.dart';

// Dipakai oleh daftar UTS dan isi kategori UAS.
class HalamanDetailDoa extends StatelessWidget {
  const HalamanDetailDoa({super.key, required this.doa});
  final Doa doa;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Doa')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: Colors.white,
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: Color(0xFFDBE8E5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (doa.grup != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            doa.grup!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: sekunder,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      Text(
                        doa.judul,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 21,
                          color: hijau,
                        ),
                      ),
                      const Divider(height: 32, color: Color(0xFFD4E6E2)),
                      Text(
                        doa.ayat,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'NotoNaskhArabic',
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 29,
                          height: 1.95,
                          color: tinta,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        doa.latin.isEmpty
                            ? 'Transliterasi belum tersedia.'
                            : doa.latin,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                          color: hijau,
                        ),
                      ),
                      const SizedBox(height: 21),
                      const Text(
                        'Artinya',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        doa.arti.isEmpty
                            ? 'Terjemahan belum tersedia.'
                            : doa.arti,
                        style: const TextStyle(fontSize: 16, height: 1.55),
                      ),
                      if (doa.tentang.isNotEmpty) ...[
                        const Divider(height: 32, color: Color(0xFFD4E6E2)),
                        const Text(
                          'Keterangan dan rujukan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          doa.tentang,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: sekunder,
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      Text(
                        doa.grup == null
                            ? 'Sumber data dari Doa Doa API'
                            : 'Sumber data dari EQuran.id',
                        style: const TextStyle(color: sekunder, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
