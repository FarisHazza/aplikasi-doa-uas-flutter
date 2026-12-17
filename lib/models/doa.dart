// Kedua API memiliki skema berbeda. Halaman detail cukup menerima satu Doa.
class Doa {
  const Doa({
    required this.id,
    required this.judul,
    required this.ayat,
    required this.latin,
    required this.arti,
    this.grup,
    this.tentang = '',
    this.tag = const [],
  });

  final String id, judul, ayat, latin, arti, tentang;
  final String? grup;
  final List<String> tag;

  factory Doa.fromJson(Map<String, dynamic> json) => Doa(
    id: _id(json),
    judul: _wajib(json, 'doa'),
    ayat: _wajib(json, 'ayat'),
    latin: _opsional(json, 'latin'),
    arti: _opsional(json, 'artinya'),
  );

  factory Doa.dariEQuran(Map<String, dynamic> json) {
    final tags = json['tag'];
    if (tags != null && tags is! List) {
      throw const FormatException('Format tag tidak sesuai.');
    }
    return Doa(
      id: _id(json),
      judul: _wajib(json, 'nama'),
      ayat: _wajib(json, 'ar'),
      latin: _opsional(json, 'tr'),
      arti: _opsional(json, 'idn'),
      grup: _wajib(json, 'grup'),
      tentang: _opsional(json, 'tentang'),
      tag: tags is List ? tags.whereType<String>().toList() : const [],
    );
  }

  static String _id(Map<String, dynamic> json) {
    final value = json['id'];
    if (value is int) return value.toString();
    return _wajib(json, 'id');
  }

  static String _wajib(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Kolom $key tidak tersedia.');
    }
    return value.trim();
  }

  static String _opsional(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is String ? value.trim() : '';
  }

  bool cocok(String kueri) {
    final q = kueri.toLowerCase().trim();
    return q.isEmpty ||
        judul.toLowerCase().contains(q) ||
        arti.toLowerCase().contains(q) ||
        tag.any((t) => t.toLowerCase().contains(q));
  }
}

class KategoriDoa {
  const KategoriDoa(this.nama, this.bacaan);
  final String nama;
  final List<Doa> bacaan;

  // Jumlah dan nama kategori selalu berasal dari respons terkini.
  static List<KategoriDoa> kelompokkan(List<Doa> daftar) {
    final kelompok = <String, List<Doa>>{};
    for (final doa in daftar) {
      final nama = doa.grup;
      if (nama != null) (kelompok[nama] ??= []).add(doa);
    }
    // Ikuti urutan pertama setiap grup dari penyedia.
    return [for (final e in kelompok.entries) KategoriDoa(e.key, e.value)];
  }
}
