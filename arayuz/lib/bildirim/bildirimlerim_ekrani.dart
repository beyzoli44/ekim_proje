import 'package:material_ui/material_ui.dart';

import '../modeller/bildirim.dart';
import '../modeller/makine.dart';
import '../ogrenci/ogrenci_sekmesi.dart';
import '../ortak/arayuz_parcalari.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/uygulama_temasi.dart';
import '../ortak/tarih_bicimleyici.dart';
import '../oturum/giris_ekrani.dart';
import '../rezervasyon/bos_saatler.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

class BildirimlerimEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final bool? sekmeEtkin;
  final ValueChanged<OgrenciSekmesi>? onSekmeSec;

  const BildirimlerimEkrani({
    super.key,
    required this.api,
    this.sekmeEtkin,
    this.onSekmeSec,
  });

  @override
  State<BildirimlerimEkrani> createState() => _BildirimlerimEkraniState();
}

class _BildirimlerimEkraniState extends State<BildirimlerimEkrani> {
  List<Bildirim> _bildirimler = const [];
  bool _yukleniyor = true;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _bildirimleriYukle();
      }
    });
  }

  @override
  void didUpdateWidget(covariant BildirimlerimEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sekmeEtkin != true || oldWidget.sekmeEtkin == true) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.sekmeEtkin == true && !_yukleniyor) {
        _bildirimleriYukle();
      }
    });
  }

  Future<void> _bildirimleriYukle() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
    });

    try {
      final liste = await widget.api.bildirimlerimiGetir();
      if (!mounted) {
        return;
      }
      setState(() {
        _bildirimler = liste;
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

  Future<void> _bosSaatlereGit(Bildirim bildirim) async {
    var makineler = widget.api.sonMakineler;
    if (makineler.isEmpty) {
      final camasirhaneId = widget.api.oturum?.camasirhaneId;
      if (camasirhaneId != null) {
        try {
          makineler = await widget.api.makineleriGetir(camasirhaneId);
        } on ApiHatasi catch (hata) {
          if (!mounted) {
            return;
          }
          if (hata.oturumSuresiDolduMu) {
            _girisEkraninaDon(hata.mesaj);
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(hata.mesaj)));
          return;
        }
      }
    }

    if (!mounted || widget.sekmeEtkin == false) {
      return;
    }

    if (makineler.isEmpty) {
      if (widget.onSekmeSec case final onSekmeSec?) {
        onSekmeSec(OgrenciSekmesi.makineler);
      } else {
        Navigator.maybePop(context);
      }
      return;
    }

    Makine? secilenMakine;
    if (makineler.length == 1) {
      secilenMakine = makineler.first;
    } else {
      secilenMakine = await showModalBottomSheet<Makine>(
        context: context,
        builder: (sheetContext) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    bildirim.slotId != null
                        ? 'Slot #${bildirim.slotId} için makine seçin'
                        : 'Boş saatler için makine seçin',
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
                ...makineler.map(
                  (makine) => ListTile(
                    leading: Icon(
                      makine.tur == 'KURUTMA'
                          ? Icons.dry_cleaning
                          : Icons.local_laundry_service,
                    ),
                    title: Text(makine.ad),
                    subtitle: Text(
                      'Makine #${makine.id} • ${makine.durumEtiketi}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pop(sheetContext, makine),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      );
    }

    if (secilenMakine == null || !mounted) {
      return;
    }

    final hedefMakine = secilenMakine;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BosSaatlerEkrani(
          api: widget.api,
          makine: hedefMakine,
          onSekmeSec: widget.onSekmeSec,
        ),
      ),
    );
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
      return const YuklemeDurumu(mesaj: 'Bildirimler yükleniyor...');
    }

    if (_hataMesaji != null) {
      return HataDurumu(
        mesaj: _hataMesaji!,
        baglantiHatasiMi: _baglantiHatasiMi,
        onTekrarDene: _bildirimleriYukle,
      );
    }

    if (_bildirimler.isEmpty) {
      return BosListeDurumu(
        ikon: Icons.notifications_none,
        baslik: 'Henüz bildiriminiz yok',
        aciklama: 'Kuyrukta beklediğiniz bir saat açıldığında bildirim burada görünür.',
        onYenile: _bildirimleriYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _bildirimleriYukle,
      child: ListView.separated(
        key: const PageStorageKey('bildirimler'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: icerikBoslugu,
        itemCount: _bildirimler.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final bildirim = _bildirimler[index];
          final tema = Theme.of(context);

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IslemIkonu(Icons.notifications_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bildirim.mesaj,
                              style: tema.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              TarihBicimleyici.tarihSaat(
                                bildirim.olusturmaZamani,
                              ),
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (bildirim.slotId != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Slot #${bildirim.slotId}',
                                style: tema.textTheme.bodySmall?.copyWith(
                                  color: tema.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (bildirim.slotId != null) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _bosSaatlereGit(bildirim),
                        icon: const Icon(Icons.schedule, size: 18),
                        label: const Text('Boş saatleri gör'),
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
            onPressed: _yukleniyor ? null : _bildirimleriYukle,
          ),
        ],
      ),
      body: EkranAlani(
        baslik: 'Bildirimlerim',
        icerik: _icerikOlustur(context),
      ),
    );
  }
}
