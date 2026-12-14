import 'package:flutter/foundation.dart';

/// Uygulamanın API sunucu adresini yapılandırmadan okur.
///
/// Çalıştırma sırasında `--dart-define=API_BASE_URL=http://10.0.2.2:8080`
/// parametresiyle sunucu adresi belirlenebilir. Değer verilmezse
/// Android emülatörü için `http://10.0.2.2:8080`, diğer platformlar için
/// `http://localhost:8080` kullanılır.
class UygulamaYapilandirmasi {
  UygulamaYapilandirmasi._();

  static const String _tanimliApiAdresi = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const Duration istekZamanAsimi = Duration(seconds: 15);

  static String get varsayilanApiTabanAdresi {
    final yapilandirilmis = adresiTemizle(_tanimliApiAdresi);
    if (yapilandirilmis.isNotEmpty) {
      return yapilandirilmis;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static String adresiTemizle(String adres) {
    var temiz = adres.trim();
    while (temiz.endsWith('/')) {
      temiz = temiz.substring(0, temiz.length - 1);
    }
    return temiz;
  }
}
