import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'browse_screen.dart';
import 'recommendations_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  int profileVersion = 0;
  @override
  Widget build(BuildContext context) {
    // Rebuild recommendations upon entering the tab or saving profile.
    final pages = <Widget>[
      const BrowseScreen(),
      RecommendationsScreen(key: ValueKey('rec-$profileVersion'),
          onProfile: () => setState(() => index = 2)),
      ProfileScreen(onSaved: () => setState(() => profileVersion++)),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(['Explore schemes', 'Your matches', 'My profile'][index],
          style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout),
            onPressed: () async {
              final yes = await showDialog<bool>(context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sign out?'), content: const Text('You can sign in again anytime.'),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out'))],
                ));
              if (yes == true) await ApiService.instance.logout();
            }),
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
