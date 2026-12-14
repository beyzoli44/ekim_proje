import 'package:material_ui/material_ui.dart';

import '../makine/makine_listesi.dart';
import '../ogrenci/ogrenci_sekmeleri.dart';
import '../ortak/arayuz_parcalari.dart';
import '../ortak/uygulama_temasi.dart';
import '../rapor/yonetici_raporu_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';
import '../yapilandirma/uygulama_yapilandirmasi.dart';

class GirisEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final String? baslangicUyarisi;

  const GirisEkrani({super.key, required this.api, this.baslangicUyarisi});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _epostaDenetleyici = TextEditingController();
  final _sifreDenetleyici = TextEditingController();

  bool _yukleniyor = false;
  bool _sifreGizli = true;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;

  @override
  void initState() {
    super.initState();
    _hataMesaji = widget.baslangicUyarisi;
  }

  @override
  void dispose() {
    _epostaDenetleyici.dispose();
    _sifreDenetleyici.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    if (_yukleniyor) {
      return;
    }
    if (!(_formAnahtari.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
    });

    try {
      final oturum = await widget.api.girisYap(
        eposta: _epostaDenetleyici.text,
        sifre: _sifreDenetleyici.text,
      );
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) {
            if (oturum.ogrenciMi) return OgrenciSekmeleri(api: widget.api);
            if (oturum.yoneticiMi) return YoneticiRaporuEkrani(api: widget.api);
            return MakineListesiEkrani(api: widget.api);
          },
        ),
      );
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      setState(() {
        _hataMesaji = hata.mesaj;
        _baglantiHatasiMi = hata.baglantiHatasiMi;
      });
    } finally {
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  Future<void> _sunucuAdresiDuzenle() async {
    final yeniAdres = await showDialog<String>(
      context: context,
      builder: (_) => _SunucuAdresiDialog(mevcutAdres: widget.api.tabanAdres),
    );

    if (yeniAdres != null && yeniAdres.trim().isNotEmpty && mounted) {
      setState(() {
        widget.api.tabanAdresiGuncelle(yeniAdres);
      });
    }
  }

  Widget _girisFormu(BuildContext context) {
    final tema = Theme.of(context);
    final renkler = tema.colorScheme;

    return Form(
      key: _formAnahtari,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Giriş yapın', style: tema.textTheme.headlineSmall),
          ),
          const SizedBox(height: 6),
          Text(
            'Yurt hesabınızla oturum açın.',
            style: tema.textTheme.bodyMedium?.copyWith(
              color: renkler.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (_hataMesaji case final mesaj?) ...[
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: renkler.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      _baglantiHatasiMi
                          ? Icons.wifi_off_rounded
                          : Icons.error_outline_rounded,
                      color: renkler.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        mesaj,
                        style: TextStyle(color: renkler.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _epostaDenetleyici,
            enabled: !_yukleniyor,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'E-posta',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
            validator: (deger) {
              final temiz = deger?.trim() ?? '';
              if (temiz.isEmpty) {
                return 'E-posta adresi zorunludur.';
              }
              if (!temiz.contains('@') || !temiz.contains('.')) {
                return 'Geçerli bir e-posta adresi girin.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _sifreDenetleyici,
            enabled: !_yukleniyor,
            obscureText: _sifreGizli,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => _girisYap(),
            decoration: InputDecoration(
              labelText: 'Şifre',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _sifreGizli ? 'Şifreyi göster' : 'Şifreyi gizle',
                icon: Icon(
                  _sifreGizli
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: _yukleniyor
                    ? null
                    : () => setState(() => _sifreGizli = !_sifreGizli),
              ),
            ),
            validator: (deger) {
              if (deger == null || deger.isEmpty) {
                return 'Şifre zorunludur.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 54)),
            onPressed: _yukleniyor ? null : _girisYap,
            child: _yukleniyor
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: 'Giriş yapılıyor',
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: Text('Giriş yap')),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.dns_outlined,
                size: 17,
                color: renkler.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Sunucu: ${widget.api.tabanAdres}',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: renkler.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: _yukleniyor ? null : _sunucuAdresiDuzenle,
                child: const Text('Değiştir'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, alan) {
            final genis = alan.maxWidth >= 780;
            final form = _girisFormu(context);

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: genis ? 32 : 20,
                vertical: 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (alan.maxHeight - 40).clamp(0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: genis ? 940 : 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const UygulamaImzasi(),
                        const SizedBox(height: 24),
                        if (genis)
                          Row(
                            children: [
                              const Expanded(
                                flex: 6,
                                child: GirisHareketi(
                                  child: _GirisKapagi(genis: true),
                                ),
                              ),
                              const SizedBox(width: 48),
                              Expanded(flex: 5, child: form),
                            ],
                          )
                        else ...[
                          const GirisHareketi(
                            child: _GirisKapagi(genis: false),
                          ),
                          const SizedBox(height: 24),
                          form,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GirisKapagi extends StatelessWidget {
  final bool genis;

  const _GirisKapagi({required this.genis});

  @override
  Widget build(BuildContext context) {
    final metin = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: koyuYesilRenk,
        child: Stack(
          children: [
            Positioned(
              width: genis ? 410 : 222,
              right: genis ? -42 : -57,
              top: genis ? -90 : -43,
              bottom: genis ? 12 : -15,
              child: const ExcludeSemantics(
                child: CustomPaint(painter: TamburDeseni()),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: genis ? 410 : 196),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  genis ? 34 : 20,
                  genis ? 148 : 24,
                  22,
                  genis ? 30 : 22,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: genis ? 340 : 208),
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Çamaşır saatinizi ayırın.',
                          style: metin.headlineLarge?.copyWith(
                            color: const Color(0xFFF1FBF2),
                            fontSize: genis ? 50 : 36,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: genis ? 280 : 200),
                      child: Text(
                        'Yurdunuzdaki makineleri ve boş saatleri görün.',
                        style: metin.bodyMedium?.copyWith(
                          color: const Color(0xFFD5E9D8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SunucuAdresiDialog extends StatefulWidget {
  final String mevcutAdres;

  const _SunucuAdresiDialog({required this.mevcutAdres});

  @override
  State<_SunucuAdresiDialog> createState() => _SunucuAdresiDialogState();
}

class _SunucuAdresiDialogState extends State<_SunucuAdresiDialog> {
  late final TextEditingController _denetleyici;

  @override
  void initState() {
    super.initState();
    _denetleyici = TextEditingController(text: widget.mevcutAdres);
  }

  @override
  void dispose() {
    _denetleyici.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sunucu adresi'),
      scrollable: true,
      content: TextField(
        controller: _denetleyici,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          labelText: 'API taban adresi',
          hintText: 'http://10.0.2.2:8080',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _denetleyici.text = UygulamaYapilandirmasi.varsayilanApiTabanAdresi;
          },
          child: const Text('Varsayılan'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _denetleyici.text),
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
