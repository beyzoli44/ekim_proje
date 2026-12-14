import 'package:material_ui/material_ui.dart';

import '../modeller/rezervasyon.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/tarih_bicimleyici.dart';
import '../oturum/giris_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

class RezervasyonlarimEkrani extends StatefulWidget {
  final ApiIstemcisi api;

  const RezervasyonlarimEkrani({super.key, required this.api});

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
        ..showSnackBar(
          SnackBar(content: Text(hata.mesaj)),
        );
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
        builder: (_) => GirisEkrani(
          api: widget.api,
          baslangicUyarisi: uyari,
        ),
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
        padding: const EdgeInsets.all(16),
        itemCount: _rezervasyonlar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final kayit = _rezervasyonlar[index];
          final tema = Theme.of(context);
          final iptalEdiliyor = _iptalEdilenId == kayit.id;
          final durumRengi =
              kayit.aktifMi ? Colors.green.shade700 : tema.colorScheme.outline;

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.api.makineAdiGetir(kayit.makineId),
                          style: tema.textTheme.titleMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: durumRengi.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          kayit.durumEtiketi,
                          style: TextStyle(
                            color: durumRengi,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    TarihBicimleyici.tarihSaatAraligi(
                      kayit.baslangic,
                      kayit.bitis,
                    ),
                    style: tema.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Slot #${kayit.slotId} • Rezervasyon #${kayit.id}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (kayit.aktifMi) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: tema.colorScheme.error,
                        ),
                        onPressed: _iptalEdilenId != null
                            ? null
                            : () => _iptalOnaylaVeCalistir(kayit),
                        icon: iptalEdiliyor
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text('İptal Et'),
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
        title: const Text('Rezervasyonlarım'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _rezervasyonlariYukle,
          ),
        ],
      ),
      body: _icerikOlustur(context),
    );
  }
}
