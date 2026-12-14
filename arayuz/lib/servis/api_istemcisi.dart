import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modeller/ariza_kaydi.dart';
import '../modeller/bekleme_kaydi.dart';
import '../modeller/bildirim.dart';
import '../modeller/makine.dart';
import '../modeller/oturum_bilgisi.dart';
import '../modeller/rapor_ozeti.dart';
import '../modeller/rezervasyon.dart';
import '../modeller/slot.dart';
import '../ortak/tarih_bicimleyici.dart';
import '../yapilandirma/uygulama_yapilandirmasi.dart';
import 'api_hatasi.dart';

/// Spring Boot backend uç noktalarıyla haberleşen istemci.
///
/// Giriş sonrası alınan Bearer token'ı saklar ve tüm kimlik doğrulamalı
/// isteklerin `Authorization` başlığına ekler.
class ApiIstemcisi {
  final http.Client _http;
  String _tabanAdres;
  OturumBilgisi? _oturum;
  final Map<int, String> _makineAdlari = {};
  List<Makine> _sonMakineler = const [];

  ApiIstemcisi({
    http.Client? httpIstemcisi,
    String? tabanAdres,
  })  : _http = httpIstemcisi ?? http.Client(),
        _tabanAdres = UygulamaYapilandirmasi.adresiTemizle(
          tabanAdres ?? UygulamaYapilandirmasi.varsayilanApiTabanAdresi,
        );

  String get tabanAdres => _tabanAdres;

  OturumBilgisi? get oturum => _oturum;

  bool get girisYapildiMi => _oturum != null;

  List<Makine> get sonMakineler => List.unmodifiable(_sonMakineler);

  void tabanAdresiGuncelle(String yeniAdres) {
    final temiz = UygulamaYapilandirmasi.adresiTemizle(yeniAdres);
    if (temiz.isNotEmpty) {
      _tabanAdres = temiz;
    }
  }

  String makineAdiGetir(int makineId) {
    final ad = _makineAdlari[makineId];
    if (ad != null && ad.isNotEmpty) {
      return '$ad (Makine #$makineId)';
    }
    return 'Makine #$makineId';
  }

  void cikisYap() {
    _oturum = null;
    _makineAdlari.clear();
    _sonMakineler = const [];
  }

  void kapat() {
    _http.close();
  }

  /// `POST /api/oturum`
  Future<OturumBilgisi> girisYap({
    required String eposta,
    required String sifre,
  }) async {
    final temizEposta = eposta.trim();
    final cevap = await _istekGonder(
      () => _http.post(
        _uri('/api/oturum'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'eposta': temizEposta,
          'sifre': sifre,
        }),
      ),
    );

    if (cevap.statusCode == 200) {
      final veri = _jsonNesneOku(cevap);
      final bilgi = OturumBilgisi.fromJson(veri, eposta: temizEposta);
      _oturum = bilgi;
      _makineAdlari.clear();
      _sonMakineler = const [];
      return bilgi;
    }

    if (cevap.statusCode == 401) {
      throw const ApiHatasi(
        mesaj: 'E-posta veya şifre hatalı.',
        durumKodu: 401,
      );
    }

    if (cevap.statusCode == 400) {
      throw const ApiHatasi(
        mesaj: 'Lütfen geçerli bir e-posta ve şifre girin.',
        durumKodu: 400,
      );
    }

    throw ApiHatasi(
      mesaj: 'Giriş sırasında sunucu hatası oluştu (HTTP ${cevap.statusCode}).',
      durumKodu: cevap.statusCode,
    );
  }

  /// `GET /api/makineler?camasirhaneId={camasirhaneId}`
  Future<List<Makine>> makineleriGetir(int camasirhaneId) async {
    final cevap = await _istekGonder(
      () => _http.get(
        _uri('/api/makineler', {'camasirhaneId': '$camasirhaneId'}),
        headers: _basliklar(),
      ),
    );

    if (cevap.statusCode == 200) {
      final liste = _jsonListeOku(cevap);
      final makineler = liste
          .map((item) => Makine.fromJson(item as Map<String, dynamic>))
          .toList();
      _sonMakineler = makineler;
      for (final makine in makineler) {
        _makineAdlari[makine.id] = makine.ad;
      }
      return makineler;
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Makine listesi yüklenemedi.',
    );
  }

  /// `GET /api/makineler/{makineId}/slotlar?tarih=YYYY-MM-DD`
  Future<List<BosSlot>> bosSlotlariGetir({
    required int makineId,
    required DateTime tarih,
  }) async {
    final tarihParametresi = TarihBicimleyici.apiTarihi(tarih);
    final cevap = await _istekGonder(
      () => _http.get(
        _uri('/api/makineler/$makineId/slotlar', {'tarih': tarihParametresi}),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 200) {
      final liste = _jsonListeOku(cevap);
      return liste
          .map((item) => BosSlot.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Boş saatleri görüntülemek için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    if (cevap.statusCode == 404) {
      throw const ApiHatasi(
        mesaj: 'Seçilen makine bulunamadı.',
        durumKodu: 404,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Boş saatler yüklenemedi.',
    );
  }

  /// `POST /api/rezervasyonlar`
  Future<Rezervasyon> rezervasyonOlustur(int slotId) async {
    final cevap = await _istekGonder(
      () => _http.post(
        _uri('/api/rezervasyonlar'),
        headers: _basliklar(oturumZorunlu: true, jsonGonder: true),
        body: jsonEncode({'slotId': slotId}),
      ),
    );

    if (cevap.statusCode == 201) {
      final veri = _jsonNesneOku(cevap);
      return Rezervasyon.fromJson(veri);
    }

    if (cevap.statusCode == 409) {
      final kod = _hataKoduOku(cevap);
      if (kod == 'SLOT_DOLU') {
        throw const ApiHatasi(
          mesaj: 'Bu saat dolu',
          durumKodu: 409,
          kod: 'SLOT_DOLU',
        );
      }
      if (kod == 'MAKINE_ARIZALI') {
        throw const ApiHatasi(
          mesaj: 'Makine şu anda kullanılamıyor',
          durumKodu: 409,
          kod: 'MAKINE_ARIZALI',
        );
      }
      throw ApiHatasi(
        mesaj: 'Seçilen saat için rezervasyon yapılamadı.',
        durumKodu: 409,
        kod: kod,
      );
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Rezervasyon oluşturmak için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    if (cevap.statusCode == 404) {
      throw const ApiHatasi(
        mesaj: 'Seçilen zaman dilimi bulunamadı.',
        durumKodu: 404,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Rezervasyon oluşturulamadı.',
    );
  }

  /// `GET /api/rezervasyonlarim`
  Future<List<Rezervasyon>> rezervasyonlarimiGetir() async {
    final cevap = await _istekGonder(
      () => _http.get(
        _uri('/api/rezervasyonlarim'),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 200) {
      final liste = _jsonListeOku(cevap);
      return liste
          .map((item) => Rezervasyon.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Rezervasyonları görüntülemek için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Rezervasyonlar yüklenemedi.',
    );
  }

  /// `DELETE /api/rezervasyonlar/{id}`
  Future<void> rezervasyonIptalEt(int rezervasyonId) async {
    final cevap = await _istekGonder(
      () => _http.delete(
        _uri('/api/rezervasyonlar/$rezervasyonId'),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 204) {
      return;
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Bu rezervasyonu iptal etme yetkiniz yok.',
        durumKodu: 403,
      );
    }

    if (cevap.statusCode == 404) {
      throw const ApiHatasi(
        mesaj: 'İptal edilecek rezervasyon bulunamadı.',
        durumKodu: 404,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Rezervasyon iptal edilemedi.',
    );
  }

  /// `POST /api/kuyruk`
  Future<BeklemeKaydi> kuyrugaKatil(int slotId) async {
    final cevap = await _istekGonder(
      () => _http.post(
        _uri('/api/kuyruk'),
        headers: _basliklar(oturumZorunlu: true, jsonGonder: true),
        body: jsonEncode({'slotId': slotId}),
      ),
    );

    if (cevap.statusCode == 201) {
      final veri = _jsonNesneOku(cevap);
      return BeklemeKaydi.fromJson(veri);
    }

    if (cevap.statusCode == 409) {
      final kod = _hataKoduOku(cevap);
      if (kod == 'ZATEN_KUYRUKTA') {
        throw const ApiHatasi(
          mesaj: 'Bu saat için zaten kuyruktasınız.',
          durumKodu: 409,
          kod: 'ZATEN_KUYRUKTA',
        );
      }
      throw ApiHatasi(
        mesaj: 'Kuyruğa katılma işlemi çakışma nedeniyle tamamlanamadı.',
        durumKodu: 409,
        kod: kod,
      );
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Kuyruğa katılmak için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    if (cevap.statusCode == 404) {
      throw const ApiHatasi(
        mesaj: 'Seçilen zaman dilimi bulunamadı.',
        durumKodu: 404,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Kuyruğa katılınamadı.',
    );
  }

  /// `GET /api/kuyrugum`
  Future<List<BeklemeKaydi>> kuyrugumuGetir() async {
    final cevap = await _istekGonder(
      () => _http.get(
        _uri('/api/kuyrugum'),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 200) {
      final liste = _jsonListeOku(cevap);
      return liste
          .map((item) => BeklemeKaydi.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Kuyruk kayıtlarını görüntülemek için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Kuyruk kayıtları yüklenemedi.',
    );
  }

  /// `DELETE /api/kuyruk/{id}`
  Future<void> kuyruktanAyril(int kayitId) async {
    final cevap = await _istekGonder(
      () => _http.delete(
        _uri('/api/kuyruk/$kayitId'),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 204) {
      return;
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Bu kuyruk kaydından ayrılma yetkiniz yok.',
        durumKodu: 403,
      );
    }

    if (cevap.statusCode == 404) {
      throw const ApiHatasi(
        mesaj: 'Kuyruk kaydı bulunamadı.',
        durumKodu: 404,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Kuyruktan ayrılma işlemi tamamlanamadı.',
    );
  }

  /// `GET /api/bildirimlerim`
  Future<List<Bildirim>> bildirimlerimiGetir() async {
    final cevap = await _istekGonder(
      () => _http.get(
        _uri('/api/bildirimlerim'),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 200) {
      final liste = _jsonListeOku(cevap);
      return liste
          .map((item) => Bildirim.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Bildirimleri görüntülemek için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Bildirimler yüklenemedi.',
    );
  }

  /// `POST /api/arizalar`
  Future<ArizaKaydi> arizaBildir({
    required int makineId,
    required String aciklama,
  }) async {
    final cevap = await _istekGonder(
      () => _http.post(
        _uri('/api/arizalar'),
        headers: _basliklar(oturumZorunlu: true, jsonGonder: true),
        body: jsonEncode({
          'makineId': makineId,
          'aciklama': aciklama.trim(),
        }),
      ),
    );

    if (cevap.statusCode == 201) {
      final veri = _jsonNesneOku(cevap);
      return ArizaKaydi.fromJson(veri);
    }

    if (cevap.statusCode == 400) {
      throw const ApiHatasi(
        mesaj: 'Lütfen geçerli bir arıza açıklaması girin.',
        durumKodu: 400,
      );
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Arıza bildirmek için öğrenci oturumu gereklidir.',
        durumKodu: 403,
      );
    }

    if (cevap.statusCode == 404) {
      throw const ApiHatasi(
        mesaj: 'Seçilen makine bulunamadı.',
        durumKodu: 404,
      );
    }

    if (cevap.statusCode == 409) {
      throw const ApiHatasi(
        mesaj: 'Bu makine için şu anda arıza bildirilemiyor.',
        durumKodu: 409,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Arıza bildirilemedi.',
    );
  }

  /// `GET /api/raporlar/ozet`
  Future<RaporOzeti> yoneticiRaporuGetir() async {
    final cevap = await _istekGonder(
      () => _http.get(
        _uri('/api/raporlar/ozet'),
        headers: _basliklar(oturumZorunlu: true),
      ),
    );

    if (cevap.statusCode == 200) {
      final veri = _jsonNesneOku(cevap);
      return RaporOzeti.fromJson(veri);
    }

    if (cevap.statusCode == 403) {
      throw const ApiHatasi(
        mesaj: 'Yönetici raporunu görüntüleme yetkiniz yok.',
        durumKodu: 403,
      );
    }

    _oturumVeyaGenelHataFirlat(
      cevap,
      varsayilanMesaj: 'Yönetici raporu yüklenemedi.',
    );
  }

  Uri _uri(String yol, [Map<String, String>? sorguParametreleri]) {
    final parsed = Uri.tryParse('$_tabanAdres$yol');
    if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) {
      throw ApiHatasi(
        mesaj: 'Geçersiz sunucu adresi: $_tabanAdres',
        baglantiHatasiMi: true,
      );
    }
    if (sorguParametreleri == null || sorguParametreleri.isEmpty) {
      return parsed;
    }
    return parsed.replace(queryParameters: sorguParametreleri);
  }

  Map<String, String> _basliklar({
    bool oturumZorunlu = false,
    bool jsonGonder = false,
  }) {
    final token = _oturum?.token;
    if (oturumZorunlu && (token == null || token.isEmpty)) {
      throw const ApiHatasi(
        mesaj: 'Oturum bilgisi bulunamadı. Lütfen tekrar giriş yapın.',
        durumKodu: 401,
        oturumSuresiDolduMu: true,
      );
    }

    return {
      'Accept': 'application/json',
      if (jsonGonder) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _istekGonder(
    Future<http.Response> Function() cagri,
  ) async {
    try {
      return await cagri().timeout(UygulamaYapilandirmasi.istekZamanAsimi);
    } on ApiHatasi {
      rethrow;
    } on TimeoutException {
      throw const ApiHatasi(
        mesaj: 'Sunucu yanıt vermedi. Bağlantınızı kontrol edip tekrar deneyin.',
        baglantiHatasiMi: true,
      );
    } on http.ClientException {
      throw const ApiHatasi(
        mesaj:
            'Sunucuya bağlanılamadı. Sunucu adresini ve ağ bağlantınızı kontrol edin.',
        baglantiHatasiMi: true,
      );
    } on FormatException {
      throw const ApiHatasi(
        mesaj: 'Sunucudan beklenmeyen bir yanıt alındı.',
      );
    } catch (_) {
      throw const ApiHatasi(
        mesaj:
            'Sunucuya bağlanılamadı. Sunucunun çalıştığından emin olun ve tekrar deneyin.',
        baglantiHatasiMi: true,
      );
    }
  }

  Never _oturumVeyaGenelHataFirlat(
    http.Response cevap, {
    required String varsayilanMesaj,
  }) {
    if (cevap.statusCode == 401) {
      _oturum = null;
      throw const ApiHatasi(
        mesaj: 'Oturum süresi doldu. Lütfen tekrar giriş yapın.',
        durumKodu: 401,
        oturumSuresiDolduMu: true,
      );
    }

    throw ApiHatasi(
      mesaj: '$varsayilanMesaj (HTTP ${cevap.statusCode}).',
      durumKodu: cevap.statusCode,
    );
  }

  Map<String, dynamic> _jsonNesneOku(http.Response cevap) {
    try {
      final cozulmus = jsonDecode(utf8.decode(cevap.bodyBytes));
      if (cozulmus is Map<String, dynamic>) {
        return cozulmus;
      }
    } catch (_) {
      // Aşağıda tek tip hata üretilir.
    }
    throw const ApiHatasi(mesaj: 'Sunucu yanıtı okunamadı.');
  }

  List<dynamic> _jsonListeOku(http.Response cevap) {
    try {
      final cozulmus = jsonDecode(utf8.decode(cevap.bodyBytes));
      if (cozulmus is List<dynamic>) {
        return cozulmus;
      }
    } catch (_) {
      // Aşağıda tek tip hata üretilir.
    }
    throw const ApiHatasi(mesaj: 'Sunucu liste yanıtı okunamadı.');
  }

  String? _hataKoduOku(http.Response cevap) {
    try {
      final cozulmus = jsonDecode(utf8.decode(cevap.bodyBytes));
      if (cozulmus is Map<String, dynamic> && cozulmus['kod'] is String) {
        return cozulmus['kod'] as String;
      }
    } catch (_) {
      // Gövde JSON değilse null döner.
    }
    return null;
  }
}
