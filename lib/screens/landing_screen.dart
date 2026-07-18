import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import '../widgets/logo.dart';
import 'auth_screen.dart';
import 'splash_screen.dart' show OnboardingScreen;
import 'worker_profile_screen.dart';

Uint8List base64ImageBytes(String b64) => base64Decode(b64);

/// Renders an image from an asset path ('assets/…'), a URL ('http…'),
/// or a base64 string — with a themed fallback if anything fails.
Widget fxImage(String src, {BoxFit fit = BoxFit.cover}) {
  Widget fallback(BuildContext _, Object __, StackTrace? ___) => Container(
        color: FxColors.forest.withOpacity(.12),
        child: const Center(
            child:
                Icon(Icons.handyman_rounded, size: 44, color: FxColors.forest)),
      );
  if (src.startsWith('assets/')) {
    return Image.asset(src, fit: fit, errorBuilder: fallback);
  }
  if (src.startsWith('http')) {
    return Image.network(src, fit: fit, errorBuilder: fallback);
  }
  try {
    return Image.memory(base64ImageBytes(src), fit: fit, errorBuilder: fallback);
  } catch (_) {
    return fallback(
        // ignore: cast_from_null_always_fails
        null as dynamic, Object(), null);
  }
}

/// Public home page — the first thing visitors see. Browse workers, reviews,
/// recent completed jobs and categories. Booking requires signing in.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});
  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  String _query = '';
  String _category = 'All';

  void _signIn() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const AuthScreen()));

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);

    var workers = app.workers;
    if (_category != 'All') {
      workers = workers.where((w) => w.categories.contains(_category)).toList();
    }
    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      workers = workers
          .where((w) =>
              w.name.toLowerCase().contains(q) ||
              w.location.toLowerCase().contains(q) ||
              w.categories.any((c) => c.toLowerCase().contains(q)))
          .toList();
    }

    return Scaffold(
      body: Column(
        children: [
          const KenteStrip(height: 6),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  const FxLogo(size: 40, dark: false),
                  const SizedBox(width: 10),
                  Text('FixIt', style: theme.textTheme.displaySmall),
                  const Spacer(),
                  const LiveClock(compact: true),
                  const SizedBox(width: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 18)),
                    onPressed: _signIn,
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // ── Hero ──
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [FxColors.ink, Color(0xFF2A2115)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Trusted hands for\nevery fix.',
                          style: theme.textTheme.displayLarge
                              ?.copyWith(color: Colors.white, height: 1.1)),
                      const SizedBox(height: 10),
                      Text(
                          'Verified workers. Escrow-protected payments. Evidence-based disputes. Ghana\'s safest way to hire skilled work.',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.white70, height: 1.5)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                                onPressed: _signIn,
                                child: const Text('Hire a worker')),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white54)),
                              onPressed: _signIn,
                              child: const Text('Work & earn'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const OnboardingScreen())),
                          child: const Text('How FixIt protects you →',
                              style: TextStyle(color: FxColors.gold)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: const [
                    Expanded(child: _Stat('1,200+', 'Verified workers')),
                    Expanded(child: _Stat('GHS 2.4M', 'Escrow protected')),
                    Expanded(child: _Stat('4.8★', 'Avg rating')),
                  ],
                ),
                const SizedBox(height: 22),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search worker, skill or area…',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kCategories.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = i == 0 ? 'All' : kCategories[i - 1];
                      return ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Top verified workers',
                        style: theme.textTheme.headlineMedium),
                    StatusPill('${workers.length} found', FxColors.forest),
                  ],
                ),
                const SizedBox(height: 12),
                if (workers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('No workers match that search yet.',
                        style: theme.textTheme.bodyMedium),
                  )
                else
                  ...workers.map((w) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PublicWorkerCard(worker: w),
                      )),
                const SizedBox(height: 22),
                Text('Recently completed jobs',
                    style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text('Real work, delivered through escrow.',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                ...app.posts.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: PostCard(post: p),
                    )),
                const SizedBox(height: 10),
                Center(
                  child: Column(
                    children: [
                      const AdinkraMark(size: 44),
                      const SizedBox(height: 8),
                      Text('FixIt · Accra, Ghana 🇬🇭',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurface.withOpacity(.5))),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value,
            style:
                theme.textTheme.headlineMedium?.copyWith(color: FxColors.forest)),
        Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}

class _PublicWorkerCard extends StatelessWidget {
  final FxUser worker;
  const _PublicWorkerCard({required this.worker});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = context.read<AppState>();
    final reviews = app.reviewsFor(worker.id);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => WorkerProfileScreen(workerId: worker.id))),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        child: Row(
          children: [
            WorkerAvatar(worker: worker, radius: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                          child:
                              Text(worker.name, style: theme.textTheme.titleLarge)),
                      const SizedBox(width: 6),
                      if (worker.idVerified)
                        const Icon(Icons.verified_rounded,
                            size: 18, color: FxColors.forest),
                    ],
                  ),
                  Text('${worker.categories.join(' · ')} — ${worker.location}',
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: FxColors.goldDeep),
                      Text(
                          ' ${worker.rating.toStringAsFixed(1)}  ·  ${worker.jobsDone} jobs  ·  ${reviews.length} reviews',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

/// Avatar that shows an uploaded photo if present, else initials.
class WorkerAvatar extends StatelessWidget {
  final FxUser worker;
  final double radius;
  const WorkerAvatar({super.key, required this.worker, this.radius = 26});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photo = worker.photoB64;
    if (photo != null && photo.isNotEmpty) {
      return CircleAvatar(
          radius: radius, backgroundImage: MemoryImage(base64ImageBytes(photo)));
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: FxColors.forest.withOpacity(.15),
      child: Text(worker.name.substring(0, 1),
          style: theme.textTheme.titleLarge?.copyWith(color: FxColors.forest)),
    );
  }
}

class PostCard extends StatelessWidget {
  final WorkPost post;
  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = context.watch<AppState>();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.imageUrl != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: fxImage(post.imageUrl!),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(post.title, style: theme.textTheme.titleLarge)),
                    StatusPill(post.category, FxColors.forest),
                  ],
                ),
                const SizedBox(height: 6),
                Text(post.caption,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Flexible(
                      child: Text('${post.workerName} · ${post.area}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => app.likePost(post),
                      child: Row(
                        children: [
                          const Icon(Icons.favorite_rounded,
                              size: 18, color: FxColors.flagRed),
                          Text(' ${post.likes}', style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(DateFormat('d MMM').format(post.at),
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
