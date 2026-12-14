class OturumBilgisi {
  final String token;
  final int kullaniciId;
  final String rol;
  final int? camasirhaneId;
  final String eposta;

  const OturumBilgisi({
    required this.token,
    required this.kullaniciId,
    required this.rol,
    required this.camasirhaneId,
    required this.eposta,
  });

  bool get ogrenciMi => rol == 'OGRENCI';

  bool get yoneticiMi => rol == 'YONETICI';

  bool get gorevliMi => rol == 'GOREVLI';

  factory OturumBilgisi.fromJson(
    Map<String, dynamic> json, {
    required String eposta,
  }) {
    final camasirhaneDegeri = json['camasirhaneId'];
    return OturumBilgisi(
      token: json['token'] as String,
      kullaniciId: (json['kullaniciId'] as num).toInt(),
      rol: json['rol'] as String,
      camasirhaneId:
          camasirhaneDegeri == null ? null : (camasirhaneDegeri as num).toInt(),
      eposta: eposta,
    );
  }
}
