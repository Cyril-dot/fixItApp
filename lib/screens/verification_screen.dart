import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'home_shell.dart';
import 'flyer_screen.dart';

/// Level 2 verification: upload a photo of your Ghana Card + key details.
/// In production the image and details go to an ID verification provider.
class VerificationScreen extends StatefulWidget {
  final bool fromSignup;
  const VerificationScreen({super.key, this.fromSignup = false});
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumber = TextEditingController();
  final _fullName = TextEditingController();
  final _dob = TextEditingController();
  Uint8List? _cardImage;
  bool _processing = false;
  bool _done = false;

  Future<void> _pickCard() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1400, imageQuality: 80);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() => _cardImage = bytes);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cardImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Upload a clear photo of your Ghana Card first.')));
      return;
    }
    setState(() => _processing = true);
    await Future.delayed(const Duration(seconds: 3)); // simulated review
    if (!mounted) return;
    context
        .read<AppState>()
        .completeIdVerification(cardNumber: _cardNumber.text.trim().toUpperCase());
    setState(() {
      _processing = false;
      _done = true;
    });
  }

  void _continue() {
    if (widget.fromSignup) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const FlyerScreen(fromSignup: true)));
    } else {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeShell()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KenteScaffold(
      appBar: AppBar(title: const Text('Identity verification')),
      body: _done
          ? _SuccessView(onContinue: _continue)
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text('Verify with your Ghana Card',
                      style: theme.textTheme.displaySmall),
                  const SizedBox(height: 8),
                  Text(
                    'Clients only trust verified workers. Upload a clear photo of the front of your Ghana Card and enter the details exactly as printed. Your data is encrypted and used only for verification and dispute investigations.',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  // ── Card upload ──
                  GestureDetector(
                    onTap: _pickCard,
                    child: Container(
                      height: 190,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: _cardImage == null
                                ? theme.colorScheme.outline
                                : FxColors.success,
                            width: _cardImage == null ? 1 : 2),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _cardImage == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.upload_file_rounded,
                                    size: 40, color: FxColors.goldDeep),
                                const SizedBox(height: 10),
                                Text('Tap to upload Ghana Card photo',
                                    style: theme.textTheme.titleLarge),
                                Text('Front side · good lighting · no glare',
                                    style: theme.textTheme.bodySmall),
                              ],
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(_cardImage!, fit: BoxFit.cover),
                                Positioned(
                                  right: 10, top: 10,
                                  child: CircleAvatar(
                                    backgroundColor: FxColors.success,
                                    radius: 16,
                                    child: const Icon(Icons.check_rounded,
                                        color: Colors.white, size: 18),
                                  ),
                                ),
                                Positioned(
                                  left: 10, bottom: 10,
                                  child: TextButton.icon(
                                    style: TextButton.styleFrom(
                                        backgroundColor:
                                            Colors.black.withOpacity(.55),
                                        foregroundColor: Colors.white),
                                    onPressed: _pickCard,
                                    icon: const Icon(Icons.refresh_rounded, size: 16),
                                    label: const Text('Retake'),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // ── Key details ──
                  TextFormField(
                    controller: _fullName,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                        labelText: 'Full name (as on card)'),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Enter your full name as printed on the card.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _cardNumber,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                        labelText: 'Personal ID number',
                        hintText: 'GHA-123456789-0'),
                    validator: (v) {
                      final ok = RegExp(r'^GHA-\d{9}-\d$')
                          .hasMatch((v ?? '').trim().toUpperCase());
                      return ok
                          ? null
                          : 'Format: GHA-XXXXXXXXX-X (as printed on the card).';
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _dob,
                    decoration: const InputDecoration(
                        labelText: 'Date of birth', hintText: 'DD/MM/YYYY'),
                    validator: (v) {
                      final ok = RegExp(r'^\d{2}/\d{2}/\d{4}$')
                          .hasMatch((v ?? '').trim());
                      return ok ? null : 'Use the format DD/MM/YYYY.';
                    },
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _processing ? null : _submit,
                    icon: _processing
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: FxColors.ink))
                        : const Icon(Icons.verified_user_rounded),
                    label: Text(_processing
                        ? 'Checking your card…'
                        : 'Submit for verification'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const HomeShell()),
                        (_) => false),
                    child: const Text('Skip for now — browse only, no paid jobs'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final VoidCallback onContinue;
  const _SuccessView({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const AdinkraMark(size: 190),
              Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                    color: FxColors.success.withOpacity(.14),
                    shape: BoxShape.circle),
                child: const Icon(Icons.verified_rounded,
                    size: 56, color: FxColors.success),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('You are verified!', style: theme.textTheme.displaySmall),
          const SizedBox(height: 10),
          Text(
            'Your VERIFIED badge is live on your profile. Clients can now book you with escrow-protected payments.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: onContinue,
                child: const Text('Continue — create my flyer')),
          ),
        ],
      ),
    );
  }
}
