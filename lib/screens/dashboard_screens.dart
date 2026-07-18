import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import '../widgets/logo.dart';
import 'jobs_screens.dart';
import 'landing_screen.dart' show PostCard;
import 'post_job_screen.dart';
import 'worker_profile_screen.dart';

class ClientDashboard extends StatelessWidget {
  const ClientDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final user = app.currentUser!;
    final active = app.myJobsAsClient
        .where((j) => j.status != JobStatus.closed)
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Greeting(name: user.name.split(' ').first, subtitle: 'What needs fixing today?'),
          const SizedBox(height: 12),
          const LiveClock(),
          const SizedBox(height: 16),
          // Hero action
          GestureDetector(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const PostJobScreen())),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [FxColors.gold, FxColors.goldDeep],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Post a job',
                            style: theme.textTheme.displaySmall?.copyWith(color: FxColors.ink)),
                        const SizedBox(height: 6),
                        Text('Fund escrow, get matched with verified workers near you.',
                            style: theme.textTheme.bodyMedium?.copyWith(color: FxColors.ink)),
                      ],
                    ),
                  ),
                  const Icon(Icons.add_circle_rounded, size: 44, color: FxColors.ink),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _QuickTile(
                  icon: Icons.bolt_rounded,
                  color: FxColors.flagRed,
                  title: 'Emergency',
                  subtitle: 'Urgent help now',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const PostJobScreen(emergency: true))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickTile(
                  icon: Icons.groups_rounded,
                  color: FxColors.forest,
                  title: 'Browse workers',
                  subtitle: 'Verified pros',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const WorkersDirectoryScreen())),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text('Active jobs', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          if (active.isEmpty)
            const _EmptyState(
                message: 'No active jobs yet. Post your first job and your payment stays protected in escrow until the work is done.')
          else
            ...active.map((j) => Padding(
                padding: const EdgeInsets.only(bottom: 12), child: JobCard(job: j))),
          const SizedBox(height: 26),
          Text('Workers near you', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Based on your area: ${user.location}', style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          ..._nearMe(app, user).map((w) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => WorkerProfileScreen(workerId: w.id))),
                child: WorkerCard(worker: w),
              ))),
          const SizedBox(height: 26),
          Text('Recently completed jobs', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          ...app.posts.take(3).map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 14), child: PostCard(post: p))),
        ],
      ),
    );
  }

  /// Simple "near me": same city keyword first, then the rest.
  List<dynamic> _nearMe(AppState app, dynamic user) {
    final area = (user.location as String).split(',').last.trim().toLowerCase();
    final near = app.workers
        .where((w) => w.location.toLowerCase().contains(area))
        .toList();
    final far = app.workers.where((w) => !near.contains(w)).toList();
    return [...near, ...far].take(4).toList();
  }
}

class WorkerDashboard extends StatelessWidget {
  const WorkerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final user = app.currentUser!;
    final mine = app.myJobsAsWorker.where((j) => j.status != JobStatus.closed).toList();
    final open = app.openJobs;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Greeting(
              name: user.name.split(' ').first,
              subtitle: user.idVerified
                  ? 'You\'re verified and visible to clients.'
                  : 'Complete verification to accept paid jobs.'),
          const SizedBox(height: 12),
          const LiveClock(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                    label: 'Wallet', value: 'GHS ${app.walletBalance.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded, color: FxColors.forest),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                    label: 'Jobs done', value: '${user.jobsDone}',
                    icon: Icons.task_alt_rounded, color: FxColors.goldDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                    label: 'Rating', value: user.rating == 0 ? '—' : user.rating.toStringAsFixed(1),
                    icon: Icons.star_rounded, color: FxColors.flagRed),
              ),
            ],
          ),
          const SizedBox(height: 26),
          if (mine.isNotEmpty) ...[
            Text('Your active jobs', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 12),
            ...mine.map((j) =>
                Padding(padding: const EdgeInsets.only(bottom: 12), child: JobCard(job: j))),
            const SizedBox(height: 26),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('New jobs for you', style: theme.textTheme.headlineMedium),
              StatusPill('${open.length} open', FxColors.forest),
            ],
          ),
          const SizedBox(height: 12),
          if (open.isEmpty)
            const _EmptyState(message: 'No open jobs right now. New jobs appear here the moment clients post them.')
          else
            ...open.map((j) =>
                Padding(padding: const EdgeInsets.only(bottom: 12), child: JobCard(job: j))),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  final String name;
  final String subtitle;
  const _Greeting({required this.name, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Akwaaba, $name', style: theme.textTheme.displayMedium),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(.65))),
            ],
          ),
        ),
        const AdinkraMark(size: 44),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _QuickTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(title, style: theme.textTheme.titleLarge),
            Text(subtitle, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleLarge),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: [
          const AdinkraMark(size: 52),
          const SizedBox(width: 16),
          Expanded(child: Text(message, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5))),
        ],
      ),
    );
  }
}
