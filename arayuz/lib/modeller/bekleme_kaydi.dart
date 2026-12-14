class BeklemeKaydi {
  final int id;
  final int slotId;
  final String durum;

  const BeklemeKaydi({
    required this.id,
    required this.slotId,
    required this.durum,
  });

  String get durumEtiketi {
    switch (durum) {
      case 'BEKLIYOR':
        return 'Bekliyor';
      case 'BILDIRILDI':
        return 'Bildirildi';
      case 'IPTAL':
        return 'İptal';
      default:
        return durum;
    }
  }

  factory BeklemeKaydi.fromJson(Map<String, dynamic> json) {
    return BeklemeKaydi(
      id: (json['id'] as num).toInt(),
      slotId: (json['slotId'] as num).toInt(),
      durum: json['durum'] as String,
    );
  }
}
