import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../l10n/app_localizations.dart';

/// Send to Device (PRD A8 / Journey 3). Phase 1 shows the steps; the real
/// Bluetooth flow plugs in through [DeviceSyncService] in Phase 2.
class SendToDeviceScreen extends ConsumerWidget {
  const SendToDeviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final supported = ref.watch(deviceSyncServiceProvider).isSupported;
    final theme = Theme.of(context);
    final steps = [
      (Icons.bluetooth_searching_rounded, l10n.deviceStep1),
      (Icons.phonelink_ring_rounded, l10n.deviceStep2),
      (Icons.send_rounded, l10n.deviceStep3),
      (Icons.notifications_active_rounded, l10n.deviceStep4),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sendToDevice)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            Icons.speaker_rounded,
            size: 110,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          if (!supported)
            Card(
              color: Colors.amber.shade100,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.construction_rounded, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.deviceComingSoon,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          for (final (i, (icon, text)) in steps.indexed)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(icon, size: 30),
              ),
              title: Text('${i + 1}. $text', style: theme.textTheme.bodyLarge),
            ),
        ],
      ),
    );
  }
}
