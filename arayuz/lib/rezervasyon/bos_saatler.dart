import 'package:flutter/material.dart';
import '../makine/makine_listesi.dart';
import 'rezervasyonlarim.dart';

class BosSaatlerEkrani extends StatelessWidget {
  final Makine makine;

  const BosSaatlerEkrani({super.key, required this.makine});

  // Makine 1 secilince 1001 slotu gorunecek sekilde ornek slotlar
  List> _slotlariGetir(int makineId) {
    if (makineId == 1) {
      return [
        {
          'slotId': 1001,
          'makineId': 1,
          'baslangic': '10:00',
          'bitis': '11:00',
          'durum': 'MUSAIT',
        },
        {
          'slotId': 1002,
          'makineId': 1,
          'baslangic': '11:00',
          'bitis': '12:00',
          'durum': 'MUSAIT',
        },
      ];
    }
    return [
      {
        'slotId': 2001,
        'makineId': makineId,
        'baslangic': '14:00',
        'bitis': '15:00',
        'durum': 'MUSAIT',
      },
    ];
  }

  void _onaylaVeGit(BuildContext context, Map<String, dynamic> slot) {
    final yeniKayit = {
      'id': 501,
      'slotId': slot['slotId'],
      'makineId': makine.id,
      'makineAd': makine.ad,
      'baslangic': slot['baslangic'],
      'bitis': slot['bitis'],
      'durum': 'ONAYLANDI',
    };

    RezervasyonDeposu.ekle(yeniKayit);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RezervasyonlarimEkrani()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slotlar = _slotlariGetir(makine.id);

    return Scaffold(
      appBar: AppBar(title: Text('${makine.ad} - Bos Saatler')),
      body: ListView.builder(
        itemCount: slotlar.length,
        itemBuilder: (context, index) {
          final slot = slotlar[index];
          return ListTile(
            title: Text('Slot #${slot['slotId']} • ${slot['baslangic']}–${slot['bitis']}'),
            subtitle: Text('Durum: ${slot['durum']}'),
            trailing: ElevatedButton(
              child: const Text('Onayla'),
              onPressed: () => _onaylaVeGit(context, slot),
            ),
          );
        },
      ),
    );
  }
}
