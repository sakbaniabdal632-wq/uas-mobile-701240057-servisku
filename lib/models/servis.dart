class Servis {
  final int? id;
  final String namaKendaraan;
  final String jenisServis;
  final String tanggal;
  final int biaya;
  final String bengkel;
  final String catatan;

  Servis({
    this.id,
    required this.namaKendaraan,
    required this.jenisServis,
    required this.tanggal,
    required this.biaya,
    required this.bengkel,
    required this.catatan,
  });

  factory Servis.fromMap(Map<String, dynamic> map) {
    return Servis(
      id: map['id'] as int?,
      namaKendaraan: map['namaKendaraan'] ?? '',
      jenisServis: map['jenisServis'] ?? '',
      tanggal: map['tanggal'] ?? '',
      biaya: map['biaya'] ?? 0,
      bengkel: map['bengkel'] ?? '',
      catatan: map['catatan'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'namaKendaraan': namaKendaraan,
      'jenisServis': jenisServis,
      'tanggal': tanggal,
      'biaya': biaya,
      'bengkel': bengkel,
      'catatan': catatan,
    };
  }
}
