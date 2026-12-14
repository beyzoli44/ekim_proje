class Makine {
  final int id;
  final String ad;
  final String tur;
  final String durum;

  const Makine({
    required this.id,
    required this.ad,
    required this.tur,
    required this.durum,
  });

  bool get arizaliMi => durum == 'ARIZALI';

  String get turEtiketi {
    switch (tur) {
      case 'CAMASIR':
        return 'Çamaşır Makinesi';
      case 'KURUTMA':
        return 'Kurutma Makinesi';
      default:
        return tur;
    }
  }

  String get durumEtiketi {
    switch (durum) {
      case 'BOS':
        return 'Boş';
      case 'CALISIYOR':
        return 'Çalışıyor';
      case 'ARIZALI':
        return 'Arızalı';
      default:
        return durum;
    }
  }

  factory Makine.fromJson(Map<String, dynamic> json) {
    return Makine(
      id: (json['id'] as num).toInt(),
      ad: json['ad'] as String,
      tur: json['tur'] as String,
      durum: json['durum'] as String,
    );
  }
}
