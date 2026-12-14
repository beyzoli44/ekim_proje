class BosSlot {
  final int id;
  final DateTime baslangic;
  final DateTime bitis;

  const BosSlot({
    required this.id,
    required this.baslangic,
    required this.bitis,
  });

  factory BosSlot.fromJson(Map<String, dynamic> json) {
    return BosSlot(
      id: (json['id'] as num).toInt(),
      baslangic: DateTime.parse(json['baslangic'] as String).toLocal(),
      bitis: DateTime.parse(json['bitis'] as String).toLocal(),
    );
  }
}
