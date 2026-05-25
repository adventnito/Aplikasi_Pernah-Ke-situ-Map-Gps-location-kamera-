class Wisata {
  final int? id;
  final String nama;
  final String deskripsi;
  final double rating;
  final double latitude;
  final double longitude;
  final String tanggalKunjungan;
  final String? fotoPath;

  Wisata({
    this.id,
    required this.nama,
    required this.deskripsi,
    required this.rating,
    required this.latitude,
    required this.longitude,
    required this.tanggalKunjungan,
    this.fotoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'deskripsi': deskripsi,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
      'tanggalKunjungan': tanggalKunjungan,
      'fotoPath': fotoPath,
    };
  }

  factory Wisata.fromMap(Map<String, dynamic> map) {
    return Wisata(
      id: map['id'],
      nama: map['nama'],
      deskripsi: map['deskripsi'],
      rating: map['rating'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      tanggalKunjungan: map['tanggalKunjungan'],
      fotoPath: map['fotoPath'],
    );
  }

  Wisata copyWith({
    int? id,
    String? nama,
    String? deskripsi,
    double? rating,
    double? latitude,
    double? longitude,
    String? tanggalKunjungan,
    String? fotoPath,
  }) {
    return Wisata(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      deskripsi: deskripsi ?? this.deskripsi,
      rating: rating ?? this.rating,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tanggalKunjungan: tanggalKunjungan ?? this.tanggalKunjungan,
      fotoPath: fotoPath ?? this.fotoPath,
    );
  }
}