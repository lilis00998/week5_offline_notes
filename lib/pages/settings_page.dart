import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notes_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkModeAsync = ref.watch(darkModeProvider);
    final lastOpenedAsync = ref.watch(lastOpenedProvider);
    final isOffline = ref.watch(forceOfflineProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          darkModeAsync.when(
            loading: () => const ListTile(
              title: Text('Mode Gelap'),
              trailing: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (err, _) => ListTile(
              title: const Text('Mode Gelap'),
              subtitle: Text('Gagal memuat tema: $err'),
            ),
            data: (isDark) => SwitchListTile(
              title: const Text('Mode Gelap'),
              subtitle: const Text('Simpan preferensi tema perangkat'),
              value: isDark,
              onChanged: (_) {
                ref.read(darkModeProvider.notifier).toggle();
              },
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Simulasi Mode Offline'),
            subtitle: const Text('Tunda sinkronisasi catatan ke server'),
            value: isOffline,
            onChanged: (value) {
              ref.read(forceOfflineProvider.notifier).setOffline(value);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text('Terakhir Aplikasi Dibuka'),
            subtitle: Text(
              lastOpenedAsync.when(
                data: (val) => val ?? 'Belum tercatat',
                loading: () => 'Memuat...',
                error: (_, __) => 'Gagal membaca waktu',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
