import 'package:flutter/material.dart';

import 'pages.dart';
import 'store.dart';
import 'theme.dart';
import 'actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.init();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Annuaire Urgence',
        debugShowCheckedModeBanner: false,
        theme: themeApp(),
        builder: (ctx, child) => ListenableBuilder(
          listenable: store,
          builder: (_, __) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: TextScaler.linear(store.grandTexte ? 1.3 : 1.0),
            ),
            child: child!,
          ),
        ),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: nuit,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Logo(taille: 34),
            SizedBox(width: 10),
            Text('Annuaire Urgence',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Alerte SOS',
            icon: const Icon(Icons.sos, color: orange, size: 32),
            onPressed: () => lancerSOS(context),
          ),
          IconButton(
            tooltip: 'Appeler le 180',
            icon: const Icon(Icons.call, color: Colors.white),
            onPressed: () => appeler(context, '180'),
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          AccueilPage(onNav: (i) => setState(() => tab = i)),
          const AnnuairePage(),
          const GuidesPage(),
          const JournalPage(),
          const ReglagesPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: nuitProfond,
        indicatorColor: orange,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Annuaire'),
          NavigationDestination(icon: Icon(Icons.health_and_safety), label: 'Secours'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Journal'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Réglages'),
        ],
      ),
    );
  }
}
