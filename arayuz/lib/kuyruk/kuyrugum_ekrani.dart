import 'package:material_ui/material_ui.dart';

import '../modeller/bekleme_kaydi.dart';
import '../ortak/durum_gorunumleri.dart';
import '../oturum/giris_ekrani.dart';
import '../servis/api_hatasi.dart';
import '../servis/api_istemcisi.dart';

class KuyrugumEkrani extends StatefulWidget {
  final ApiIstemcisi api;

  const KuyrugumEkrani({super.key, required this.api});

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
        ..showSnackBar(
          const SnackBar(content: Text('Kuyruktan ayrıldınız.')),
        );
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
        ..showSnackBar(
          SnackBar(content: Text(hata.mesaj)),
        );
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
        aciklama:
            'Dolu bir saate denk geldiğinizde "Kuyruğa katıl" düğmesiyle sıraya girebilirsiniz.',
        onYenile: _kayitlariYukle,
      );
    }

    return RefreshIndicator(
      onRefresh: _kayitlariYukle,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _kayitlar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final kayit = _kayitlar[index];
          final tema = Theme.of(context);
          final ayriliyor = _ayrilanKayitId == kayit.id;

          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.hourglass_top),
              ),
              title: Text(
                'Slot #${kayit.slotId}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('Kayıt #${kayit.id} • ${kayit.durumEtiketi}'),
              trailing: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: tema.colorScheme.error,
                ),
                onPressed: _ayrilanKayitId != null
                    ? null
                    : () => _kuyruktanAyril(kayit),
                child: ayriliyor
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Ayrıl'),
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
        title: const Text('Kuyruğum'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _yukleniyor ? null : _kayitlariYukle,
          ),
        ],
      ),
      body: _icerikOlustur(context),
    );
  }
}
