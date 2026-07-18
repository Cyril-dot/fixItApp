import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kente.dart';
import 'dashboard_screens.dart';
import 'jobs_screens.dart';
import 'ai_assistant_screen.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.currentUser == null) return const SizedBox.shrink();
    final isClient = app.currentUser?.role == UserRole.client;

    final pages = [
      isClient ? const ClientDashboard() : const WorkerDashboard(),
      isClient ? const MyJobsScreen() : const BrowseJobsScreen(),
      const AiAssistantScreen(),
      const WalletScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          const KenteStrip(height: 6),
          Expanded(child: IndexedStack(index: _index, children: pages)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        indicatorColor: FxColors.gold.withOpacity(.28),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
              icon: Icon(isClient ? Icons.work_history_rounded : Icons.search_rounded),
              label: isClient ? 'My jobs' : 'Find jobs'),
          const NavigationDestination(icon: Icon(Icons.auto_awesome_rounded), label: 'Assistant'),
          const NavigationDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Wallet'),
          const NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
