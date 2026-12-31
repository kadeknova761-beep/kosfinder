import 'package:flutter/material.dart';

/// Tampilan seragam saat memuat data.
class LoadingView extends StatelessWidget {
  const LoadingView({
    this.pesan = 'Memuat data...',
    super.key,
  });

  final String pesan;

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
            Text(pesan, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Tampilan seragam saat data kosong.
class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.pesan,
    this.labelAksi,
    this.onAksi,
    super.key,
  });

  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            if (labelAksi != null && onAksi != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onAksi,
                child: Text(labelAksi!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tampilan seragam saat operasi jaringan gagal dengan tombol Coba lagi.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.pesan,
    required this.onCobaLagi,
    super.key,
  });

  final String pesan;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 48),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onCobaLagi,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
