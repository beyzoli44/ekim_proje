import 'package:material_ui/material_ui.dart';

class UygulamaImzasi extends StatelessWidget {
  const UygulamaImzasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const IslemIkonu(Icons.local_laundry_service_outlined, boyut: 35),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'Yurt Çamaşırhane',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}

class EkranAlani extends StatelessWidget {
  final Widget icerik;
  final String? baslik;
  final String? aciklama;

  const EkranAlani({
    super.key,
    required this.icerik,
    this.baslik,
    this.aciklama,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (baslik case final metin?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: EkranBasligi(metin, aciklama: aciklama),
                ),
              Expanded(child: icerik),
            ],
          ),
        ),
      ),
    );
  }
}

class EkranBasligi extends StatelessWidget {
  final String baslik;
  final String? aciklama;

  const EkranBasligi(this.baslik, {super.key, this.aciklama});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(baslik, style: tema.textTheme.headlineLarge),
        ),
        if (aciklama case final metin?) ...[
          const SizedBox(height: 8),
          Text(
            metin,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class IslemIkonu extends StatelessWidget {
  final IconData ikon;
  final double boyut;
  final Color? renk;
  final Color? zemin;

  const IslemIkonu(
    this.ikon, {
    super.key,
    this.boyut = 44,
    this.renk,
    this.zemin,
  });

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Container(
      width: boyut,
      height: boyut,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: zemin ?? renkler.primaryContainer,
        borderRadius: BorderRadius.circular(boyut / 4),
      ),
      child: Icon(ikon, size: boyut * .51, color: renk ?? renkler.primary),
    );
  }
}

class DurumEtiketi extends StatelessWidget {
  final String metin;
  final Color renk;

  const DurumEtiketi(this.metin, {super.key, required this.renk});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              metin,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: renk, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bir kaydın işlem düğmesini yer olduğunda aynı satırda gösterir.
class KayitSatiri extends StatelessWidget {
  final IconData ikon;
  final Widget icerik;
  final Widget? islem;

  const KayitSatiri({
    super.key,
    required this.ikon,
    required this.icerik,
    this.islem,
  });

  @override
  Widget build(BuildContext context) {
    final islem = this.islem;
    final satir = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IslemIkonu(ikon),
        const SizedBox(width: 12),
        Expanded(child: icerik),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, alan) {
          if (islem == null) return satir;
          final buyukYazi = MediaQuery.textScalerOf(context).scale(14) > 18;
          if (alan.maxWidth < 290 || buyukYazi) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [satir, const SizedBox(height: 12), islem],
            );
          }
          return Row(
            children: [
              Expanded(child: satir),
              const SizedBox(width: 12),
              islem,
            ],
          );
        },
      ),
    );
  }
}

/// Girişte kısa bir kez çalışır ve azaltılmış hareket ayarına uyar.
class GirisHareketi extends StatelessWidget {
  final Widget child;

  const GirisHareketi({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, deger, child) => Transform.translate(
        offset: Offset(0, (1 - deger) * 10),
        child: Opacity(opacity: .55 + deger * .45, child: child),
      ),
    );
  }
}

/// Çamaşır makinesinin kapağından esinlenen dekoratif çizim.
class TamburDeseni extends CustomPainter {
  const TamburDeseni();

  @override
  void paint(Canvas canvas, Size size) {
    final birim = size.shortestSide;
    final merkez = Offset(size.width * .72, size.height * .38);
    final cizgi = Paint()
      ..color = const Color(0xFF82BD9E).withValues(alpha: .35)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final oran in [.24, .29, .34, .44, .53, .68]) {
      canvas.drawCircle(merkez, birim * oran, cizgi);
    }

    final yaricap = birim * .24;
    final kapak = Rect.fromCircle(center: merkez, radius: yaricap);
    canvas.save();
    canvas.clipPath(Path()..addOval(kapak));
    final su = Path()
      ..moveTo(kapak.left, merkez.dy + yaricap * .13)
      ..cubicTo(
        merkez.dx - yaricap * .33,
        merkez.dy - yaricap * .5,
        merkez.dx + yaricap * .27,
        merkez.dy + yaricap * .63,
        kapak.right,
        merkez.dy - yaricap * .13,
      )
      ..lineTo(kapak.right, kapak.bottom)
      ..lineTo(kapak.left, kapak.bottom)
      ..close();
    canvas.drawPath(su, Paint()..color = const Color(0xFF5B9879));
    canvas.restore();
    canvas.drawCircle(merkez, yaricap, cizgi);
  }

  @override
  bool shouldRepaint(TamburDeseni oldDelegate) => false;
}
