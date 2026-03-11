class KategoriDto {
  final int id;
  final String ad;
  final String? aciklama;

  KategoriDto({required this.id, required this.ad, this.aciklama});

  factory KategoriDto.fromJson(Map<String, dynamic> json) {
    return KategoriDto(
      id: json['id'],
      ad: json['ad'],
      aciklama: json['aciklama'],
    );
  }
}
