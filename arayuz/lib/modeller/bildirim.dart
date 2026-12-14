class Bildirim {
  final int id;
  final int? slotId;
  final String mesaj;
  final DateTime olusturmaZamani;

  const Bildirim({
    required this.id,
    required this.slotId,
    required this.mesaj,
    required this.olusturmaZamani,
  });

  factory Bildirim.fromJson(Map<String, dynamic> json) {
    final slotDegeri = json['slotId'];
    return Bildirim(
      id: (json['id'] as num).toInt(),
      slotId: slotDegeri == null ? null : (slotDegeri as num).toInt(),
      mesaj: json['mesaj'] as String,
      olusturmaZamani:
          DateTime.parse(json['olusturmaZamani'] as String).toLocal(),
    );
  }
}
