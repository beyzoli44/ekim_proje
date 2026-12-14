/// API sorguları ve kullanıcı arayüzü için yerel tarih/saat biçimleyicileri.
class TarihBicimleyici {
  TarihBicimleyici._();

  static String _ikiHane(int deger) => deger.toString().padLeft(2, '0');

  /// `GET /api/makineler/{id}/slotlar?tarih=YYYY-MM-DD` için tarih biçimi.
  static String apiTarihi(DateTime tarih) {
    return '${tarih.year}-${_ikiHane(tarih.month)}-${_ikiHane(tarih.day)}';
  }

  /// Ekranda okunabilir gün biçimi (`GG.AA.YYYY`).
  static String ekranTarihi(DateTime tarih) {
    final yerel = tarih.toLocal();
    return '${_ikiHane(yerel.day)}.${_ikiHane(yerel.month)}.${yerel.year}';
  }

  /// Bugün / Yarın etiketi eklenmiş gün biçimi.
  static String etiketliTarih(DateTime tarih) {
    final bugun = gunBaslangici(DateTime.now());
    final secili = gunBaslangici(tarih);
    final fark = secili.difference(bugun).inDays;
    final metin = ekranTarihi(secili);
    if (fark == 0) {
      return '$metin (Bugün)';
    }
    if (fark == 1) {
      return '$metin (Yarın)';
    }
    return metin;
  }

  /// Yerel saat aralığı (`SS:dd–SS:dd`).
  static String saatAraligi(DateTime baslangic, DateTime bitis) {
    final b = baslangic.toLocal();
    final s = bitis.toLocal();
    return '${_ikiHane(b.hour)}:${_ikiHane(b.minute)}–'
        '${_ikiHane(s.hour)}:${_ikiHane(s.minute)}';
  }

  /// Yerel tarih ve saat aralığı (`GG.AA.YYYY • SS:dd–SS:dd`).
  static String tarihSaatAraligi(DateTime baslangic, DateTime bitis) {
    return '${ekranTarihi(baslangic)} • ${saatAraligi(baslangic, bitis)}';
  }

  /// Yerel tarih ve saat (`GG.AA.YYYY • SS:dd`).
  static String tarihSaat(DateTime zaman) {
    final yerel = zaman.toLocal();
    return '${ekranTarihi(yerel)} • '
        '${_ikiHane(yerel.hour)}:${_ikiHane(yerel.minute)}';
  }

  /// Tarihin saat bilgisini sıfırlar.
  static DateTime gunBaslangici(DateTime tarih) {
    return DateTime(tarih.year, tarih.month, tarih.day);
  }

  /// Demo verisiyle uyumlu varsayılan tarih: yarın.
  static DateTime yarin() {
    final simdi = DateTime.now();
    return DateTime(simdi.year, simdi.month, simdi.day + 1);
  }
}
