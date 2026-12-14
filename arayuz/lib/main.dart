import 'package:material_ui/material_ui.dart';

import 'ortak/uygulama_temasi.dart';
import 'oturum/giris_ekrani.dart';
import 'servis/api_istemcisi.dart';

void main() {
  runApp(const RezervasyonUygulamasi());
}

class RezervasyonUygulamasi extends StatefulWidget {
  const RezervasyonUygulamasi({super.key});

  @override
  State<RezervasyonUygulamasi> createState() => _RezervasyonUygulamasiState();
}

class _RezervasyonUygulamasiState extends State<RezervasyonUygulamasi> {
  late final ApiIstemcisi _api;

  @override
  void initState() {
    super.initState();
    _api = ApiIstemcisi();
  }

  @override
  void dispose() {
    _api.kapat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yurt Çamaşırhane',
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      home: GirisEkrani(api: _api),
    );
  }
}
