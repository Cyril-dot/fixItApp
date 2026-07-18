import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'landing_screen.dart' show WorkerAvatar;
import 'flyer_screen.dart';
import 'landing_screen.dart' as landing;
import 'verification_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.currentUser!;
    final theme = Theme.of(context);
    final isWorker = user.role == UserRole.worker;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _pickPhoto(context, app),
                child: Stack(
                  children: [
                    WorkerAvatar(worker: user, radius: 36),
                    Positioned(
                      right: 0, bottom: 0,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: FxColors.gold,
                        child: const Icon(Icons.camera_alt_rounded,
                            size: 14, color: FxColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: theme.textTheme.displaySmall),
                    Text(user.location, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: [
                        StatusPill(isWorker ? 'Worker' : 'Client', FxColors.forest),
                        if (user.idVerified) const StatusPill('Verified', FxColors.forestBright),
                        const StatusPill('Standard plan', FxColors.goldDeep),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isWorker && user.bio.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(user.bio, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
          ],
          if (isWorker && !user.idVerified) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.badge_rounded),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const VerificationScreen())),
              label: const Text('Complete ID verification'),
            ),
          ],
          const SizedBox(height: 24),
          const KenteStrip(height: 5),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.qr_code_2_rounded),
            title: const Text('My flyer & QR code'),
            subtitle: const Text('Customize, drag-and-drop, download and share'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const FlyerScreen())),
          ),
          if (isWorker)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Add work photo to my gallery'),
              subtitle: Text('${user.gallery.length} photos on your public profile'),
              onTap: () => _addGalleryPhoto(context, app),
            ),
          const SizedBox(height: 12),
          Text('Settings', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          SwitchListTile(
            value: app.themeMode == ThemeMode.dark,
            onChanged: (_) => app.toggleTheme(),
            secondary: const Icon(Icons.dark_mode_rounded),
            title: const Text('Dark mode'),
            contentPadding: EdgeInsets.zero,
            activeColor: FxColors.gold,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.key_rounded),
            title: const Text('NVIDIA API key'),
            subtitle: Text(app.nvidiaApiKey.isEmpty
                ? 'Not set — the AI assistant needs this'
                : 'Set (••••${app.nvidiaApiKey.length > 4 ? app.nvidiaApiKey.substring(app.nvidiaApiKey.length - 4) : ''})'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _apiKeySheet(context, app),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_rounded),
            title: const Text('Privacy & chat review policy'),
            subtitle: const Text('Chats are private — reviewed only on disputes or reports'),
            onTap: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Privacy & safety'),
                content: const Text(
                    'FixIt does not monitor your chats in real time. Conversations may be reviewed '
                    'by the Trust & Safety team only when a dispute is raised, a fraud flag triggers, '
                    'or abuse is reported. Your ID data is encrypted and used only for verification '
                    'and dispute investigations. FixIt never sells your data.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it'))
                ],
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout_rounded, color: FxColors.flagRed),
            title: const Text('Sign out', style: TextStyle(color: FxColors.flagRed)),
            onTap: () {
              app.logout();
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const landing.LandingScreen()),
                  (_) => false);
            },
          ),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                const AdinkraMark(size: 40),
                const SizedBox(height: 8),
                Text('FixIt v1.0 · Made for Ghana 🇬🇭',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(.5))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPhoto(BuildContext context, AppState app) async {
    final x = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 500, imageQuality: 70);
    if (x == null || !context.mounted) return;
    final bytes = await x.readAsBytes();
    app.setProfilePhoto(base64Encode(bytes));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile photo updated.')));
    }
  }

  Future<void> _addGalleryPhoto(BuildContext context, AppState app) async {
    final x = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 900, imageQuality: 75);
    if (x == null || !context.mounted) return;
    final bytes = await x.readAsBytes();
    app.addGalleryPhoto(base64Encode(bytes));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Added to your public work gallery.')));
    }
  }

  void _apiKeySheet(BuildContext context, AppState app) {
    final c = TextEditingController(text: app.nvidiaApiKey);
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
            Text('NVIDIA API key', style: Theme.of(ctx).textTheme.displaySmall),
            const SizedBox(height: 8),
            const Text(
                'Paste your key from build.nvidia.com. It is stored only on this device and used '
                'to power the FixIt Assistant.'),
            const SizedBox(height: 14),
            TextField(
              controller: c,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'nvapi-…'),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                app.setApiKey(c.text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('API key saved. The assistant is ready.')));
              },
              child: const Text('Save key'),
            ),
          ],
        ),
      ),
    );
  }
}
