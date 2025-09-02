// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/token_store.dart';
import 'state/test_mode_store.dart';
import 'state/task_store.dart';

import 'features/planner/planner_page.dart';
import 'services/notification_service.dart';

// New Rooms grid page
import 'ui/rooms_home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const FocusApp());
}

class FocusApp extends StatelessWidget {
  const FocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TokenStore()..load()),
        ChangeNotifierProvider(create: (_) => TestModeStore()..load()),
        ChangeNotifierProvider(create: (_) => TaskStore()..load()),
      ],
      child: MaterialApp(
        title: 'Focus App',
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        home: const HomeTabs(),
      ),
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});
  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const RoomsHomePage(), // ✅ Fallout-shelter grid on the Rooms tab
      const PlannerPage(),
      const PlayPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.apartment), label: 'Rooms'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Planner'),
          NavigationDestination(icon: Icon(Icons.videogame_asset), label: 'Play'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

/// Optional wrapper: if any legacy code navigates to RoomsPage,
/// it will still land on the new RoomsHomePage grid.
class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoomsHomePage();
  }
}

class PlayPage extends StatelessWidget {
  const PlayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TokenStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Play')),
      body: Center(
        child: store.isLoaded
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Game Tokens: ${store.tokens}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: store.tokens > 0 ? () {
                      // TODO: hook up your roguelike entry flow.
                    } : null,
                    child: const Text('Enter Rogue-like'),
                  ),
                  const SizedBox(height: 8),
                  const Text('Earn tokens by finishing focus sessions or planner tasks.'),
                ],
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokenStore = context.watch<TokenStore>();
    final testModeStore = context.watch<TestModeStore>();
    final isLoaded = testModeStore.isLoaded;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Test Mode (5-second sessions)'),
            subtitle: const Text('Turn on for rapid testing of timers & rewards'),
            value: isLoaded ? testModeStore.isTestMode : true,
            onChanged: isLoaded ? (v) => testModeStore.set(v) : null,
          ),
          const Divider(),
          ListTile(
            title: const Text('Reset Tokens'),
            subtitle: const Text('Set token count back to zero'),
            trailing: FilledButton.tonal(
              onPressed: tokenStore.isLoaded ? tokenStore.reset : null,
              child: const Text('Reset'),
            ),
          ),
        ],
      ),
    );
  }
}
