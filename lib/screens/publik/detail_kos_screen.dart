import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/format.dart';
import '../../data/repositories/kos_repository.dart';
import '../../providers/kos_detail_provider.dart';
import '../../widgets/state_views.dart';

/// Layar detail informasi kos dan tombol kontak WhatsApp pemilik.
class DetailKosScreen extends StatelessWidget {
  const DetailKosScreen({required this.kosId, super.key});

  final String kosId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<KosDetailProvider>(
      create: (ctx) =>
          KosDetailProvider(ctx.read<KosRepository>())..muatDetail(kosId),
      child: _DetailKosView(kosId: kosId),
    );
  }
}

class _DetailKosView extends StatelessWidget {
  const _DetailKosView({required this.kosId});

  final String kosId;

  Future<void> _hubungiWhatsApp(
    BuildContext context,
    String noWa,
    String namaKos,
  ) async {
    final nomor = FormatUtil.normalisasiWhatsApp(noWa);
    if (nomor.isEmpty) {
      _tampilkanPesan(context, 'Nomor WhatsApp pemilik tidak tersedia.');
      return;
    }

    final uri = Uri.https('wa.me', '/$nomor', {
      'text': 'Halo, saya tertarik dengan kos $namaKos di KosFinder.',
    });

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!berhasil && context.mounted) {
        _tampilkanPesan(
          context,
          'Tidak dapat membuka WhatsApp. Pastikan WhatsApp terpasang.',
        );
      }
    } catch (_) {
      if (context.mounted) {
        _tampilkanPesan(
          context,
          'Tidak dapat membuka WhatsApp. Pastikan WhatsApp terpasang.',
        );
      }
    }
  }

  void _tampilkanPesan(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosDetailProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kos')),
      body: switch (provider.status) {
        DetailStatus.initial || DetailStatus.loading => const LoadingView(),
        DetailStatus.notFound => const EmptyView(
            pesan: 'Kos tidak ditemukan.',
          ),
        DetailStatus.error => ErrorView(
            pesan: provider.errorMessage ?? 'Gagal memuat detail kos.',
            onCobaLagi: () => provider.muatDetail(kosId),
          ),
        DetailStatus.loaded => RefreshIndicator(
            onRefresh: () => provider.muatDetail(kosId),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  provider.kos!.nama,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${provider.kos!.area} • Kos ${_kapital(provider.kos!.tipe)}',
                ),
                const SizedBox(height: 12),
                Text(
                  '${FormatUtil.rupiah(provider.kos!.hargaDasar)} / bulan',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(provider.kos!.labelKetersediaan),
                const Divider(height: 24),
                const Text(
                  'Alamat',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(provider.kos!.alamat),
                const SizedBox(height: 16),
                const Text(
                  'Fasilitas',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (provider.kos!.fasilitas.isEmpty)
                  const Text('Belum ada fasilitas tercatat.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: provider.kos!.fasilitas
                        .map((f) => Chip(label: Text(f)))
                        .toList(),
                  ),
                if (provider.kos!.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(provider.kos!.deskripsi),
                ],
                const SizedBox(height: 16),
                Text('Pemilik: ${provider.kos!.namaPemilik}'),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _hubungiWhatsApp(
                    context,
                    provider.kos!.noWhatsapp,
                    provider.kos!.nama,
                  ),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Hubungi via WhatsApp'),
                ),
              ],
            ),
          ),
      },
    );
  }

  String _kapital(String teks) {
    if (teks.isEmpty) return teks;
    return teks[0].toUpperCase() + teks.substring(1);
  }
}
