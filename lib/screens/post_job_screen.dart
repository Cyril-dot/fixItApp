import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'auth_screen.dart' show kCategories;
import 'jobs_screens.dart';

class PostJobScreen extends StatefulWidget {
  final bool emergency;
  final String? initialCategory;
  const PostJobScreen({super.key, this.emergency = false, this.initialCategory});
  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _area = TextEditingController();
  final _budget = TextEditingController();
  late String _category = widget.initialCategory ?? kCategories.first;
  late bool _emergency = widget.emergency;

  double get _amount => double.tryParse(_budget.text) ?? 0;
  double get _surcharge => _emergency ? _amount * .05 : 0;
  double get _fee => _amount * .10;
  double get _total => _amount + _surcharge;

  void _preview() {
    if (!_formKey.currentState!.validate()) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _EscrowSheet(
        title: _title.text.trim(),
        amount: _amount,
        surcharge: _surcharge,
        fee: _fee,
        total: _total,
        emergency: _emergency,
        onConfirm: () {
          final app = context.read<AppState>();
          final job = app.postJob(
            title: _title.text.trim(),
            description: _desc.text.trim(),
            category: _category,
            area: _area.text.trim(),
            type: _emergency ? JobType.emergency : JobType.standard,
            budget: _amount,
          );
          Navigator.pop(ctx);
          Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => JobDetailScreen(jobId: job.id)));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Escrow funded and job posted. Matching workers notified.')));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KenteScaffold(
      appBar: AppBar(title: Text(_emergency ? 'Post emergency job' : 'Post a job')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_emergency)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FxColors.flagRed.withOpacity(.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: FxColors.flagRed.withOpacity(.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: FxColors.flagRed),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Emergency jobs are broadcast to nearby opted-in workers with a 5% surcharge and expedited escrow release. You have 2 emergency requests per month.',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            SwitchListTile(
              value: _emergency,
              onChanged: (v) => setState(() => _emergency = v),
              title: const Text('This is an emergency'),
              activeColor: FxColors.flagRed,
              contentPadding: EdgeInsets.zero,
            ),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                  labelText: 'Job title', hintText: 'e.g. Fix leaking kitchen sink'),
              validator: (v) =>
                  (v == null || v.trim().length < 5) ? 'Give a clear title (5+ characters).' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _desc,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: 'Describe the problem',
                  hintText: 'What is broken, where, and anything the worker should know'),
              validator: (v) => (v == null || v.trim().length < 20)
                  ? 'Describe the job in at least 20 characters — better details get better workers.'
                  : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: kCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _area,
              decoration: const InputDecoration(
                  labelText: 'Location', hintText: 'e.g. Labone, Accra'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the job location.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _budget,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Budget (GHS)', hintText: 'e.g. 350', prefixText: 'GHS '),
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null) return 'Enter a number.';
                if (n < 20) return 'Minimum job budget is GHS 20.';
                if (n > 50000) return 'For jobs above GHS 50,000, contact enterprise support.';
                return null;
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Reference photo attached (demo). Photos of the fault help workers quote accurately.'))),
              icon: const Icon(Icons.add_photo_alternate_rounded),
              label: const Text('Add photos of the issue'),
            ),
            const SizedBox(height: 20),
            if (_amount > 0)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: FxColors.forest.withOpacity(.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _row(theme, 'Job budget', 'GHS ${_amount.toStringAsFixed(2)}'),
                    if (_emergency) _row(theme, 'Emergency surcharge (5%)', 'GHS ${_surcharge.toStringAsFixed(2)}'),
                    _row(theme, 'Platform fee (10%, from worker payout)', 'GHS ${_fee.toStringAsFixed(2)}'),
                    const Divider(),
                    _row(theme, 'You fund into escrow', 'GHS ${_total.toStringAsFixed(2)}', bold: true),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _preview,
              icon: const Icon(Icons.lock_rounded),
              label: const Text('Review and fund escrow'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: theme.textTheme.bodySmall)),
            Text(value,
                style: bold
                    ? theme.textTheme.titleLarge?.copyWith(color: FxColors.forest)
                    : theme.textTheme.bodyMedium),
          ],
        ),
      );
}

class _EscrowSheet extends StatefulWidget {
  final String title;
  final double amount, surcharge, fee, total;
  final bool emergency;
  final VoidCallback onConfirm;
  const _EscrowSheet({
    required this.title,
    required this.amount,
    required this.surcharge,
    required this.fee,
    required this.total,
    required this.emergency,
    required this.onConfirm,
  });

  @override
  State<_EscrowSheet> createState() => _EscrowSheetState();
}

class _EscrowSheetState extends State<_EscrowSheet> {
  String _method = 'MTN Mobile Money';
  bool _processing = false;

  Future<void> _pay() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 1600)); // simulated gateway
    if (!mounted) return;
    widget.onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KenteStrip(height: 5),
          const SizedBox(height: 18),
          Text('Fund escrow', style: theme.textTheme.displaySmall),
          const SizedBox(height: 6),
          Text('“${widget.title}”', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          ...['MTN Mobile Money', 'Vodafone Cash', 'AirtelTigo Money', 'Card (Visa / Mastercard)']
              .map((m) => RadioListTile<String>(
                    value: m,
                    groupValue: _method,
                    onChanged: (v) => setState(() => _method = v!),
                    title: Text(m),
                    contentPadding: EdgeInsets.zero,
                    activeColor: FxColors.forest,
                  )),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FxColors.gold.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_rounded, color: FxColors.goldDeep),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'GHS ${widget.total.toStringAsFixed(2)} will be held safely by FixIt and only released when you approve the completed work.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _processing ? null : _pay,
            child: _processing
                ? const SizedBox(
                    width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: FxColors.ink))
                : Text('Pay GHS ${widget.total.toStringAsFixed(2)} into escrow'),
          ),
        ],
      ),
    );
  }
}
