import 'package:material_ui/material_ui.dart';

import '../modeller/rezervasyon.dart';
import '../ortak/arayuz_parcalari.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/uygulama_temasi.dart';
import '../ortak/tarih_bicimleyici.dart';
import '../oturum/giris_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

class RezervasyonlarimEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final bool? sekmeEtkin;

  const RezervasyonlarimEkrani({super.key, required this.api, this.sekmeEtkin});

  @override
  State<RezervasyonlarimEkrani> createState() => _RezervasyonlarimEkraniState();
}

class _RezervasyonlarimEkraniState extends State<RezervasyonlarimEkrani> {
  List<Rezervasyon> _rezervasyonlar = const [];
  bool _yukleniyor = true;
  int? _iptalEdilenId;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _rezervasyonlariYukle();
      }
    });
  }

  @override
  void didUpdateWidget(covariant RezervasyonlarimEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sekmeEtkin != true || oldWidget.sekmeEtkin == true) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.sekmeEtkin == true && !_yukleniyor) {
        _rezervasyonlariYukle();
      }
    });
  }

  Future<void> _rezervasyonlariYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
    });

    try {
      final liste = await widget.api.rezervasyonlarimiGetir();
      if (!mounted) {
        return;
      }
      setState(() {
        _rezervasyonlar = liste;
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

  Future<void> _iptalOnaylaVeCalistir(Rezervasyon rezervasyon) async {
    if (_iptalEdilenId != null) {
      return;
    }

    final onaylandi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Rezervasyonu İptal Et'),
          content: Text(
            '${widget.api.makineAdiGetir(rezervasyon.makineId)} için '
            '${TarihBicimleyici.tarihSaatAraligi(rezervasyon.baslangic, rezervasyon.bitis)} '
            'rezervasyonunu iptal etmek istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('İptal Et'),
            ),
          ],
        );
      },
    );

    if (onaylandi != true || !mounted) {
      return;
    }

    setState(() {
      _iptalEdilenId = rezervasyon.id;
    });

    try {
      await widget.api.rezervasyonIptalEt(rezervasyon.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _iptalEdilenId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Rezervasyon iptal edildi.')),
        );
      await _rezervasyonlariYukle();
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      if (hata.oturumSuresiDolduMu) {
        _girisEkraninaDon(hata.mesaj);
        return;
      }
      setState(() {
        _iptalEdilenId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(hata.mesaj)));
      if (hata.durumKodu == 404) {
        await _rezervasyonlariYukle();
      }
    }
  }

  void _girisEkraninaDon(String uyari) {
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

  Widget _icerikOlustur(BuildContext context) {
    if (_yukleniyor) {
      return const YuklemeDurumu(mesaj: 'Rezervasyonlar yükleniyor...');
    }

    if (_hataMesaji != null) {
      return HataDurumu(
        mesaj: _hataMesaji!,
        baglantiHatasiMi: _baglantiHatasiMi,
        onTekrarDene: _rezervasyonlariYukle,
      );
    }

    if (_rezervasyonlar.isEmpty) {
      return BosListeDurumu(
        ikon: Icons.event_note_outlined,
        baslik: 'Henüz rezervasyonunuz yok',
        aciklama: 'Makine listesinden uygun bir saat seçerek rezervasyon yapabilirsiniz.',
        onYenile: _rezervasyonlariYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _rezervasyonlariYukle,
      child: ListView.separated(
        key: const PageStorageKey('rezervasyonlar'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: icerikBoslugu,
        itemCount: _rezervasyonlar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final kayit = _rezervasyonlar[index];
          final tema = Theme.of(context);
          final iptalEdiliyor = _iptalEdilenId == kayit.id;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IslemIkonu(Icons.event_available_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.api.makineAdiGetir(kayit.makineId),
                              style: tema.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              TarihBicimleyici.tarihSaatAraligi(
                                kayit.baslangic,
                                kayit.bitis,
                              ),
                              style: tema.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Slot #${kayit.slotId} · Rezervasyon #${kayit.id}',
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 9),
                            DurumEtiketi(
                              kayit.durumEtiketi,
                              renk: kayit.aktifMi
                                  ? tema.colorScheme.primary
                                  : tema.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (kayit.aktifMi) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: tema.colorScheme.error,
                        ),
                        onPressed: _iptalEdilenId != null
                            ? null
                            : () => _iptalOnaylaVeCalistir(kayit),
                        child: iptalEdiliyor
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  semanticsLabel: 'Rezervasyon iptal ediliyor',
                                ),
                              )
                            : const Text('Rezervasyonu iptal et'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.sekmeEtkin == null,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _rezervasyonlariYukle,
          ),
        ],
      ),
      body: EkranAlani(
        baslik: 'Rezervasyonlarım',
        icerik: _icerikOlustur(context),
      ),
    );
  }
}
