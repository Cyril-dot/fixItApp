import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import '../widgets/logo.dart';
import 'auth_screen.dart';
import 'home_shell.dart';
import 'landing_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  static const _duration = Duration(seconds: 10);
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: _duration)..forward();
  late final AnimationController _spin = AnimationController(
      vsync: this, duration: const Duration(seconds: 4))..repeat();
  late final AnimationController _intro = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600))..forward();

  static const _lines = [
    'Booting trust engine…',
    'Verifying worker network…',
    'Arming escrow protection…',
    'Syncing Accra job feed…',
    'Akwaaba. You are protected.',
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(_duration, _next);
  }

  void _next() {
    if (!mounted) return;
    final app = context.read<AppState>();
    final target =
        app.currentUser == null ? const LandingScreen() : const HomeShell();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: target),
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    _spin.dispose();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: FxColors.ink,
      body: Stack(
        children: [
          const Align(alignment: Alignment.topCenter, child: KenteStrip(height: 10)),
          const Align(alignment: Alignment.bottomCenter, child: KenteStrip(height: 10)),
          Positioned(right: -60, top: 120,
              child: AdinkraMark(size: 220, color: Colors.white.withOpacity(.05))),
          Positioned(left: -40, bottom: 140,
              child: AdinkraMark(size: 160, color: FxColors.gold.withOpacity(.08))),
          Center(
            child: FadeTransition(
              opacity: CurvedAnimation(parent: _intro, curve: Curves.easeOut),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Rotating orbital ring around the logo
                  SizedBox(
                    width: 160, height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RotationTransition(
                          turns: _spin,
                          child: CustomPaint(
                            size: const Size.square(160),
                            painter: _OrbitPainter(),
                          ),
                        ),
                        ScaleTransition(
                          scale: Tween(begin: .82, end: 1.0).animate(
                              CurvedAnimation(parent: _intro, curve: Curves.easeOutBack)),
                          child: const FxLogo(size: 112),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('FixIt',
                      style: theme.textTheme.displayLarge
                          ?.copyWith(color: Colors.white, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Text('SAFE LOCAL WORK · PROTECTED PAYMENTS',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: FxColors.gold, letterSpacing: 2.4,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 40),
                  // Progress + boot lines over the 10 seconds
                  SizedBox(
                    width: 240,
                    child: AnimatedBuilder(
                      animation: _progress,
                      builder: (_, __) {
                        final v = _progress.value;
                        final line = _lines[
                            (v * _lines.length).clamp(0, _lines.length - 1).floor()];
                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: v,
                                minHeight: 6,
                                backgroundColor: Colors.white.withOpacity(.12),
                                valueColor:
                                    const AlwaysStoppedAnimation(FxColors.gold),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(line,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: Colors.white.withOpacity(.65))),
                            const SizedBox(height: 6),
                            Text('${(v * 100).round()}%',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: Colors.white.withOpacity(.35))),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Proudly made for Ghana 🇬🇭',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.white.withOpacity(.5))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    p.color = FxColors.gold.withOpacity(.55);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), 0, 1.9, false, p);
    p.color = FxColors.forestBright.withOpacity(.7);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), 3.4, 1.2, false, p);
    canvas.drawCircle(c + Offset(r, 0), 4, Paint()..color = FxColors.flagRed);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (Icons.verified_user_rounded, 'Verified workers only',
        'Every worker completes a live Ghana Card ID scan and face match before taking paid jobs.'),
    (Icons.lock_rounded, 'Escrow protects both sides',
        'Your money is held safely by FixIt and only released when the job is done — no ghosting, no scams.'),
    (Icons.gavel_rounded, 'Fair, evidence-based disputes',
        'If something goes wrong, our Trust & Safety team reviews photos, chat and timelines — evidence decides.'),
    (Icons.chat_rounded, 'Private, protected chat',
        'Chat unlocks after escrow is funded. Conversations are private and only reviewed if you raise a dispute.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KenteScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const AdinkraMark(size: 180),
                            Container(
                              width: 110, height: 110,
                              decoration: BoxDecoration(
                                color: FxColors.gold.withOpacity(.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(s.$1, size: 52, color: FxColors.goldDeep),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Text(s.$2, textAlign: TextAlign.center, style: theme.textTheme.displaySmall),
                        const SizedBox(height: 16),
                        Text(s.$3,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _page ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page ? FxColors.gold : theme.colorScheme.onSurface.withOpacity(.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton(
                onPressed: () {
                  if (_page < _slides.length - 1) {
                    _controller.nextPage(
                        duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
                  } else {
                    context.read<AppState>().completeOnboarding();
                    Navigator.of(context)
                        .pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
                  }
                },
                child: Text(_page < _slides.length - 1 ? 'Next' : 'Get started'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
