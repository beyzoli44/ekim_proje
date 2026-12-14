import 'package:material_ui/material_ui.dart';

import '../modeller/rapor_ozeti.dart';
import '../ortak/durum_gorunumleri.dart';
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
        builder: (_) => GirisEkrani(
          api: widget.api,
          baslangicUyarisi: uyari,
        ),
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
            Icon(ikon, color: renk, size: 28),
            const SizedBox(height: 12),
            Text(
              '$deger',
              style: tema.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: renk,
              ),
            ),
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
    final oturum = widget.api.oturum;

    return RefreshIndicator(
      onRefresh: _raporuYukle,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (oturum != null) ...[
            Text(
              '${oturum.eposta} • Yönetici',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _ozetKarti(
                  context: context,
                  ikon: Icons.report_problem_outlined,
                  baslik: 'Açık Arıza Sayısı',
                  deger: ozet.acikArizaSayisi,
                  renk: tema.colorScheme.error,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ozetKarti(
                  context: context,
                  ikon: Icons.gavel_outlined,
                  baslik: 'Toplam Ceza Sayısı',
                  deger: ozet.toplamCezaSayisi,
                  renk: Colors.orange.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Makine Başına Aktif Rezervasyonlar',
            style: tema.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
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
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.local_laundry_service),
                    ),
                    title: Text(widget.api.makineAdiGetir(kalem.makineId)),
                    subtitle: const Text('Aktif rezervasyon sayısı'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: aktifRenk.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${kalem.aktifRezervasyonSayisi}',
                        style: TextStyle(
                          color: aktifRenk,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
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
        title: const Text('Yönetici Raporu'),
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
      body: _icerikOlustur(context),
    );
  }
}
