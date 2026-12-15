import 'package:flutter/material.dart';
import '../features/primary_screens.dart';
import '../features/secondary_screens.dart';
import '../providers/pai_state.dart';

class PaiMobileShell extends StatefulWidget {
  final PaiStateProvider state;
  const PaiMobileShell({super.key, required this.state});

  @override
  State<PaiMobileShell> createState() => _PaiMobileShellState();
}

class _PaiMobileShellState extends State<PaiMobileShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final pages = [
          HomeScreen(
            state: widget.state,
            onOpenApprovals: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ApprovalsScreen(state: widget.state)),
            ),
            onOpenPairing: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PairingScreen(state: widget.state)),
            ),
          ),
          ChatScreen(state: widget.state),
          InsightsScreen(state: widget.state),
          SecurityScreen(state: widget.state),
          ProfileScreen(
            state: widget.state,
            onOpenApprovals: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ApprovalsScreen(state: widget.state)),
            ),
            onOpenEffectProof: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => EffectProofScreen(state: widget.state)),
            ),
            onOpenPairing: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PairingScreen(state: widget.state)),
            ),
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('PAI MOBILE'),
            actions: [
              IconButton(
                tooltip: 'Sync with Desktop',
                onPressed: widget.state.syncAll,
                icon: const Icon(Icons.sync),
              ),
            ],
          ),
          body: pages[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'AI Chat'),
              NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Insights'),
              NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Security'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }
}
