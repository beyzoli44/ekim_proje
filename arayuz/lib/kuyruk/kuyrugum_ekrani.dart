import 'package:material_ui/material_ui.dart';

import '../modeller/bekleme_kaydi.dart';
import '../ortak/arayuz_parcalari.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/uygulama_temasi.dart';
import '../oturum/giris_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

class KuyrugumEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final bool? sekmeEtkin;

  const KuyrugumEkrani({super.key, required this.api, this.sekmeEtkin});

  @override
  State<KuyrugumEkrani> createState() => _KuyrugumEkraniState();
}

class _KuyrugumEkraniState extends State<KuyrugumEkrani> {
  List<BeklemeKaydi> _kayitlar = const [];
  bool _yukleniyor = true;
  int? _ayrilanKayitId;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _kayitlariYukle();
      }
    });
  }

  @override
  void didUpdateWidget(covariant KuyrugumEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sekmeEtkin != true || oldWidget.sekmeEtkin == true) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.sekmeEtkin == true && !_yukleniyor) {
        _kayitlariYukle();
      }
    });
  }

  Future<void> _kayitlariYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
    });

    try {
      final liste = await widget.api.kuyrugumuGetir();
      if (!mounted) {
        return;
      }
      setState(() {
        _kayitlar = liste;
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

  Future<void> _kuyruktanAyril(BeklemeKaydi kayit) async {
    if (_ayrilanKayitId != null) {
      return;
    }

    final onaylandi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Kuyruktan Ayrıl'),
          content: Text(
            'Slot #${kayit.slotId} için bekleme kuyruğundan ayrılmak istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ayrıl'),
            ),
          ],
        );
      },
    );

    if (onaylandi != true || !mounted) {
      return;
    }

    setState(() {
      _ayrilanKayitId = kayit.id;
    });

    try {
      await widget.api.kuyruktanAyril(kayit.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _ayrilanKayitId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Kuyruktan ayrıldınız.')));
      await _kayitlariYukle();
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      if (hata.oturumSuresiDolduMu) {
        _girisEkraninaDon(hata.mesaj);
        return;
      }
      setState(() {
        _ayrilanKayitId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(hata.mesaj)));
      if (hata.durumKodu == 404) {
        await _kayitlariYukle();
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
      return const YuklemeDurumu(mesaj: 'Kuyruk kayıtları yükleniyor...');
    }

    if (_hataMesaji != null) {
      return HataDurumu(
        mesaj: _hataMesaji!,
        baglantiHatasiMi: _baglantiHatasiMi,
        onTekrarDene: _kayitlariYukle,
      );
    }

    if (_kayitlar.isEmpty) {
      return BosListeDurumu(
        ikon: Icons.hourglass_empty,
        baslik: 'Aktif kuyruk kaydınız yok',
        aciklama: 'Dolu bir saate denk geldiğinizde "Kuyruğa katıl" düğmesiyle sıraya girebilirsiniz.',
        onYenile: _kayitlariYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _kayitlariYukle,
      child: ListView.separated(
        key: const PageStorageKey('kuyruk'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: icerikBoslugu,
        itemCount: _kayitlar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final kayit = _kayitlar[index];
          final tema = Theme.of(context);
          final ayriliyor = _ayrilanKayitId == kayit.id;

          return Card(
            child: KayitSatiri(
              ikon: Icons.hourglass_empty_rounded,
              icerik: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Slot #${kayit.slotId}',
                    style: tema.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kayıt #${kayit.id}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DurumEtiketi(
                    kayit.durumEtiketi,
                    renk: tema.colorScheme.primary,
                  ),
                ],
              ),
              islem: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: tema.colorScheme.error,
                ),
                onPressed: _ayrilanKayitId != null
                    ? null
                    : () => _kuyruktanAyril(kayit),
                child: ayriliyor
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Kuyruktan ayrılıyor',
                        ),
                      )
                    : const Text('Sıradan ayrıl'),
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
            onPressed: _yukleniyor ? null : _kayitlariYukle,
          ),
        ],
      ),
      body: EkranAlani(baslik: 'Kuyruğum', icerik: _icerikOlustur(context)),
    );
  }
}
