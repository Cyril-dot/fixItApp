import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'jobs_screens.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final isWorker = app.currentUser?.role == UserRole.worker;
    final ghs = NumberFormat.currency(symbol: 'GHS ', decimalDigits: 2);
    final relevant = isWorker ? app.myJobsAsWorker : app.myJobsAsClient;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Wallet & escrow', style: theme.textTheme.displayMedium),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [FxColors.forest, FxColors.forestBright],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isWorker ? 'Available balance' : 'Held in escrow',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(
                  ghs.format(isWorker ? app.walletBalance : app.escrowHeld),
                  style: theme.textTheme.displayMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.shield_rounded, color: FxColors.gold, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isWorker
                            ? 'Escrow in progress: ${ghs.format(app.escrowHeld)} — released when clients approve.'
                            : 'Escrow funds are held separately from FixIt\'s own accounts and released only on your approval.',
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isWorker) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Withdrawal to Mobile Money requested (demo). Funds arrive within 24 hours.'))),
              icon: const Icon(Icons.arrow_circle_down_rounded),
              label: const Text('Withdraw to Mobile Money'),
            ),
          ],
          const SizedBox(height: 24),
          Text('Transactions', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          if (relevant.isEmpty)
            Text('Escrow movements for your jobs will appear here.',
                style: theme.textTheme.bodyMedium)
          else
            ...relevant.map((j) {
              final (icon, color, label) = switch (j.escrow) {
                EscrowStatus.released => (
                    Icons.check_circle_rounded, FxColors.success,
                    isWorker ? '+ GHS ${j.workerPayout.toStringAsFixed(2)} received' : 'Released to ${j.workerName ?? 'worker'}'),
                EscrowStatus.disputed => (
                    Icons.pause_circle_rounded, FxColors.flagRed, 'Frozen — dispute in review'),
                _ => (Icons.lock_rounded, FxColors.forest, 'GHS ${j.budget.toStringAsFixed(2)} in escrow'),
              };
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => JobDetailScreen(jobId: j.id))),
                  tileColor: theme.colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: theme.colorScheme.outline),
                  ),
                  leading: Icon(icon, color: color),
                  title: Text(j.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(label),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              );
            }),
        ],
      ),
    );
  }
}
