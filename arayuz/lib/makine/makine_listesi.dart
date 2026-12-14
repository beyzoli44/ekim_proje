import 'package:material_ui/material_ui.dart';

import '../modeller/makine.dart';
import '../ogrenci/ogrenci_sekmesi.dart';
import '../ortak/arayuz_parcalari.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/uygulama_temasi.dart';
import '../oturum/giris_ekrani.dart';
import '../rapor/yonetici_raporu_ekrani.dart';
import '../rezervasyon/bos_saatler.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

export '../modeller/makine.dart';

class MakineListesiEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final ValueChanged<OgrenciSekmesi>? onSekmeSec;

  const MakineListesiEkrani({super.key, required this.api, this.onSekmeSec});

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
      _girisEkraninaDon(
        'Oturum bilgisi bulunamadı. Lütfen tekrar giriş yapın.',
      );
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
      await widget.api.arizaBildir(makineId: makine.id, aciklama: aciklama);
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
        builder: (_) => GirisEkrani(api: widget.api, baslangicUyarisi: uyari),
      ),
      (_) => false,
    );
  }

  Color _durumRengi(BuildContext context, String durum) {
    final renkler = Theme.of(context).colorScheme;
    return switch (durum) {
      'BOS' => renkler.primary,
      'CALISIYOR' => uyariRengi,
      'ARIZALI' => renkler.error,
      _ => renkler.onSurfaceVariant,
    };
  }

  void _sayfayiAc(Widget ekran) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ekran));
  }

  Widget _musaitlikPaneli(BuildContext context) {
    final tema = Theme.of(context);
    final bosMakineSayisi = _makineler
        .where((makine) => makine.durum == 'BOS')
        .length;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: koyuYesilRenk,
        child: Stack(
          children: [
            const Positioned(
              width: 195,
              top: -46,
              bottom: -78,
              right: -18,
              child: ExcludeSemantics(
                child: CustomPaint(painter: TamburDeseni()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const IslemIkonu(
                    Icons.check_circle_outline_rounded,
                    renk: Color(0xFFDDF5DF),
                    zemin: Color(0xFF295448),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Boş makine',
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: const Color(0xFFF2FBF2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$bosMakineSayisi / ${_makineler.length}',
                    semanticsLabel:
                        '${_makineler.length} makineden $bosMakineSayisi tanesi boş',
                    style: tema.textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFFF2FBF2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _makineKarti(BuildContext context, Makine makine) {
    final tema = Theme.of(context);
    final arizaGonderiliyor = _arizaBildirilenMakineId == makine.id;
    final arizaBildirilebilir = widget.api.oturum?.ogrenciMi ?? false;

    void bosSaatleriAc() {
      _sayfayiAc(
        BosSaatlerEkrani(
          api: widget.api,
          makine: makine,
          onSekmeSec: widget.onSekmeSec,
        ),
      );
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: bosSaatleriAc,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IslemIkonu(
                    makine.tur == 'KURUTMA'
                        ? Icons.air_rounded
                        : Icons.local_laundry_service_outlined,
                    boyut: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(makine.ad, style: tema.textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          '${makine.turEtiketi} · #${makine.id}',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DurumEtiketi(
                          makine.durumEtiketi,
                          renk: _durumRengi(context, makine.durum),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: bosSaatleriAc,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Boş saatleri gör'),
                ),
                if (arizaBildirilebilir)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: tema.colorScheme.onSurfaceVariant,
                    ),
                    onPressed:
                        makine.arizaliMi || _arizaBildirilenMakineId != null
                        ? null
                        : () => _arizaBildir(makine),
                    icon: arizaGonderiliyor
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: 'Arıza bildiriliyor',
                            ),
                          )
                        : const Icon(Icons.flag_outlined, size: 17),
                    label: Text(makine.arizaliMi ? 'Arızalı' : 'Arıza bildir'),
                  ),
              ],
            ),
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

    if (widget.api.oturum?.camasirhaneId == null) {
      return const BosListeDurumu(
        ikon: Icons.info_outline_rounded,
        baslik: 'Atanmış çamaşırhane bulunamadı',
        aciklama: 'Bu hesap bir çamaşırhaneye bağlı değil.',
      );
    }

    if (_makineler.isEmpty) {
      return BosListeDurumu(
        ikon: Icons.local_laundry_service_outlined,
        baslik: 'Kayıtlı makine bulunamadı',
        onYenile: _makineleriYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _makineleriYukle,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: icerikBoslugu,
        itemCount: _makineler.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => index == 0
            ? Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _musaitlikPaneli(context),
              )
            : _makineKarti(context, _makineler[index - 1]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oturum = widget.api.oturum;
    final camasirhaneId = oturum?.camasirhaneId;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.onSekmeSec == null,
        title: const UygulamaImzasi(),
        actions: [
          if (oturum?.yoneticiMi ?? false)
            IconButton(
              icon: const Icon(Icons.bar_chart_rounded),
              tooltip: 'Yönetici raporu',
              onPressed: () =>
                  _sayfayiAc(YoneticiRaporuEkrani(api: widget.api)),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _makineleriYukle,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Çıkış yap',
            onPressed: _cikisYap,
          ),
        ],
      ),
      body: EkranAlani(
        baslik: 'Makineler',
        aciklama: camasirhaneId == null
            ? null
            : 'Çamaşırhane #$camasirhaneId · ${oturum!.eposta}',
        icerik: _icerikOlustur(context),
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
      title: const Text('Arıza bildir'),
      scrollable: true,
      content: Form(
        key: _formAnahtari,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.makine.ad),
            const SizedBox(height: 12),
            TextFormField(
              controller: _aciklamaDenetleyici,
              maxLines: 3,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Arıza açıklaması',
                hintText: 'Örn: Makine su almıyor.',
              ),
              validator: (deger) {
                if (deger == null || deger.trim().isEmpty) {
                  return 'Lütfen arıza açıklaması girin.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _gonder, child: const Text('Bildir')),
      ],
    );
  }
}
