import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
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

  // Multiple rings now spin at different speeds/directions for a richer orbit.
  late final AnimationController _spinSlow = AnimationController(
      vsync: this, duration: const Duration(seconds: 6))..repeat();
  late final AnimationController _spinFast = AnimationController(
      vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: false);

  // Gentle breathing scale on the logo itself.
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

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
    _spinSlow.dispose();
    _spinFast.dispose();
    _pulse.dispose();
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
                  // Two independent rings spinning opposite directions at
                  // different speeds, plus a soft breathing logo in the center.
                  SizedBox(
                    width: 170, height: 170,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: Listenable.merge([_spinSlow, _spinFast]),
                          builder: (_, __) {
                            return CustomPaint(
                              size: const Size.square(170),
                              painter: _OrbitPainter(
                                slowTurn: _spinSlow.value,
                                fastTurn: _spinFast.value,
                              ),
                            );
                          },
                        ),
                        ScaleTransition(
                          scale: Tween(begin: .82, end: 1.0).animate(
                              CurvedAnimation(parent: _intro, curve: Curves.easeOutBack)),
                          child: AnimatedBuilder(
                            animation: _pulse,
                            builder: (_, child) {
                              final scale = 1.0 + (_pulse.value * 0.06);
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: const _ArtisanToolsMark(size: 112),
                          ),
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

/// Replaces the old bolt-style FxLogo with a mark built from crossed
/// artisan tools (wrench + hammer) — closer to what a "fix it" worker
/// marketplace should lead with.
class _ArtisanToolsMark extends StatelessWidget {
  final double size;
  const _ArtisanToolsMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FxColors.ink,
        border: Border.all(color: FxColors.gold, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: FxColors.gold.withOpacity(.35),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.56,
          height: size * 0.56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: -0.78, // -45°
                child: Icon(Icons.build_rounded,
                    size: size * 0.5, color: FxColors.gold),
              ),
              Transform.rotate(
                angle: 0.78, // 45°
                child: Icon(Icons.handyman_rounded,
                    size: size * 0.42, color: FxColors.forestBright),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final double slowTurn; // 0..1
  final double fastTurn; // 0..1

  _OrbitPainter({required this.slowTurn, required this.fastTurn});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outerR = size.width / 2 - 4;
    final innerR = size.width / 2 - 18;

    final twoPi = 6.28318530718;

    // Outer ring: two arcs, rotating slowly clockwise.
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final outerStart = slowTurn * twoPi;
    outer.color = FxColors.gold.withOpacity(.55);
    canvas.drawArc(
        Rect.fromCircle(center: c, radius: outerR), outerStart, 1.9, false, outer);
    outer.color = FxColors.forestBright.withOpacity(.7);
    canvas.drawArc(Rect.fromCircle(center: c, radius: outerR),
        outerStart + 3.4, 1.2, false, outer);

    // Inner ring: a single shorter arc, spinning faster and counter-clockwise.
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = FxColors.flagRed.withOpacity(.65);
    final innerStart = -fastTurn * twoPi;
    canvas.drawArc(
        Rect.fromCircle(center: c, radius: innerR), innerStart, 0.9, false, inner);

    // Orbiting dot riding the outer ring's leading edge.
    final dotAngle = outerStart;
    final dotOffset = Offset(outerR * (dotAngle == 0 ? 1 : 1), 0);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(dotAngle);
    canvas.drawCircle(dotOffset, 4, Paint()..color = FxColors.flagRed);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) =>
      old.slowTurn != slowTurn || old.fastTurn != fastTurn;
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