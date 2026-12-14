import 'package:material_ui/material_ui.dart';

import '../makine/makine_listesi.dart';
import '../rapor/yonetici_raporu_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';
import '../yapilandirma/uygulama_yapilandirmasi.dart';

class GirisEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final String? baslangicUyarisi;

  const GirisEkrani({
    super.key,
    required this.api,
    this.baslangicUyarisi,
  });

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
          builder: (_) => oturum.yoneticiMi
              ? YoneticiRaporuEkrani(api: widget.api)
              : MakineListesiEkrani(api: widget.api),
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

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formAnahtari,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.local_laundry_service,
                          size: 56,
                          color: tema.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Yurt Çamaşırhane',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rezervasyon yapmak için oturum açın',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (_hataMesaji != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: tema.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _baglantiHatasiMi
                                      ? Icons.wifi_off
                                      : Icons.error_outline,
                                  color: tema.colorScheme.onErrorContainer,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _hataMesaji!,
                                    style: tema.textTheme.bodyMedium?.copyWith(
                                      color: tema.colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _epostaDenetleyici,
                          enabled: !_yukleniyor,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'E-posta',
                            hintText: 'ogrenci.a@example.com',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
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
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _sifreDenetleyici,
                          enabled: !_yukleniyor,
                          obscureText: _sifreGizli,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) => _girisYap(),
                          decoration: InputDecoration(
                            labelText: 'Şifre',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: _sifreGizli
                                  ? 'Şifreyi göster'
                                  : 'Şifreyi gizle',
                              icon: Icon(
                                _sifreGizli
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _sifreGizli = !_sifreGizli;
                                });
                              },
                            ),
                          ),
                          validator: (deger) {
                            if (deger == null || deger.isEmpty) {
                              return 'Şifre zorunludur.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _yukleniyor ? null : _girisYap,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: _yukleniyor
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Giriş Yap'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Sunucu: ${widget.api.tabanAdres}',
                                overflow: TextOverflow.ellipsis,
                                style: tema.textTheme.bodySmall?.copyWith(
                                  color: tema.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed:
                                  _yukleniyor ? null : _sunucuAdresiDuzenle,
                              child: const Text('Değiştir'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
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
      title: const Text('Sunucu Adresi'),
      content: TextField(
        controller: _denetleyici,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          labelText: 'API Taban Adresi',
          hintText: 'http://10.0.2.2:8080',
          border: OutlineInputBorder(),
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
