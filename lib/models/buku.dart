class Buku {
  int? id;
  String judul;
  String penulis;
  int tahunTerbit;

  Buku({
    this.id,
    required this.judul,
    required this.penulis,
    required this.tahunTerbit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'tahun_terbit': tahunTerbit,
    };
  }

  factory Buku.fromMap(Map<String, dynamic> map) {
    return Buku(
      id: map['id'],
      judul: map['judul'],
      penulis: map['penulis'],
      tahunTerbit: map['tahun_terbit'],
    );
  }
}
