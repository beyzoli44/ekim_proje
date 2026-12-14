import 'package:material_ui/material_ui.dart';

class YuklemeDurumu extends StatelessWidget {
  final String mesaj;

  const YuklemeDurumu({super.key, required this.mesaj});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              mesaj,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class BosListeDurumu extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String? aciklama;
  final VoidCallback? onYenile;

  const BosListeDurumu({
    super.key,
    required this.ikon,
    required this.baslik,
    this.aciklama,
    this.onYenile,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              baslik,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            if (aciklama != null) ...[
              const SizedBox(height: 8),
              Text(
                aciklama!,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (onYenile != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onYenile,
                icon: const Icon(Icons.refresh),
                label: const Text('Yenile'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HataDurumu extends StatelessWidget {
  final String mesaj;
  final bool baglantiHatasiMi;
  final VoidCallback onTekrarDene;

  const HataDurumu({
    super.key,
    required this.mesaj,
    required this.onTekrarDene,
    this.baglantiHatasiMi = false,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              baglantiHatasiMi ? Icons.wifi_off : Icons.error_outline,
              size: 56,
              color: tema.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              mesaj,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onTekrarDene,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}
