import 'package:flutter/material.dart';
import 'makine/makine_listesi.dart';

void main() {
  runApp(const RezervasyonUygulamasi());
}

class RezervasyonUygulamasi extends StatelessWidget {
  const RezervasyonUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rezervasyon Ekranlari',
      theme: ThemeData(useMaterial3: true),
      home: const MakineListesiEkrani(),
    );
  }
}
