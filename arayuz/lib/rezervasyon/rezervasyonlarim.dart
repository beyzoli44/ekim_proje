import 'package:flutter/material.dart';

class RezervasyonDeposu {
  static final List> kayitlar = [];

  static void ekle(Map<String, dynamic> kayit) {
    kayitlar.add(kayit);
  }
}

class RezervasyonlarimEkrani extends StatelessWidget {
  const RezervasyonlarimEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final liste = RezervasyonDeposu.kayitlar;

    return Scaffold(
      appBar: AppBar(title: const Text('Rezervasyonlarim')),
      body: liste.isEmpty
          ? const Center(child: Text('Henuz rezervasyon yok.'))
          : ListView.builder(
              itemCount: liste.length,
              itemBuilder: (context, index) {
                final item = liste[index];
                return ListTile(
                  title: Text('${item['makineAd']} (Makine #${item['makineId']})'),
                  subtitle: Text(
                    'Saat: ${item['baslangic']}–${item['bitis']} • Slot: ${item['slotId']} • ${item['durum']}',
                  ),
                );
              },
            ),
    );
  }
}
