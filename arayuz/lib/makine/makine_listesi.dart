import 'package:flutter/material.dart';

import '../modeller/makine.dart';
import '../ortak/durum_gorunumleri.dart';
import '../oturum/giris_ekrani.dart';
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

          return Card(
            child: ListTile(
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
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Makine Listesi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_available),
            tooltip: 'Rezervasyonlarım',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RezervasyonlarimEkrani(api: widget.api),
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
      body: _icerikOlustur(context),
    );
  }
}
