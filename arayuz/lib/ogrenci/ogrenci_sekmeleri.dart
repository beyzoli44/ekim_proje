import 'package:material_ui/material_ui.dart';

import '../bildirim/bildirimlerim_ekrani.dart';
import '../kuyruk/kuyrugum_ekrani.dart';
import '../makine/makine_listesi.dart';
import '../ortak/uygulama_temasi.dart';
import '../rezervasyon/rezervasyonlarim.dart';
import '../servis/api_istemcisi.dart';
import 'ogrenci_sekmesi.dart';

class OgrenciSekmeleri extends StatefulWidget {
  final ApiIstemcisi api;

  const OgrenciSekmeleri({super.key, required this.api});

  @override
  State<OgrenciSekmeleri> createState() => _OgrenciSekmeleriState();
}

class _OgrenciSekmeleriState extends State<OgrenciSekmeleri> {
  OgrenciSekmesi _secili = OgrenciSekmesi.makineler;
  final _acilanSekmeler = {OgrenciSekmesi.makineler};

  void _sekmeSec(OgrenciSekmesi sekme) {
    if (!mounted || sekme == _secili) return;
    setState(() {
      _secili = sekme;
      _acilanSekmeler.add(sekme);
    });
  }

  Widget _sekmeIcerigi(OgrenciSekmesi sekme) {
    if (!_acilanSekmeler.contains(sekme)) return const SizedBox.shrink();
    final etkin = sekme == _secili;
    final api = widget.api;

    return ExcludeFocus(
      excluding: !etkin,
      child: TickerMode(
        enabled: etkin,
        child: switch (sekme) {
          OgrenciSekmesi.makineler => MakineListesiEkrani(
            api: api,
            onSekmeSec: _sekmeSec,
          ),
          OgrenciSekmesi.rezervasyonlar => RezervasyonlarimEkrani(
            api: api,
            sekmeEtkin: etkin,
          ),
          OgrenciSekmesi.kuyruk => KuyrugumEkrani(api: api, sekmeEtkin: etkin),
          OgrenciSekmesi.bildirimler => BildirimlerimEkrani(
            api: api,
            sekmeEtkin: etkin,
            onSekmeSec: _sekmeSec,
          ),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _secili == OgrenciSekmesi.makineler,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _sekmeSec(OgrenciSekmesi.makineler);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _secili.index,
          sizing: StackFit.expand,
          children: OgrenciSekmesi.values.map(_sekmeIcerigi).toList(),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: kenarlikRengi)),
          ),
          child: NavigationBar(
            selectedIndex: _secili.index,
            height: 68,
            backgroundColor: Colors.white,
            indicatorColor: acikYesilRenk,
            onDestinationSelected: (index) =>
                _sekmeSec(OgrenciSekmesi.values[index]),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.local_laundry_service_outlined),
                selectedIcon: Icon(Icons.local_laundry_service_rounded),
                label: 'Makineler',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_available_outlined),
                label: 'Rezervasyon',
                tooltip: 'Rezervasyonlarım',
              ),
              NavigationDestination(
                icon: Icon(Icons.hourglass_empty_rounded),
                label: 'Kuyruk',
                tooltip: 'Kuyruğum',
              ),
              NavigationDestination(
                icon: Icon(Icons.notifications_none_rounded),
                selectedIcon: Icon(Icons.notifications_rounded),
                label: 'Bildirimler',
                tooltip: 'Bildirimlerim',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
