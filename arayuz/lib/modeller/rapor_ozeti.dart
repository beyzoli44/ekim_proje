class MakineRezervasyonSayisi {
  final int makineId;
  final int aktifRezervasyonSayisi;

  const MakineRezervasyonSayisi({
    required this.makineId,
    required this.aktifRezervasyonSayisi,
  });

  factory MakineRezervasyonSayisi.fromJson(Map<String, dynamic> json) {
    return MakineRezervasyonSayisi(
      makineId: (json['makineId'] as num).toInt(),
      aktifRezervasyonSayisi: (json['aktifRezervasyonSayisi'] as num).toInt(),
    );
  }
}

class RaporOzeti {
  final List<MakineRezervasyonSayisi> makineRezervasyonSayilari;
  final int acikArizaSayisi;
  final int toplamCezaSayisi;

  const RaporOzeti({
    required this.makineRezervasyonSayilari,
    required this.acikArizaSayisi,
    required this.toplamCezaSayisi,
  });

  factory RaporOzeti.fromJson(Map<String, dynamic> json) {
    final hamListe = json['makineRezervasyonSayilari'] as List<dynamic>? ?? [];
    return RaporOzeti(
      makineRezervasyonSayilari: hamListe
          .map(
            (item) => MakineRezervasyonSayisi.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      acikArizaSayisi: (json['acikArizaSayisi'] as num).toInt(),
      toplamCezaSayisi: (json['toplamCezaSayisi'] as num).toInt(),
    );
  }
}
