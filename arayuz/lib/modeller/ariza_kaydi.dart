class ArizaKaydi {
  final int id;
  final int makineId;
  final String aciklama;

  const ArizaKaydi({
    required this.id,
    required this.makineId,
    required this.aciklama,
  });

  factory ArizaKaydi.fromJson(Map<String, dynamic> json) {
    return ArizaKaydi(
      id: (json['id'] as num).toInt(),
      makineId: (json['makineId'] as num).toInt(),
      aciklama: json['aciklama'] as String,
    );
  }
}
