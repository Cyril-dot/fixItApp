import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'auth_screen.dart';
import 'landing_screen.dart' show WorkerAvatar, base64ImageBytes;
import 'post_job_screen.dart';

/// Public worker profile: photo, badges, gallery of previous work,
/// video placeholders, client reviews and recently completed jobs.
/// Booking requires the visitor to sign in as a client.
class WorkerProfileScreen extends StatelessWidget {
  final String workerId;
  const WorkerProfileScreen({super.key, required this.workerId});

  void _book(BuildContext context, AppState app, FxUser worker) {
    final me = app.currentUser;
    if (me == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Sign in to book this worker — your payment stays protected in escrow.')));
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }
    if (me.role != UserRole.client) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Booking is for client accounts. Sign in as a client to hire.')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PostJobScreen(
            initialCategory:
                worker.categories.isNotEmpty ? worker.categories.first : null)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final worker = app.users.firstWhere((u) => u.id == workerId);
    final reviews = app.reviewsFor(worker.id);
    final completed = app.completedJobsOf(worker.id);
    final theme = Theme.of(context);

    return KenteScaffold(
      appBar: AppBar(title: const Text('Worker profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Header ──
          Row(
            children: [
              WorkerAvatar(worker: worker, radius: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                            child: Text(worker.name,
                                style: theme.textTheme.displaySmall)),
                        const SizedBox(width: 6),
                        if (worker.idVerified)
                          const Icon(Icons.verified_rounded,
                              color: FxColors.forest),
                      ],
                    ),
                    Text(worker.location, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: [
                        ...worker.categories
                            .map((c) => StatusPill(c, FxColors.forest)),
                        if (worker.idVerified)
                          const StatusPill('Ghana Card verified', FxColors.forestBright),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(worker.bio, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
          const SizedBox(height: 16),
          // ── Stats ──
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Row(
              children: [
                _stat(theme, '${worker.rating.toStringAsFixed(1)}★', 'Rating'),
                _divider(theme),
                _stat(theme, '${worker.jobsDone}', 'Jobs done'),
                _divider(theme),
                _stat(theme, '${reviews.length}', 'Reviews'),
                _divider(theme),
                _stat(theme, '~1h', 'Response'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.event_available_rounded),
            onPressed: () => _book(context, app, worker),
            label: Text('Book ${worker.name.split(' ').first} — escrow protected'),
          ),
          const SizedBox(height: 24),
          // ── Work gallery ──
          Text('Previous work', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 4 / 3,
            children: worker.gallery.map((g) {
              final isUrl = g.startsWith('http');
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: isUrl
                    ? Image.network(g, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _galleryFallback())
                    : Image.memory(base64ImageBytes(g), fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _galleryFallback()),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          // ── Videos ──
          Text('Work videos', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: worker.videoTitles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(worker.videoTitles[i]),
                    content: const Text(
                        'Video playback connects to your storage/CDN in production. This demo shows the gallery structure.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'))
                    ],
                  ),
                ),
                child: Container(
                  width: 170,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      FxColors.ink,
                      FxColors.forest.withOpacity(.8)
                    ]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.play_circle_fill_rounded,
                          color: FxColors.gold, size: 32),
                      Text(worker.videoTitles[i],
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // ── Recently completed ──
          if (completed.isNotEmpty) ...[
            Text('Recently completed on FixIt',
                style: theme.textTheme.headlineMedium),
            const SizedBox(height: 10),
            ...completed.take(3).map((j) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.task_alt_rounded,
                      color: FxColors.success),
                  title: Text(j.title),
                  subtitle: Text(
                      '${j.category} · ${j.area} · ${j.completedAt == null ? '' : DateFormat('d MMM').format(j.completedAt!)}'),
                )),
            const SizedBox(height: 10),
          ],
          // ── Reviews ──
          Text('Client reviews (${reviews.length})',
              style: theme.textTheme.headlineMedium),
          const SizedBox(height: 10),
          if (reviews.isEmpty)
            Text('No reviews yet — be the first to hire and rate.',
                style: theme.textTheme.bodyMedium)
          else
            ...reviews.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(r.clientName, style: theme.textTheme.titleLarge),
                          const Spacer(),
                          ...List.generate(
                              5,
                              (i) => Icon(
                                  i < r.rating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 16,
                                  color: FxColors.goldDeep)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(r.text,
                          style:
                              theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                      const SizedBox(height: 6),
                      Text(DateFormat('d MMM yyyy').format(r.at),
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                )),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _galleryFallback() => Container(
        color: FxColors.gold.withOpacity(.15),
        child: const Center(
            child:
                Icon(Icons.image_rounded, color: FxColors.goldDeep, size: 32)),
      );

  Widget _stat(ThemeData theme, String v, String l) => Expanded(
        child: Column(
          children: [
            Text(v, style: theme.textTheme.titleLarge),
            Text(l, style: theme.textTheme.bodySmall),
          ],
        ),
      );

  Widget _divider(ThemeData theme) =>
      Container(width: 1, height: 30, color: theme.colorScheme.outline);
}
