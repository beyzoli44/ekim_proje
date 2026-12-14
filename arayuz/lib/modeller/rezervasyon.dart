class Rezervasyon {
  final int id;
  final int slotId;
  final int makineId;
  final DateTime baslangic;
  final DateTime bitis;
  final String durum;

  const Rezervasyon({
    required this.id,
    required this.slotId,
    required this.makineId,
    required this.baslangic,
    required this.bitis,
    required this.durum,
  });

  bool get aktifMi => durum == 'AKTIF';

  String get durumEtiketi {
    switch (durum) {
      case 'AKTIF':
        return 'Aktif';
      case 'IPTAL':
        return 'İptal';
      default:
        return durum;
    }
  }

  factory Rezervasyon.fromJson(Map<String, dynamic> json) {
    return Rezervasyon(
      id: (json['id'] as num).toInt(),
      slotId: (json['slotId'] as num).toInt(),
      makineId: (json['makineId'] as num).toInt(),
      baslangic: DateTime.parse(json['baslangic'] as String).toLocal(),
      bitis: DateTime.parse(json['bitis'] as String).toLocal(),
      durum: json['durum'] as String,
    );
  }
}
