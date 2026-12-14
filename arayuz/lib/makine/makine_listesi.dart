import 'package:material_ui/material_ui.dart';

import '../bildirim/bildirimlerim_ekrani.dart';
import '../kuyruk/kuyrugum_ekrani.dart';
import '../modeller/makine.dart';
import '../ortak/durum_gorunumleri.dart';
import '../oturum/giris_ekrani.dart';
import '../rapor/yonetici_raporu_ekrani.dart';
import '../rezervasyon/bos_saatler.dart';
import '../rezervasyon/rezervasyonlarim.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

export '../modeller/makine.dart';

class MakineListesiEkrani extends StatefulWidget {
  final ApiIstemcisi api;

  const MakineListesiEkrani({super.key, required this.api});

  @override
  State<MakineListesiEkrani> createState() => _MakineListesiEkraniState();
}

class _MakineListesiEkraniState extends State<MakineListesiEkrani> {
  List<Makine> _makineler = const [];
  bool _yukleniyor = true;
  int? _arizaBildirilenMakineId;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _makineleriYukle();
      }
    });
  }

  Future<void> _makineleriYukle() async {
    final oturum = widget.api.oturum;
    if (oturum == null) {
      _girisEkraninaDon('Oturum bilgisi bulunamadı. Lütfen tekrar giriş yapın.');
      return;
    }

    final camasirhaneId = oturum.camasirhaneId;
    if (camasirhaneId == null) {
      setState(() {
        _makineler = const [];
        _yukleniyor = false;
        _hataMesaji = null;
        _baglantiHatasiMi = false;
      });
      return;
    }

    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
    });

    try {
      final liste = await widget.api.makineleriGetir(camasirhaneId);
      if (!mounted) {
        return;
      }
      setState(() {
        _makineler = liste;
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

  Future<void> _arizaBildir(Makine makine) async {
    if (_arizaBildirilenMakineId != null) {
      return;
    }

    final aciklama = await showDialog<String>(
      context: context,
      builder: (_) => _ArizaBildirDialog(makine: makine),
    );

    if (aciklama == null || aciklama.trim().isEmpty || !mounted) {
      return;
    }

    setState(() {
      _arizaBildirilenMakineId = makine.id;
    });

    try {
      await widget.api.arizaBildir(
        makineId: makine.id,
        aciklama: aciklama,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _arizaBildirilenMakineId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${makine.ad} için arıza bildirildi.')),
        );
      await _makineleriYukle();
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      if (hata.oturumSuresiDolduMu) {
        _girisEkraninaDon(hata.mesaj);
        return;
      }
      setState(() {
        _arizaBildirilenMakineId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(hata.mesaj)));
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

  Color _durumRengi(BuildContext context, String durum) {
    final renkler = Theme.of(context).colorScheme;
    switch (durum) {
      case 'BOS':
        return Colors.green.shade700;
      case 'CALISIYOR':
        return Colors.orange.shade800;
      case 'ARIZALI':
        return renkler.error;
      default:
        return renkler.secondary;
    }
  }

  Widget _hizliGezinmeCubugu(BuildContext context) {
    final oturum = widget.api.oturum;
    if (oturum == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (oturum.ogrenciMi) ...[
            ActionChip(
              avatar: const Icon(Icons.event_available, size: 18),
              label: const Text('Rezervasyonlarım'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RezervasyonlarimEkrani(api: widget.api),
                  ),
                );
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.hourglass_top, size: 18),
              label: const Text('Kuyruğum'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => KuyrugumEkrani(api: widget.api),
                  ),
                );
              },
            ),
            ActionChip(
              avatar: const Icon(Icons.notifications_outlined, size: 18),
              label: const Text('Bildirimlerim'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BildirimlerimEkrani(api: widget.api),
                  ),
                );
              },
            ),
          ],
          if (oturum.yoneticiMi)
            ActionChip(
              avatar: const Icon(Icons.bar_chart, size: 18),
              label: const Text('Yönetici Raporu'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => YoneticiRaporuEkrani(api: widget.api),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _icerikOlustur(BuildContext context) {
    if (_yukleniyor) {
      return const YuklemeDurumu(mesaj: 'Makineler yükleniyor...');
    }

    if (_hataMesaji != null) {
      return HataDurumu(
        mesaj: _hataMesaji!,
        baglantiHatasiMi: _baglantiHatasiMi,
        onTekrarDene: _makineleriYukle,
      );
    }

    final oturum = widget.api.oturum;
    if (oturum?.camasirhaneId == null) {
      return const BosListeDurumu(
        ikon: Icons.info_outline,
        baslik: 'Atanmış çamaşırhane bulunamadı',
        aciklama: 'Bu hesap herhangi bir çamaşırhaneye bağlı görünmüyor.',
      );
    }

    if (_makineler.isEmpty) {
      return BosListeDurumu(
        ikon: Icons.local_laundry_service_outlined,
        baslik: 'Kayıtlı makine bulunamadı',
        aciklama: 'Çamaşırhanenizde şu anda listelenecek makine yok.',
        onYenile: _makineleriYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _makineleriYukle,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _makineler.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${oturum!.eposta} • Çamaşırhane #${oturum.camasirhaneId}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            );
          }

          final makine = _makineler[index - 1];
          final durumRengi = _durumRengi(context, makine.durum);
          final arizaGonderiliyor = _arizaBildirilenMakineId == makine.id;

          return Card(
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      makine.tur == 'KURUTMA'
                          ? Icons.dry_cleaning
                          : Icons.local_laundry_service,
                    ),
                  ),
                  title: Text(makine.ad),
                  subtitle: Text('Makine #${makine.id} • ${makine.turEtiketi}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
                          makine.durumEtiketi,
                          style: TextStyle(
                            color: durumRengi,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BosSaatlerEkrani(
                          api: widget.api,
                          makine: makine,
                        ),
                      ),
                    );
                  },
                ),
                if (oturum!.ogrenciMi)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor:
                                Theme.of(context).colorScheme.error,
                          ),
                          onPressed:
                              makine.arizaliMi || _arizaBildirilenMakineId != null
                                  ? null
                                  : () => _arizaBildir(makine),
                          icon: arizaGonderiliyor
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.report_problem_outlined,
                                  size: 18,
                                ),
                          label: Text(
                            makine.arizaliMi ? 'Arızalı' : 'Arıza Bildir',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oturum = widget.api.oturum;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Makine Listesi'),
        actions: [
          if (oturum?.yoneticiMi ?? false)
            IconButton(
              icon: const Icon(Icons.bar_chart),
              tooltip: 'Yönetici Raporu',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => YoneticiRaporuEkrani(api: widget.api),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _makineleriYukle,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: _cikisYap,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _hizliGezinmeCubugu(context),
          Expanded(child: _icerikOlustur(context)),
        ],
      ),
    );
  }
}

class _ArizaBildirDialog extends StatefulWidget {
  final Makine makine;

  const _ArizaBildirDialog({required this.makine});

  @override
  State<_ArizaBildirDialog> createState() => _ArizaBildirDialogState();
}

class _ArizaBildirDialogState extends State<_ArizaBildirDialog> {
  final _formAnahtari = GlobalKey<FormState>();
  final _aciklamaDenetleyici = TextEditingController();

  @override
  void dispose() {
    _aciklamaDenetleyici.dispose();
    super.dispose();
  }

  void _gonder() {
    if (_formAnahtari.currentState?.validate() ?? false) {
      Navigator.pop(context, _aciklamaDenetleyici.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.makine.ad} - Arıza Bildir'),
      content: Form(
        key: _formAnahtari,
        child: TextFormField(
          controller: _aciklamaDenetleyici,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Arıza açıklaması',
            hintText: 'Örn: Makine su almıyor.',
            border: OutlineInputBorder(),
          ),
          validator: (deger) {
            if (deger == null || deger.trim().isEmpty) {
              return 'Lütfen arıza açıklaması girin.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _gonder,
          child: const Text('Bildir'),
        ),
      ],
    );
  }
}
