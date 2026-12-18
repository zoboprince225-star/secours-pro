import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'guides.dart';
import 'services.dart';

void main() => runApp(const App());

const rouge = Color(0xFFC62828);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Annuaire Urgence CPC',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: rouge),
          useMaterial3: true,
        ),
        home: const Home(),
      );
}

String norm(String s) {
  const from = 'àâäéèêëîïôöùûüçÀÂÄÉÈÊËÎÏÔÖÙÛÜÇ’';
  const to = "aaaeeeeiioouuucAAAEEEEIIOOUUUC'";
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString().toLowerCase();
}

void showActions(BuildContext context, String titre, String numero) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              '$titre\n${formatNumero(numero)}',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.call, color: Colors.green),
            title: const Text('Appeler'),
            onTap: () {
              Navigator.pop(ctx);
              appeler(context, numero);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sms, color: rouge),
            title: const Text('SMS avec ma position'),
            onTap: () {
              Navigator.pop(ctx);
              envoyerSms(context, numero);
            },
          ),
          if (numero.length == 10)
            ListTile(
              leading: const Icon(Icons.chat, color: Colors.teal),
              title: const Text('WhatsApp avec ma position'),
              onTap: () {
                Navigator.pop(ctx);
                envoyerWhatsApp(context, numero);
              },
            ),
        ],
      ),
    ),
  );
}

void sosSheet(BuildContext context, List<Centre> cibles, bool aucunFavori) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Envoyer ma position à :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          if (aucunFavori)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Astuce : ajoutez vos centres en favoris (étoile) pour les retrouver ici.',
              ),
            ),
          for (final c in cibles)
            for (final n in c.numeros)
              ListTile(
                leading: const Icon(Icons.location_on, color: rouge),
                title: Text(c.nom),
                subtitle: Text(formatNumero(n)),
                onTap: () {
                  Navigator.pop(ctx);
                  showActions(context, c.nom, n);
                },
              ),
        ],
      ),
    ),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const maxFavs = 5;
  int tab = 0;
  List<String> favs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => favs = p.getStringList('favs') ?? []);
  }

  Future<void> _toggle(Centre c) async {
    final f = [...favs];
    if (f.contains(c.id)) {
      f.remove(c.id);
    } else {
      if (f.length >= maxFavs) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Maximum 5 favoris. Retirez-en un d'abord."),
        ));
        return;
      }
      f.add(c.id);
    }
    setState(() => favs = f);
    final p = await SharedPreferences.getInstance();
    await p.setStringList('favs', f);
  }

  @override
  Widget build(BuildContext context) {
    final favCentres = [
      for (final id in favs) ...centres.where((c) => c.id == id),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Annuaire Urgence CPC'),
        backgroundColor: rouge,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: () => appeler(context, '180'),
            icon: const Icon(Icons.call, color: Colors.white),
            label: const Text('180',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          AnnuairePage(favs: favs, onToggle: _toggle),
          FavorisPage(centres: favCentres, onToggle: _toggle),
          const GuidesPage(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => sosSheet(
          context,
          [...favCentres, ...centres.where((c) => c.type == 'CONIS')],
          favCentres.isEmpty,
        ),
        backgroundColor: rouge,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.my_location),
        label: const Text('SOS position'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.menu_book), label: 'Annuaire'),
          NavigationDestination(
              icon: const Icon(Icons.star), label: 'Favoris ${favs.length}/5'),
          const NavigationDestination(
              icon: Icon(Icons.health_and_safety), label: 'Conduites'),
        ],
      ),
    );
  }
}

class CentreCard extends StatelessWidget {
  final Centre centre;
  final bool favori;
  final void Function(Centre) onToggle;

  const CentreCard({
    super.key,
    required this.centre,
    required this.favori,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    centre.nom,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
                  icon: Icon(
                    favori ? Icons.star : Icons.star_border,
                    color: favori ? Colors.amber : null,
                  ),
                  onPressed: () => onToggle(centre),
                ),
              ],
            ),
            if (centre.zone.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8, right: 8),
                child: Text(centre.zone),
              ),
            if (centre.numeros.isEmpty)
              const Text('Numéro non pourvu',
                  style: TextStyle(fontStyle: FontStyle.italic))
            else
              Wrap(
                spacing: 8,
                children: [
                  for (final n in centre.numeros)
                    ActionChip(
                      avatar: const Icon(Icons.call, size: 18),
                      label: Text(formatNumero(n)),
                      onPressed: () => showActions(context, centre.nom, n),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class AnnuairePage extends StatefulWidget {
  final List<String> favs;
  final void Function(Centre) onToggle;

  const AnnuairePage({super.key, required this.favs, required this.onToggle});

  @override
  State<AnnuairePage> createState() => _AnnuairePageState();
}

class _AnnuairePageState extends State<AnnuairePage> {
  String q = '';
  String type = 'CPC';

  @override
  Widget build(BuildContext context) {
    final t = norm(q.trim());
    final liste = centres
        .where((c) =>
            c.type == type &&
            (t.isEmpty ||
                norm('${c.nom} ${c.zone} ${c.numeros.join(' ')}').contains(t)))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Rechercher une ville ou une localité…',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => q = v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment<String>(value: 'CPC', label: Text('CPC')),
              ButtonSegment<String>(value: 'GSPM', label: Text('GSPM')),
              ButtonSegment<String>(value: 'CONIS', label: Text('CONIS')),
            ],
            selected: {type},
            onSelectionChanged: (s) => setState(() => type = s.first),
          ),
        ),
        Expanded(
          child: liste.isEmpty
              ? const Center(child: Text('Aucun résultat'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                  itemCount: liste.length,
                  itemBuilder: (_, i) => CentreCard(
                    centre: liste[i],
                    favori: widget.favs.contains(liste[i].id),
                    onToggle: widget.onToggle,
                  ),
                ),
        ),
      ],
    );
  }
}

class FavorisPage extends StatelessWidget {
  final List<Centre> centres;
  final void Function(Centre) onToggle;

  const FavorisPage({super.key, required this.centres, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    if (centres.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            "Aucun favori.\nAppuyez sur l'étoile d'un centre dans l'annuaire (5 maximum).",
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      children: [
        for (final c in centres) CentreCard(centre: c, favori: true, onToggle: onToggle),
      ],
    );
  }
}

class GuidesPage extends StatelessWidget {
  const GuidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: rouge),
                onPressed: () => appeler(context, '180'),
                icon: const Icon(Icons.local_fire_department),
                label: const Text('Pompiers 180'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.blue.shade800),
                onPressed: () => appeler(context, '185'),
                icon: const Icon(Icons.medical_services),
                label: const Text('SAMU 185'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final g in guides)
          Card(
            child: ExpansionTile(
              leading: Icon(g.icone, color: g.couleur, size: 30),
              title: Text(g.titre,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < g.etapes.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('${i + 1}. ${g.etapes[i]}',
                        style: const TextStyle(fontSize: 15, height: 1.3)),
                  ),
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Ces conseils ne remplacent pas une formation aux premiers secours. En cas de doute, appelez les secours.',
            style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
