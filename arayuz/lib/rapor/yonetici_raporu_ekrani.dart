import 'package:material_ui/material_ui.dart';

import '../modeller/rapor_ozeti.dart';
import '../ortak/arayuz_parcalari.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/uygulama_temasi.dart';
import '../oturum/giris_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

class YoneticiRaporuEkrani extends StatefulWidget {
  final ApiIstemcisi api;

  const YoneticiRaporuEkrani({super.key, required this.api});

  @override
  State<YoneticiRaporuEkrani> createState() => _YoneticiRaporuEkraniState();
}

class _YoneticiRaporuEkraniState extends State<YoneticiRaporuEkrani> {
  RaporOzeti? _ozet;
  bool _yukleniyor = true;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _raporuYukle();
      }
    });
  }

  Future<void> _raporuYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
    });

    try {
      final sonuc = await widget.api.yoneticiRaporuGetir();
      if (!mounted) {
        return;
      }
      setState(() {
        _ozet = sonuc;
        _yukleniyor = false;
      });
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      if (hata.oturumSuresiDolduMu) {
        _girisEkraninaDon(hata.mesaj);
        return;
      }
      setState(() {
        _yukleniyor = false;
        _hataMesaji = hata.mesaj;
        _baglantiHatasiMi = hata.baglantiHatasiMi;
      });
    }
  }

  void _cikisYap() {
    widget.api.cikisYap();
    _girisEkraninaDon();
  }

  void _girisEkraninaDon([String? uyari]) {
    if (!mounted) {
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => GirisEkrani(api: widget.api, baslangicUyarisi: uyari),
      ),
      (_) => false,
    );
  }

  Widget _ozetKarti({
    required BuildContext context,
    required IconData ikon,
    required String baslik,
    required int deger,
    required Color renk,
  }) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IslemIkonu(ikon, renk: renk, zemin: renk.withValues(alpha: .10)),
            const SizedBox(height: 12),
            Text('$deger', style: tema.textTheme.headlineLarge),
            const SizedBox(height: 4),
            Text(
              baslik,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _icerikOlustur(BuildContext context) {
    if (_yukleniyor) {
      return const YuklemeDurumu(mesaj: 'Yönetici raporu yükleniyor...');
    }

    if (_hataMesaji != null) {
      return HataDurumu(
        mesaj: _hataMesaji!,
        baglantiHatasiMi: _baglantiHatasiMi,
        onTekrarDene: _raporuYukle,
      );
    }

    final ozet = _ozet;
    if (ozet == null) {
      return BosListeDurumu(
        ikon: Icons.bar_chart_outlined,
        baslik: 'Rapor verisi bulunamadı',
        onYenile: _raporuYukle,
      );
    }

    final tema = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _raporuYukle,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: icerikBoslugu,
        children: [
          LayoutBuilder(
            builder: (context, alan) {
              const bosluk = 12.0;
              final buyukYazi = MediaQuery.textScalerOf(context).scale(14) > 20;
              final kartGenisligi = alan.maxWidth >= 290 && !buyukYazi
                  ? (alan.maxWidth - bosluk) / 2
                  : alan.maxWidth;
              return Wrap(
                spacing: bosluk,
                runSpacing: bosluk,
                children: [
                  SizedBox(
                    width: kartGenisligi,
                    child: _ozetKarti(
                      context: context,
                      ikon: Icons.build_outlined,
                      baslik: 'Açık arıza',
                      deger: ozet.acikArizaSayisi,
                      renk: tema.colorScheme.error,
                    ),
                  ),
                  SizedBox(
                    width: kartGenisligi,
                    child: _ozetKarti(
                      context: context,
                      ikon: Icons.gavel_outlined,
                      baslik: 'Toplam ceza',
                      deger: ozet.toplamCezaSayisi,
                      renk: uyariRengi,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              'Aktif rezervasyonlar',
              style: tema.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),
          if (ozet.makineRezervasyonSayilari.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Kayıtlı makine bulunamadı.'),
              ),
            )
          else
            ...ozet.makineRezervasyonSayilari.map((kalem) {
              final aktifRenk = kalem.aktifRezervasyonSayisi > 0
                  ? tema.colorScheme.primary
                  : tema.colorScheme.outline;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: KayitSatiri(
                    ikon: Icons.local_laundry_service_outlined,
                    icerik: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.api.makineAdiGetir(kalem.makineId),
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        DurumEtiketi(
                          '${kalem.aktifRezervasyonSayisi} aktif rezervasyon',
                          renk: aktifRenk,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const UygulamaImzasi(),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _raporuYukle,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: _cikisYap,
          ),
        ],
      ),
      body: EkranAlani(
        baslik: 'Yönetici raporu',
        aciklama: widget.api.oturum?.eposta,
        icerik: _icerikOlustur(context),
      ),
    );
  }
}
