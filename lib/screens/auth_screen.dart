import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import '../services/arkesel_service.dart';
import 'home_shell.dart';
import 'verification_screen.dart';
import 'flyer_screen.dart';

const kCategories = [
  'Plumbing', 'Electrical', 'Carpentry', 'Painting', 'Cleaning',
  'Masonry', 'AC repair', 'Appliance repair', 'Tiling', 'Gardening',
];

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  UserRole _role = UserRole.client;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _password = TextEditingController();
  final _bio = TextEditingController();
  final Set<String> _selectedCategories = {};
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _location, _password, _bio]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required.';
    final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email address.';
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required.';
    final ok = RegExp(r'^(\+233|0)\d{9}$').hasMatch(v.trim().replaceAll(' ', ''));
    return ok ? null : 'Enter a valid Ghana number, e.g. 024 123 4567 or +233241234567.';
  }

  String? _validatePassword(String? v) {
    if (v == null || v.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'\d').hasMatch(v)) return 'Add at least one number.';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isLogin && _role == UserRole.worker && _selectedCategories.isEmpty) {
      _snack('Select at least one service category.');
      return;
    }
    final app = context.read<AppState>();
    String? error;
    if (_isLogin) {
      error = app.login(_email.text.trim());
    } else {
      // Send a real OTP via Arkesel SMS (demo mode if no key configured).
      final sendError = await ArkeselService.sendOtp(_phone.text.trim());
      if (!mounted) return;
      if (sendError != null) {
        _snack(sendError);
        return;
      }
      final ok = await _showOtpSheet();
      if (ok != true || !mounted) return;
      error = app.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        location: _location.text.trim(),
        role: _role,
        bio: _bio.text.trim(),
        categories: _selectedCategories.toList(),
      );
    }
    if (!mounted) return;
    if (error != null) {
      _snack(error);
      return;
    }
    final user = app.currentUser!;
    if (_isLogin) {
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    } else if (user.role == UserRole.worker && !user.idVerified) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const VerificationScreen(fromSignup: true)));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const FlyerScreen(fromSignup: true)));
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  /// OTP verification via Arkesel SMS (any 6 digits in demo mode).
  Future<bool?> _showOtpSheet() {
    final otp = TextEditingController();
    bool checking = false;
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 8, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const KenteStrip(height: 5),
              const SizedBox(height: 20),
              Text('Enter the SMS code',
                  style: Theme.of(ctx).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(ArkeselService.demoMode
                  ? 'Demo mode: no Arkesel key set, enter any 6 digits. Add your key in lib/config.dart for real SMS.'
                  : 'We sent a 6-digit code by SMS to ${_phone.text.trim()}. It expires in 5 minutes.'),
              const SizedBox(height: 16),
              TextField(
                controller: otp,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                    labelText: '6-digit code', counterText: ''),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: checking
                    ? null
                    : () async {
                        setSheet(() => checking = true);
                        final err = await ArkeselService.verifyOtp(
                            _phone.text.trim(), otp.text.trim());
                        setSheet(() => checking = false);
                        if (err == null) {
                          Navigator.pop(ctx, true);
                        } else {
                          ScaffoldMessenger.of(ctx)
                              .showSnackBar(SnackBar(content: Text(err)));
                        }
                      },
                child: Text(checking ? 'Checking…' : 'Verify and continue'),
              ),
              TextButton(
                onPressed: checking
                    ? null
                    : () async {
                        final err =
                            await ArkeselService.sendOtp(_phone.text.trim());
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                              content: Text(err ?? 'Code resent by SMS.')));
                        }
                      },
                child: const Text('Resend code'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KenteScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                          color: FxColors.gold, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.handyman_rounded, color: FxColors.ink),
                    ),
                    const SizedBox(width: 12),
                    Text('FixIt', style: theme.textTheme.displayMedium),
                  ],
                ),
                const SizedBox(height: 24),
                Text(_isLogin ? 'Akwaaba, welcome back' : 'Create your account',
                    style: theme.textTheme.displaySmall),
                const SizedBox(height: 6),
                Text(
                  _isLogin
                      ? 'Sign in to hire trusted hands or find your next job.'
                      : 'Join Ghana\'s protected marketplace for skilled work.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(.7)),
                ),
                const SizedBox(height: 24),
                if (!_isLogin) ...[
                  _RoleSelector(role: _role, onChanged: (r) => setState(() => _role = r)),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (v) =>
                        (v == null || v.trim().length < 3) ? 'Enter your full name.' : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 14),
                if (!_isLogin) ...[
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Phone (Ghana)', hintText: '024 123 4567'),
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(
                        labelText: 'Area / city', hintText: 'e.g. Osu, Accra'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter your area.' : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: _isLogin
                      ? (v) => (v == null || v.isEmpty) ? 'Password is required.' : null
                      : _validatePassword,
                ),
                if (!_isLogin && _role == UserRole.worker) ...[
                  const SizedBox(height: 20),
                  Text('Your services', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: kCategories.map((c) {
                      final selected = _selectedCategories.contains(c);
                      return FilterChip(
                        label: Text(c),
                        selected: selected,
                        selectedColor: FxColors.gold.withOpacity(.25),
                        checkmarkColor: FxColors.goldDeep,
                        onSelected: (_) => setState(() =>
                            selected ? _selectedCategories.remove(c) : _selectedCategories.add(c)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _bio,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Short bio', hintText: 'Your experience in one or two lines'),
                    validator: (v) =>
                        (v == null || v.trim().length < 10) ? 'Tell clients a bit about you (10+ characters).' : null,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  child: Text(_isLogin ? 'Sign in' : 'Create account'),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(_isLogin
                        ? 'New to FixIt? Create an account'
                        : 'Already have an account? Sign in'),
                  ),
                ),
                if (_isLogin)
                  Center(
                    child: Text('Demo worker login: kwame@fixit.gh',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(.5))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  final UserRole role;
  final ValueChanged<UserRole> onChanged;
  const _RoleSelector({required this.role, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget option(UserRole r, IconData icon, String title, String sub) {
      final selected = role == r;
      final theme = Theme.of(context);
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: selected ? FxColors.gold.withOpacity(.16) : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: selected ? FxColors.gold : theme.colorScheme.outline, width: selected ? 2 : 1),
            ),
            child: Column(
              children: [
                Icon(icon, size: 30, color: selected ? FxColors.goldDeep : null),
                const SizedBox(height: 8),
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(sub, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        option(UserRole.client, Icons.home_repair_service_rounded, 'I\'m hiring', 'Find trusted workers'),
        const SizedBox(width: 12),
        option(UserRole.worker, Icons.engineering_rounded, 'I work', 'Get protected jobs'),
      ],
    );
  }
}
