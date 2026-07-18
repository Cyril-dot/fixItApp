import 'dart:ui' as ui;
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import '../widgets/logo.dart';
import 'home_shell.dart';

/// After registration, workers (and clients who want one) land here to build
/// a personal flyer: drag-and-drop elements, pick a style, scan the QR code,
/// and download it as a PNG.
class FlyerScreen extends StatefulWidget {
  final bool fromSignup;
  const FlyerScreen({super.key, this.fromSignup = false});
  @override
  State<FlyerScreen> createState() => _FlyerScreenState();
}

class _FlyerScreenState extends State<FlyerScreen> {
  final _boundaryKey = GlobalKey();
  int _template = 0;
  bool _saving = false;

  // Draggable element offsets within the flyer canvas.
  Offset _namePos = const Offset(24, 150);
  Offset _taglinePos = const Offset(24, 210);
  Offset _qrPos = const Offset(110, 280);
  Offset _phonePos = const Offset(24, 420);

  static const _templates = [
    (FxColors.ink, FxColors.gold, 'Night Gold'),
    (FxColors.forest, Colors.white, 'Forest'),
    (FxColors.gold, FxColors.ink, 'Kente Gold'),
    (FxColors.flagRed, Colors.white, 'Bold Red'),
  ];

  Future<void> _download() async {
    setState(() => _saving = true);
    try {
      final boundary = _boundaryKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();
      await FileSaver.instance.saveFile(
          name: 'fixit_flyer', bytes: bytes, ext: 'png', mimeType: MimeType.png);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Flyer downloaded as fixit_flyer.png 🎉')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save the flyer on this platform. Try a screenshot instead.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _draggable(Offset pos, void Function(Offset) onMove, Widget child) {
    return Positioned(
      left: pos.dx,
      top: pos.dy,
      child: GestureDetector(
        onPanUpdate: (d) => setState(() => onMove(Offset(
              (pos.dx + d.delta.dx).clamp(0, 240),
              (pos.dy + d.delta.dy).clamp(0, 430),
            ))),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.currentUser!;
    final theme = Theme.of(context);
    final (bg, fg, _) = _templates[_template];
    final isWorker = user.role == UserRole.worker;

    return KenteScaffold(
      appBar: AppBar(
        title: const Text('My flyer & QR'),
        actions: [
          if (widget.fromSignup)
            TextButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const HomeShell()),
                  (_) => false),
              child: const Text('Skip'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Drag any element to reposition it. Pick a style, then download and share on WhatsApp status, print it, or stick the QR on your shop.',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
          const SizedBox(height: 16),
          // ── Template picker ──
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _templates.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                avatar: CircleAvatar(backgroundColor: _templates[i].$1, radius: 8),
                label: Text(_templates[i].$3),
                selected: _template == i,
                onSelected: (_) => setState(() => _template = i),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // ── Flyer canvas ──
          Center(
            child: RepaintBoundary(
              key: _boundaryKey,
              child: Container(
                width: 320,
                height: 480,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Stack(
                  children: [
                    const Align(
                        alignment: Alignment.topCenter,
                        child: KenteStrip(height: 8)),
                    const Align(
                        alignment: Alignment.bottomCenter,
                        child: KenteStrip(height: 8)),
                    Positioned(
                        right: -30,
                        bottom: 40,
                        child: AdinkraMark(size: 140, color: fg.withOpacity(.10))),
                    Positioned(
                        left: 24, top: 28, child: FxLogo(size: 56, dark: bg == FxColors.ink)),
                    Positioned(
                      left: 92, top: 40,
                      child: Text('FixIt',
                          style: theme.textTheme.displaySmall?.copyWith(color: fg)),
                    ),
                    Positioned(
                      left: 24, top: 100,
                      child: Text(
                          isWorker ? 'VERIFIED WORKER' : 'TRUSTED CLIENT',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: fg.withOpacity(.7),
                              letterSpacing: 2.2,
                              fontWeight: FontWeight.w700)),
                    ),
                    _draggable(
                      _namePos, (o) => _namePos = o,
                      Text(user.name,
                          style: theme.textTheme.displayMedium?.copyWith(color: fg)),
                    ),
                    _draggable(
                      _taglinePos, (o) => _taglinePos = o,
                      SizedBox(
                        width: 260,
                        child: Text(
                            isWorker
                                ? (user.categories.isEmpty
                                    ? 'Skilled work, escrow protected'
                                    : '${user.categories.join(' · ')} — ${user.location}')
                                : 'I hire safely on FixIt',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: fg.withOpacity(.85))),
                      ),
                    ),
                    _draggable(
                      _qrPos, (o) => _qrPos = o,
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12)),
                        child: QrImageView(
                          data: 'https://fixit.gh/${isWorker ? 'worker' : 'client'}/${user.id}',
                          size: 96,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    _draggable(
                      _phonePos, (o) => _phonePos = o,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.qr_code_scanner_rounded,
                              color: fg.withOpacity(.85), size: 18),
                          const SizedBox(width: 6),
                          Text('Scan to view my FixIt profile',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: fg.withOpacity(.85))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _saving ? null : _download,
            icon: _saving
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: FxColors.ink))
                : const Icon(Icons.download_rounded),
            label: Text(_saving ? 'Rendering…' : 'Download flyer (PNG)'),
          ),
          const SizedBox(height: 10),
          if (widget.fromSignup)
            OutlinedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const HomeShell()),
                  (_) => false),
              child: const Text('Continue to my dashboard'),
            ),
        ],
      ),
    );
  }
}
