import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'worker_profile_screen.dart';

final _ghs = NumberFormat.currency(symbol: 'GHS ', decimalDigits: 0);

Color statusColor(JobStatus s) => switch (s) {
      JobStatus.posted => FxColors.forest,
      JobStatus.accepted => FxColors.goldDeep,
      JobStatus.inProgress => FxColors.goldDeep,
      JobStatus.completed || JobStatus.underReview => FxColors.forestBright,
      JobStatus.closed => FxColors.success,
      JobStatus.disputed => FxColors.flagRed,
    };

String statusLabel(JobStatus s) => switch (s) {
      JobStatus.posted => 'Open',
      JobStatus.accepted => 'Accepted',
      JobStatus.inProgress => 'In progress',
      JobStatus.completed => 'Completed',
      JobStatus.underReview => 'Awaiting release',
      JobStatus.closed => 'Closed',
      JobStatus.disputed => 'In dispute',
    };

class JobCard extends StatelessWidget {
  final Job job;
  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => JobDetailScreen(jobId: job.id))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: job.type == JobType.emergency
                  ? FxColors.flagRed.withOpacity(.5)
                  : theme.colorScheme.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (job.type == JobType.emergency) ...[
                  const Icon(Icons.bolt_rounded, color: FxColors.flagRed, size: 18),
                  const SizedBox(width: 4),
                ],
                Expanded(child: Text(job.title, style: theme.textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
                StatusPill(statusLabel(job.status), statusColor(job.status)),
              ],
            ),
            const SizedBox(height: 8),
            Text(job.description,
                maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.place_rounded, size: 15, color: theme.colorScheme.onSurface.withOpacity(.5)),
                const SizedBox(width: 4),
                Text(job.area, style: theme.textTheme.bodySmall),
                const SizedBox(width: 12),
                Icon(Icons.category_rounded, size: 15, color: theme.colorScheme.onSurface.withOpacity(.5)),
                const SizedBox(width: 4),
                Text(job.category, style: theme.textTheme.bodySmall),
                const Spacer(),
                Text(_ghs.format(job.budget),
                    style: theme.textTheme.titleLarge?.copyWith(color: FxColors.forest)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WorkerCard extends StatelessWidget {
  final FxUser worker;
  const WorkerCard({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: FxColors.forest.withOpacity(.15),
            child: Text(worker.name.substring(0, 1),
                style: theme.textTheme.titleLarge?.copyWith(color: FxColors.forest)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(worker.name, style: theme.textTheme.titleLarge)),
                    const SizedBox(width: 6),
                    if (worker.idVerified)
                      const Icon(Icons.verified_rounded, size: 18, color: FxColors.forest),
                  ],
                ),
                Text('${worker.categories.join(' · ')} — ${worker.location}',
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: FxColors.goldDeep),
                    Text(' ${worker.rating}  ·  ${worker.jobsDone} jobs',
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

class WorkersDirectoryScreen extends StatelessWidget {
  const WorkersDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workers = context.watch<AppState>().workers;
    return KenteScaffold(
      appBar: AppBar(title: const Text('Verified workers')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: workers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => WorkerProfileScreen(workerId: workers[i].id))),
          child: WorkerCard(worker: workers[i]),
        ),
      ),
    );
  }
}

class MyJobsScreen extends StatelessWidget {
  const MyJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final jobs = app.myJobsAsClient;
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('My jobs', style: theme.textTheme.displayMedium),
          const SizedBox(height: 16),
          if (jobs.isEmpty)
            Text('Jobs you post will appear here with their escrow status.',
                style: theme.textTheme.bodyMedium)
          else
            ...jobs.map((j) =>
                Padding(padding: const EdgeInsets.only(bottom: 12), child: JobCard(job: j))),
        ],
      ),
    );
  }
}

class BrowseJobsScreen extends StatefulWidget {
  const BrowseJobsScreen({super.key});
  @override
  State<BrowseJobsScreen> createState() => _BrowseJobsScreenState();
}

class _BrowseJobsScreenState extends State<BrowseJobsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final categories = ['All', ...{for (final j in app.openJobs) j.category}];
    final jobs = _filter == 'All'
        ? app.openJobs
        : app.openJobs.where((j) => j.category == _filter).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Find jobs', style: theme.textTheme.displayMedium),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = categories[i];
                return ChoiceChip(
                  label: Text(c),
                  selected: _filter == c,
                  selectedColor: FxColors.gold.withOpacity(.3),
                  onSelected: (_) => setState(() => _filter = c),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (jobs.isEmpty)
            Text('No open jobs in this category right now.', style: theme.textTheme.bodyMedium)
          else
            ...jobs.map((j) =>
                Padding(padding: const EdgeInsets.only(bottom: 12), child: JobCard(job: j))),
        ],
      ),
    );
  }
}

// ═══════════════════ JOB DETAIL — the escrow state machine ═══════════════════

class JobDetailScreen extends StatelessWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final job = app.jobs.firstWhere((j) => j.id == jobId);
    final theme = Theme.of(context);
    final me = app.currentUser!;
    final isClient = me.role == UserRole.client;
    final isMineAsWorker = job.workerId == me.id;
    final chatReady = job.workerId != null && app.chatUnlocked(job);

    return KenteScaffold(
      appBar: AppBar(title: Text(job.type == JobType.emergency ? 'Emergency job' : 'Job details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(child: Text(job.title, style: theme.textTheme.displaySmall)),
              StatusPill(statusLabel(job.status), statusColor(job.status)),
            ],
          ),
          const SizedBox(height: 10),
          Text(job.description, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 18),
          _EscrowCard(job: job),
          const SizedBox(height: 14),
          _InfoRow(icon: Icons.place_rounded, label: 'Location', value: job.area),
          _InfoRow(icon: Icons.category_rounded, label: 'Category', value: job.category),
          _InfoRow(icon: Icons.person_rounded, label: 'Client', value: job.clientName),
          if (job.workerName != null)
            _InfoRow(icon: Icons.engineering_rounded, label: 'Worker', value: job.workerName!),
          _InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Posted',
              value: DateFormat('d MMM, h:mm a').format(job.createdAt)),
          const SizedBox(height: 18),
          if (job.evidenceNotes.isNotEmpty) ...[
            Text('Work evidence', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 10),
            ...job.evidenceNotes.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.colorScheme.outline),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.photo_camera_rounded, size: 18, color: FxColors.forest),
                        const SizedBox(width: 10),
                        Expanded(child: Text(e)),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 10),
          ],
          if (chatReady)
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => ChatScreen(jobId: job.id))),
              icon: const Icon(Icons.chat_rounded),
              label: const Text('Open protected chat'),
            ),
          const SizedBox(height: 10),
          ..._actions(context, app, job, isClient, isMineAsWorker),
        ],
      ),
    );
  }

  List<Widget> _actions(
      BuildContext context, AppState app, Job job, bool isClient, bool isMineAsWorker) {
    final w = <Widget>[];
    void snack(String m) =>
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

    if (!isClient && job.status == JobStatus.posted) {
      final verified = app.currentUser!.idVerified;
      w.add(FilledButton.icon(
        icon: const Icon(Icons.handshake_rounded),
        onPressed: verified
            ? () {
                app.acceptJob(job);
                snack('Job accepted. Chat is now unlocked — escrow is already funded.');
              }
            : () => snack('Complete your ID verification to accept paid jobs.'),
        label: Text(verified ? 'Accept this job' : 'Verify to accept jobs'),
      ));
    }
    if (isMineAsWorker && job.status == JobStatus.accepted) {
      w.add(FilledButton.icon(
        icon: const Icon(Icons.play_arrow_rounded),
        onPressed: () {
          app.startJob(job);
          snack('Job started. Timestamp recorded.');
        },
        label: const Text('Mark job started'),
      ));
    }
    if (isMineAsWorker && job.status == JobStatus.inProgress) {
      w.add(OutlinedButton.icon(
        icon: const Icon(Icons.add_a_photo_rounded),
        onPressed: () => _addEvidence(context, app, job),
        label: const Text('Add work evidence'),
      ));
      w.add(const SizedBox(height: 10));
      w.add(FilledButton.icon(
        icon: const Icon(Icons.check_circle_rounded),
        onPressed: job.evidenceNotes.isEmpty
            ? () => snack('Upload at least one piece of work evidence before completing.')
            : () {
                app.markComplete(job);
                snack('Marked complete. Client has 48 hours to review before auto-release.');
              },
        label: const Text('Mark job complete'),
      ));
    }
    if (isClient && job.status == JobStatus.underReview && job.clientId == app.currentUser!.id) {
      w.add(FilledButton.icon(
        icon: const Icon(Icons.lock_open_rounded),
        onPressed: () async {
          app.releasePayment(job);
          snack('Payment released — GHS ${job.workerPayout.toStringAsFixed(0)} sent to ${job.workerName} (10% platform fee deducted).');
          await _reviewSheet(context, app, job);
        },
        label: const Text('Approve and release payment'),
      ));
      w.add(const SizedBox(height: 10));
      w.add(OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: FxColors.flagRed),
        icon: const Icon(Icons.report_problem_rounded),
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => RaiseDisputeScreen(jobId: job.id))),
        label: const Text('Raise a dispute'),
      ));
    }
    if (job.status == JobStatus.disputed) {
      final d = app.disputes.where((d) => d.jobId == job.id).firstOrNull;
      if (d != null) {
        w.add(OutlinedButton.icon(
          icon: const Icon(Icons.gavel_rounded),
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => DisputeDetailScreen(disputeId: d.id))),
          label: const Text('View dispute status'),
        ));
      }
    }
    return w;
  }

  void _addEvidence(BuildContext context, AppState app, Job job) {
    final c = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add work evidence', style: Theme.of(ctx).textTheme.displaySmall),
            const SizedBox(height: 8),
            const Text('Describe the photo you would attach (before / during / after). '
                'Evidence protects you if a dispute is raised.'),
            const SizedBox(height: 14),
            TextField(
                controller: c,
                decoration:
                    const InputDecoration(labelText: 'Evidence note', hintText: 'e.g. After — new pipe sealed, no leaks')),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (c.text.trim().length < 5) return;
                app.addEvidence(job, c.text.trim());
                Navigator.pop(ctx);
              },
              child: const Text('Attach evidence'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reviewSheet(BuildContext context, AppState app, Job job) async {
    int stars = 5;
    final attrs = <String>{};
    final comment = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rate this worker', style: Theme.of(ctx).textTheme.displaySmall),
              const SizedBox(height: 14),
              Row(
                children: List.generate(5, (i) => IconButton(
                      onPressed: () => setSheet(() => stars = i + 1),
                      icon: Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: FxColors.goldDeep, size: 34),
                    )),
              ),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: ['Communication', 'Quality', 'Punctuality', 'Professionalism']
                    .map((a) => FilterChip(
                          label: Text(a),
                          selected: attrs.contains(a),
                          onSelected: (_) =>
                              setSheet(() => attrs.contains(a) ? attrs.remove(a) : attrs.add(a)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: comment,
                decoration: const InputDecoration(
                    labelText: 'Say a word about the work (optional)'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: () {
                    app.addReview(
                        job,
                        stars.toDouble(),
                        comment.text.trim().isEmpty
                            ? '${attrs.isEmpty ? 'Great work' : attrs.join(', ')} — released through escrow.'
                            : comment.text.trim());
                    Navigator.pop(ctx);
                  },
                  child: const Text('Publish review')),
            ],
          ),
        ),
      ),
    );
  }
}

class _EscrowCard extends StatelessWidget {
  final Job job;
  const _EscrowCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color, icon) = switch (job.escrow) {
      EscrowStatus.funded => ('Escrow funded — payment protected', FxColors.forest, Icons.lock_rounded),
      EscrowStatus.released => ('Escrow released to worker', FxColors.success, Icons.lock_open_rounded),
      EscrowStatus.disputed => ('Escrow frozen — dispute in review', FxColors.flagRed, Icons.pause_circle_rounded),
      _ => ('Escrow pending', FxColors.goldDeep, Icons.hourglass_top_rounded),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.titleLarge?.copyWith(color: color)),
                const SizedBox(height: 2),
                Text(
                    '${_ghs.format(job.budget)} total · worker receives ${_ghs.format(job.workerPayout)} after 10% fee',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurface.withOpacity(.5)),
          const SizedBox(width: 10),
          Text('$label: ', style: theme.textTheme.bodyMedium),
          Expanded(
              child: Text(value,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

// ═══════════════════════════════ CHAT ═══════════════════════════════

class ChatScreen extends StatefulWidget {
  final String jobId;
  const ChatScreen({super.key, required this.jobId});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _c = TextEditingController();
  final _scroll = ScrollController();

  void _send(AppState app, Job job) {
    final text = _c.text.trim();
    if (text.isEmpty) return;
    final warning = app.sendMessage(job, text);
    if (warning != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: FxColors.flagRed, content: Text(warning)));
      return;
    }
    _c.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final job = app.jobs.firstWhere((j) => j.id == widget.jobId);
    final msgs = app.messagesFor(job.id);
    final me = app.currentUser!.id;
    final theme = Theme.of(context);
    final other = me == job.clientId ? (job.workerName ?? 'Worker') : job.clientName;

    return KenteScaffold(
      appBar: AppBar(title: Text(other)),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FxColors.forest.withOpacity(.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_rounded, size: 18, color: FxColors.forest),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This chat is private. It is only reviewed by Trust & Safety if a dispute or report is raised.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: msgs.length,
              itemBuilder: (_, i) {
                final m = msgs[i];
                final mine = m.senderId == me;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints:
                        BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .74),
                    decoration: BoxDecoration(
                      color: mine ? FxColors.gold : theme.colorScheme.surface,
                      border: mine ? null : Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(mine ? 16 : 4),
                        bottomRight: Radius.circular(mine ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(m.text,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: mine ? FxColors.ink : null)),
                        Text(DateFormat('h:mm a').format(m.at),
                            style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                                color: (mine ? FxColors.ink : theme.colorScheme.onSurface)
                                    .withOpacity(.5))),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _c,
                      decoration: const InputDecoration(hintText: 'Write a message…'),
                      onSubmitted: (_) => _send(app, job),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                        backgroundColor: FxColors.gold, foregroundColor: FxColors.ink),
                    onPressed: () => _send(app, job),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════ DISPUTES ═══════════════════════════════

class RaiseDisputeScreen extends StatefulWidget {
  final String jobId;
  const RaiseDisputeScreen({super.key, required this.jobId});
  @override
  State<RaiseDisputeScreen> createState() => _RaiseDisputeScreenState();
}

class _RaiseDisputeScreenState extends State<RaiseDisputeScreen> {
  final _formKey = GlobalKey<FormState>();
  String _reason = 'Work not completed';
  final _desc = TextEditingController();
  static const _reasons = [
    'Work not completed',
    'Poor quality of work',
    'Damage to property',
    'Worker did not show up',
    'Overcharging / payment issue',
    'Harassment or misconduct',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KenteScaffold(
      appBar: AppBar(title: const Text('Raise a dispute')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: FxColors.flagRed.withOpacity(.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Your escrow will be frozen while Trust & Safety reviews the evidence. '
                'Decisions are evidence-based and both parties are notified at each step.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: _reason,
              decoration: const InputDecoration(labelText: 'Dispute reason'),
              items: _reasons
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => setState(() => _reason = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _desc,
              maxLines: 5,
              decoration: const InputDecoration(
                  labelText: 'Describe what happened',
                  hintText: 'Include dates, what was agreed, and what went wrong'),
              validator: (v) => (v == null || v.trim().length < 20)
                  ? 'Give at least 20 characters so the review team can act.'
                  : null,
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Evidence attached (demo). Photos, receipts and chat logs strengthen your case.'))),
              icon: const Icon(Icons.attach_file_rounded),
              label: const Text('Attach evidence'),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                final app = context.read<AppState>();
                final job = app.jobs.firstWhere((j) => j.id == widget.jobId);
                final d = app.raiseDispute(job, _reason, _desc.text.trim());
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => DisputeDetailScreen(disputeId: d.id)));
              },
              child: const Text('Submit dispute'),
            ),
          ],
        ),
      ),
    );
  }
}

class DisputeDetailScreen extends StatelessWidget {
  final String disputeId;
  const DisputeDetailScreen({super.key, required this.disputeId});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final d = app.disputes.firstWhere((x) => x.id == disputeId);
    final theme = Theme.of(context);
    const levels = [
      ('AI-assisted review', 'Automated review of chat logs, timestamps and work evidence.'),
      ('Human moderator', 'A Trust & Safety team member reviews all evidence.'),
      ('Senior Trust Officer', 'Senior review for complex or high-value cases. Final statements accepted.'),
      ('External arbitration', 'Case documented for legal or arbitration resolution.'),
    ];
    final currentIndex = d.level.index;

    return KenteScaffold(
      appBar: AppBar(title: Text('Dispute #${d.id.substring(0, 6).toUpperCase()}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(child: Text(d.reason, style: theme.textTheme.displaySmall)),
              StatusPill(d.resolved ? 'Resolved' : 'In review',
                  d.resolved ? FxColors.success : FxColors.flagRed),
            ],
          ),
          const SizedBox(height: 8),
          Text(d.description, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
          const SizedBox(height: 24),
          Text('Escalation path', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          ...List.generate(levels.length, (i) {
            final active = i == currentIndex && !d.resolved;
            final done = i < currentIndex || d.resolved;
            final color = done
                ? FxColors.success
                : active
                    ? FxColors.goldDeep
                    : theme.colorScheme.onSurface.withOpacity(.3);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon(
                          done
                              ? Icons.check_circle_rounded
                              : active
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                          color: color),
                      if (i < levels.length - 1)
                        Container(width: 2, height: 34, color: color.withOpacity(.4)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Level ${i + 1} — ${levels[i].$1}',
                            style: theme.textTheme.titleLarge?.copyWith(color: color)),
                        Text(levels[i].$2, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          if (!d.resolved) ...[
            // Demo controls to simulate the Trust & Safety flow.
            OutlinedButton.icon(
              icon: const Icon(Icons.trending_up_rounded),
              onPressed: d.level == DisputeLevel.external
                  ? null
                  : () => app.escalateDispute(d),
              label: const Text('Simulate escalation'),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              icon: const Icon(Icons.gavel_rounded),
              onPressed: () {
                app.resolveDispute(d, 'Resolved in your favour — escrow released per decision.');
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Dispute resolved. Both parties have been notified.')));
              },
              label: const Text('Simulate resolution'),
            ),
          ] else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: FxColors.success.withOpacity(.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('Outcome: ${d.outcome}', style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}
