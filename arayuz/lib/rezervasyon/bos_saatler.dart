import 'package:material_ui/material_ui.dart';

import '../kuyruk/kuyrugum_ekrani.dart';
import '../modeller/makine.dart';
import '../modeller/slot.dart';
import '../ortak/durum_gorunumleri.dart';
import '../ortak/tarih_bicimleyici.dart';
import '../oturum/giris_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';
import 'rezervasyonlarim.dart';

class BosSaatlerEkrani extends StatefulWidget {
  final ApiIstemcisi api;
  final Makine makine;

  const BosSaatlerEkrani({
    super.key,
    required this.api,
    required this.makine,
  });

  @override
  State<BosSaatlerEkrani> createState() => _BosSaatlerEkraniState();
}

class _BosSaatlerEkraniState extends State<BosSaatlerEkrani> {
  late DateTime _seciliTarih;
  List<BosSlot> _slotlar = const [];
  bool _yukleniyor = true;
  int? _islemdekiSlotId;
  int? _kuyrugaKatilinacakSlotId;
  bool _kuyrugaKatiliniyor = false;
  String? _hataMesaji;
  bool _baglantiHatasiMi = false;
  String? _uyariMesaji;

  @override
  void initState() {
    super.initState();
    _seciliTarih = TarihBicimleyici.yarin();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _slotlariYukle();
      }
    });
  }

  Future<void> _slotlariYukle({bool uyariyiKoru = false}) async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
      _baglantiHatasiMi = false;
      if (!uyariyiKoru) {
        _uyariMesaji = null;
        _kuyrugaKatilinacakSlotId = null;
      }
    });

    try {
      final liste = await widget.api.bosSlotlariGetir(
        makineId: widget.makine.id,
        tarih: _seciliTarih,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _slotlar = liste;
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

  Future<void> _tarihDegistir(DateTime yeniTarih) async {
    setState(() {
      _seciliTarih = TarihBicimleyici.gunBaslangici(yeniTarih);
    });
    await _slotlariYukle();
  }

  Future<void> _tarihSeciciAc() async {
    final bugun = TarihBicimleyici.gunBaslangici(DateTime.now());
    final secilen = await showDatePicker(
      context: context,
      initialDate: _seciliTarih,
      firstDate: bugun.subtract(const Duration(days: 7)),
      lastDate: bugun.add(const Duration(days: 30)),
    );
    if (secilen != null && mounted) {
      await _tarihDegistir(secilen);
    }
  }

  Future<void> _rezervasyonOlustur(BosSlot slot) async {
    if (_islemdekiSlotId != null) {
      return;
    }

    setState(() {
      _islemdekiSlotId = slot.id;
      _uyariMesaji = null;
      _kuyrugaKatilinacakSlotId = null;
    });

    try {
      await widget.api.rezervasyonOlustur(slot.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Rezervasyon oluşturuldu.')),
        );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RezervasyonlarimEkrani(api: widget.api),
        ),
      );
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      if (hata.oturumSuresiDolduMu) {
        _girisEkraninaDon(hata.mesaj);
        return;
      }

      setState(() {
        _islemdekiSlotId = null;
        _uyariMesaji = hata.mesaj;
        _kuyrugaKatilinacakSlotId = hata.slotDoluMu ? slot.id : null;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(hata.mesaj)),
        );

      // SLOT_DOLU, MAKINE_ARIZALI veya 404 durumlarında boş saatleri yenile.
      if (hata.cakismaMi || hata.durumKodu == 404) {
        await _slotlariYukle(uyariyiKoru: true);
      }
    }
  }

  Future<void> _kuyrugaKatil(int slotId) async {
    if (_kuyrugaKatiliniyor) {
      return;
    }

    setState(() {
      _kuyrugaKatiliniyor = true;
    });

    try {
      await widget.api.kuyrugaKatil(slotId);
      if (!mounted) {
        return;
      }
      setState(() {
        _kuyrugaKatiliniyor = false;
        _kuyrugaKatilinacakSlotId = null;
        _uyariMesaji = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Slot #$slotId için kuyruğa katıldınız.'),
            action: SnackBarAction(
              label: 'Kuyruğum',
              onPressed: () {
                if (!mounted) {
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => KuyrugumEkrani(api: widget.api),
                  ),
                );
              },
            ),
          ),
        );
    } on ApiHatasi catch (hata) {
      if (!mounted) {
        return;
      }
      if (hata.oturumSuresiDolduMu) {
        _girisEkraninaDon(hata.mesaj);
        return;
      }
      setState(() {
        _kuyrugaKatiliniyor = false;
        if (hata.zatenKuyruktaMi) {
          _kuyrugaKatilinacakSlotId = null;
          _uyariMesaji = hata.mesaj;
        }
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(hata.mesaj)));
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

  Widget _tarihSecimCubugu(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.primary.withAlpha(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Önceki gün',
              icon: const Icon(Icons.chevron_left),
              onPressed: _yukleniyor
                  ? null
                  : () => _tarihDegistir(
                        _seciliTarih.subtract(const Duration(days: 1)),
                      ),
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: _yukleniyor ? null : _tarihSeciciAc,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(TarihBicimleyici.etiketliTarih(_seciliTarih)),
              ),
            ),
            IconButton(
              tooltip: 'Sonraki gün',
              icon: const Icon(Icons.chevron_right),
              onPressed: _yukleniyor
                  ? null
                  : () => _tarihDegistir(
                        _seciliTarih.add(const Duration(days: 1)),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _uyariBandiniOlustur(BuildContext context) {
    final tema = Theme.of(context);
    final kuyrukSlotId = _kuyrugaKatilinacakSlotId;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: tema.colorScheme.errorContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: tema.colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _uyariMesaji!,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: tema.colorScheme.onErrorContainer,
                ),
                onPressed: () {
                  setState(() {
                    _uyariMesaji = null;
                    _kuyrugaKatilinacakSlotId = null;
                  });
                },
              ),
            ],
          ),
          if (kuyrukSlotId != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _kuyrugaKatiliniyor
                    ? null
                    : () => _kuyrugaKatil(kuyrukSlotId),
                icon: _kuyrugaKatiliniyor
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.hourglass_top, size: 18),
                label: Text('Kuyruğa katıl (Slot #$kuyrukSlotId)'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _listeIcerigi(BuildContext context) {
    if (_yukleniyor) {
      return const YuklemeDurumu(mesaj: 'Boş saatler yükleniyor...');
    }

    if (_hataMesaji != null) {
      return HataDurumu(
        mesaj: _hataMesaji!,
        baglantiHatasiMi: _baglantiHatasiMi,
        onTekrarDene: () => _slotlariYukle(uyariyiKoru: _uyariMesaji != null),
      );
    }

    if (_slotlar.isEmpty) {
      return BosListeDurumu(
        ikon: Icons.event_busy,
        baslik: 'Boş saat bulunamadı',
        aciklama: widget.makine.arizaliMi
            ? 'Makine şu anda kullanılamıyor.'
            : '${TarihBicimleyici.ekranTarihi(_seciliTarih)} tarihinde uygun saat yok.',
        onYenile: _slotlariYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _slotlariYukle,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _slotlar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final slot = _slotlar[index];
          final buSlotIsleniyor = _islemdekiSlotId == slot.id;

          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.schedule),
              ),
              title: Text(
                TarihBicimleyici.saatAraligi(slot.baslangic, slot.bitis),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${TarihBicimleyici.ekranTarihi(slot.baslangic)} • Slot #${slot.id}',
              ),
              trailing: FilledButton(
                onPressed: _islemdekiSlotId != null
                    ? null
                    : () => _rezervasyonOlustur(slot),
                child: buSlotIsleniyor
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Onayla'),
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
        title: Text('${widget.makine.ad} - Boş Saatler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _slotlariYukle,
          ),
        ],
      ),
      body: Column(
        children: [
          _tarihSecimCubugu(context),
          if (_uyariMesaji != null) _uyariBandiniOlustur(context),
          Expanded(child: _listeIcerigi(context)),
        ],
      ),
    );
  }
}
