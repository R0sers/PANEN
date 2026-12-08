class Catatan {
  final String judul;
  final String kategori;
  final int nominal;
  final bool pemasukan;
  final String foto;
  final DateTime tanggal;

  Catatan({
    required this.judul,
    this.kategori = 'Operasional',
    required this.nominal,
    required this.pemasukan,
    this.foto = 'Logo PANEN',
    DateTime? tanggal,
  }) : tanggal = tanggal ?? DateTime.now();

  Catatan copyWith({
    String? judul,
    String? kategori,
    int? nominal,
    bool? pemasukan,
    String? foto,
    DateTime? tanggal,
  }) {
    return Catatan(
      judul: judul ?? this.judul,
      kategori: kategori ?? this.kategori,
      nominal: nominal ?? this.nominal,
      pemasukan: pemasukan ?? this.pemasukan,
      foto: foto ?? this.foto,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}

const List<String> kategoriCatatanList = [
  'Hasil Panen',
  'Pupuk & Bibit',
  'Pestisida',
  'Operasional',
];

const List<String> fotoCatatanList = [
  'Cabai & Sayur',
  'Padi & Palawija',
  'Pupuk & Nutrisi',
  'Alat Tani',
  'Logo PANEN',
];

String formatRupiah(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp $buf';
}
