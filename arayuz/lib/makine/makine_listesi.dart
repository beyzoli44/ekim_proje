import 'package:flutter/material.dart';
import '../rezervasyon/bos_saatler.dart';
import '../rezervasyon/rezervasyonlarim.dart';

class Makine {
  final int id;
  final String ad;
  final String tur;
  final String durum;

  const Makine({
    required this.id,
    required this.ad,
    required this.tur,
    required this.durum,
  });
}

class MakineListesiEkrani extends StatelessWidget {
  const MakineListesiEkrani({super.key});

  static const List<Makine> ornekMakineler = [
    Makine(id: 1, ad: 'Camasir Makinesi #1', tur: 'CAMASIR', durum: 'MUSAIT'),
    Makine(id: 2, ad: 'Kurutma Makinesi #2', tur: 'KURUTMA', durum: 'MUSAIT'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Makine Listesi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_available),
            tooltip: 'Rezervasyonlarim',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RezervasyonlarimEkrani(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: ornekMakineler.length,
        itemBuilder: (context, index) {
          final makine = ornekMakineler[index];
          return ListTile(
            title: Text(makine.ad),
            subtitle: Text('ID: ${makine.id} • Tur: ${makine.tur} • ${makine.durum}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BosSaatlerEkrani(makine: makine),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
