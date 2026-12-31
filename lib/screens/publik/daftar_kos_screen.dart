import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/format.dart';
import '../../data/models/kos.dart';
import '../../providers/kos_list_provider.dart';
import '../../widgets/state_views.dart';
import 'about_screen.dart';
import 'detail_kos_screen.dart';

/// Layar utama pencari kos tanpa login.
class DaftarKosScreen extends StatefulWidget {
  const DaftarKosScreen({super.key});

  @override
  State<DaftarKosScreen> createState() => _DaftarKosScreenState();
}

class _DaftarKosScreenState extends State<DaftarKosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<KosListProvider>();
      if (provider.status == LoadStatus.initial) {
        provider.muatAwal();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosListProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            tooltip: 'Tentang aplikasi',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: switch (provider.status) {
        LoadStatus.initial || LoadStatus.loading => const LoadingView(),
        LoadStatus.empty => EmptyView(
            pesan: 'Belum ada kos tersedia saat ini.',
            labelAksi: 'Muat ulang',
            onAksi: provider.segarkan,
          ),
        LoadStatus.error => ErrorView(
            pesan: provider.errorMessage ?? 'Gagal memuat daftar kos.',
            onCobaLagi: provider.muatAwal,
          ),
        LoadStatus.loaded => RefreshIndicator(
            onRefresh: provider.segarkan,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.items.length + (provider.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == provider.items.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: OutlinedButton(
                        onPressed:
                            provider.isLoadingMore ? null : provider.muatLagi,
                        child: provider.isLoadingMore
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Muat lagi'),
                      ),
                    ),
                  );
                }

                final kos = provider.items[index];
                return _KosCard(
                  kos: kos,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DetailKosScreen(kosId: kos.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
      },
    );
  }
}

class _KosCard extends StatelessWidget {
  const _KosCard({required this.kos, required this.onTap});

  final KosRingkas kos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tipeLabel = _kapitalAwal(kos.tipe);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          kos.nama,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${kos.area} • Kos $tipeLabel'),
              const SizedBox(height: 4),
              Text(
                '${FormatUtil.rupiah(kos.hargaDasar)} / bulan',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(kos.labelKetersediaan),
            ],
          ),
        ),
      ),
    );
  }

  String _kapitalAwal(String teks) {
    if (teks.isEmpty) return teks;
    return teks[0].toUpperCase() + teks.substring(1);
  }
}
