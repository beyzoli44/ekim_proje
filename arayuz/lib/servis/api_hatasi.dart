/// API çağrılarından dönen sunucu, yetki, çakışma ve bağlantı hatalarını taşır.
class ApiHatasi implements Exception {
  final String mesaj;
  final int? durumKodu;
  final String? kod;
  final bool baglantiHatasiMi;
  final bool oturumSuresiDolduMu;

  const ApiHatasi({
    required this.mesaj,
    this.durumKodu,
    this.kod,
    this.baglantiHatasiMi = false,
    this.oturumSuresiDolduMu = false,
  });

  bool get slotDoluMu => durumKodu == 409 && kod == 'SLOT_DOLU';

  bool get makineArizaliMi => durumKodu == 409 && kod == 'MAKINE_ARIZALI';

  bool get zatenKuyruktaMi => durumKodu == 409 && kod == 'ZATEN_KUYRUKTA';

  bool get cakismaMi => durumKodu == 409;

  @override
  String toString() => mesaj;
}
