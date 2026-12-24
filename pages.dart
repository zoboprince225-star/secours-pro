import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'actions.dart';
import 'cpr.dart';
import 'data.dart';
import 'guides.dart';
import 'store.dart';
import 'theme.dart';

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

String km(double m) => m < 1000
    ? '${m.round()} m'
    : '${(m / 1000).toStringAsFixed(m < 10000 ? 1 : 0)} km';

String _p2(int n) => n.toString().padLeft(2, '0');
String fmtDate(DateTime d) =>
    '${_p2(d.day)}/${_p2(d.month)}/${d.year} ${_p2(d.hour)}:${_p2(d.minute)}';

// ---------------------------------------------------------------- actions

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
            leading: const Icon(Icons.call, color: orange),
            title: const Text('Appeler'),
            onTap: () {
              Navigator.pop(ctx);
              appeler(context, numero);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sms, color: orange),
            title: const Text('SMS avec ma position'),
            onTap: () {
              Navigator.pop(ctx);
              envoyerSms(context, numero, titre);
            },
          ),
          if (numero.length == 10)
            ListTile(
              leading: const Icon(Icons.chat, color: orange),
              title: const Text('WhatsApp avec ma position'),
              onTap: () {
                Navigator.pop(ctx);
                envoyerWhatsApp(context, numero, titre);
              },
            ),
        ],
      ),
    ),
  );
}

class Decompte extends StatefulWidget {
  const Decompte({super.key});

  @override
  State<Decompte> createState() => _DecompteState();
}

class _DecompteState extends State<Decompte> {
  int s = 5;
  Timer? t;

  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (s <= 1) {
        t?.cancel();
        Navigator.pop(context, true);
      } else {
        setState(() => s--);
      }
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ALERTE SOS'),
      content: Text(
        'Envoi de votre position dans $s s…',
        style: const TextStyle(fontSize: 20),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('ANNULER', style: TextStyle(color: Colors.white)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('ENVOYER MAINTENANT'),
        ),
      ],
    );
  }
}

Future<void> lancerSOS(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Decompte(),
  );
  if (ok == true && context.mounted) await alerteSOS(context);
}

// ---------------------------------------------------------------- accueil

class AccueilPage extends StatefulWidget {
  final void Function(int) onNav;
  const AccueilPage({super.key, required this.onNav});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  List<MapEntry<Centre, double>>? proches;
  bool charge = false;

  Future<void> _localiser() async {
    setState(() => charge = true);
    final pos = await obtenirPosition(context);
    if (!mounted) return;
    setState(() {
      charge = false;
      if (pos != null) proches = store.plusProches(pos.lat, pos.lng, n: 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(120),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          onPressed: () => lancerSOS(context),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sos, size: 48),
              SizedBox(height: 4),
              Text('ALERTE SOS',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              Text('Envoie ma position : favoris, CONIS, centre le plus proche',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 2),
                  minimumSize: const Size.fromHeight(60),
                ),
                onPressed: () => appeler(context, '180'),
                icon: const Icon(Icons.call),
                label: const Text('Pompiers 180', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 2),
                  minimumSize: const Size.fromHeight(60),
                ),
                onPressed: () => appeler(context, '185'),
                icon: const Icon(Icons.call),
                label: const Text('SAMU 185', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(
              child: Text('Centre le plus proche',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            FilledButton.icon(
              onPressed: charge ? null : _localiser,
              icon: charge
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
              label: Text(proches == null ? 'Localiser' : 'Actualiser'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (proches == null)
          const Text('Appuyez sur « Localiser » pour trouver les centres autour de vous (GPS, sans internet).',
              style: TextStyle(color: Colors.white70)),
        if (proches != null && proches!.isEmpty)
          const Text('Aucun centre avec coordonnées dans les données.'),
        if (proches != null)
          for (final e in proches!)
            Card(
              child: ListTile(
                title: Text(e.key.nom,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    '${km(e.value)} · ${e.key.zone.isEmpty ? e.key.type : e.key.zone}'),
                trailing: IconButton(
                  icon: const Icon(Icons.call, color: orange, size: 30),
                  onPressed: () => appeler(context, e.key.numeros.first),
                ),
                onTap: () => showActions(context, e.key.nom, e.key.numeros.first),
              ),
            ),
        if (proches != null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Distance à vol d\'oiseau, depuis la position approximative de la ville du centre.',
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
          ),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const Icon(Icons.monitor_heart, color: orange, size: 32),
            title: const Text('Minuteur de massage cardiaque',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Rythme de 110 par minute'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute<void>(builder: (_) => const CprPage())),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.health_and_safety, color: orange, size: 32),
            title: const Text('Conduites à tenir',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Accident, incendie, malaise (lecture vocale)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => widget.onNav(2),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- annuaire

class CentreCard extends StatelessWidget {
  final Centre centre;
  const CentreCard({super.key, required this.centre});

  @override
  Widget build(BuildContext context) {
    final fav = store.favs.contains(centre.id);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(centre.nom,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: fav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                  icon: Icon(fav ? Icons.star : Icons.star_border,
                      color: fav ? orange : Colors.white70, size: 28),
                  onPressed: () async {
                    final e = await store.basculerFavori(centre.id);
                    if (e != null && context.mounted) msg(context, e);
                  },
                ),
              ],
            ),
            if (centre.zone.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8, right: 8),
                child: Text(centre.zone,
                    style: const TextStyle(color: Colors.white70)),
              ),
            if (centre.numeros.isEmpty)
              const Text('Numéro non pourvu',
                  style: TextStyle(fontStyle: FontStyle.italic))
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final n in centre.numeros)
                    ActionChip(
                      avatar: const Icon(Icons.call, size: 18, color: nuit),
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      label: Text(formatNumero(n),
                          style: const TextStyle(
                              color: nuit, fontWeight: FontWeight.bold)),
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
  const AnnuairePage({super.key});

  @override
  State<AnnuairePage> createState() => _AnnuairePageState();
}

class _AnnuairePageState extends State<AnnuairePage> {
  String q = '';
  String type = 'CPC';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final t = norm(q.trim());
        final liste = store.centres.where((c) {
          if (type == 'FAV') {
            if (!store.favs.contains(c.id)) return false;
          } else if (c.type != type) {
            return false;
          }
          return t.isEmpty ||
              norm('${c.nom} ${c.zone} ${c.numeros.join(' ')}').contains(t);
        }).toList();
        final choix = <String, String>{
          'CPC': 'CPC',
          'GSPM': 'GSPM',
          'CONIS': 'CONIS',
          'FAV': '★ Favoris ${store.favs.length}/5',
        };
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Rechercher une ville ou une localité…',
                ),
                onChanged: (v) => setState(() => q = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final e in choix.entries)
                    ChoiceChip(
                      label: Text(e.value),
                      selected: type == e.key,
                      selectedColor: orange,
                      labelStyle: TextStyle(
                          color: type == e.key ? nuit : Colors.white,
                          fontWeight: FontWeight.bold),
                      onSelected: (_) => setState(() => type = e.key),
                    ),
                ],
              ),
            ),
            Expanded(
              child: liste.isEmpty
                  ? Center(
                      child: Text(type == 'FAV'
                          ? 'Aucun favori. Appuyez sur l\'étoile d\'un centre (5 maximum).'
                          : 'Aucun résultat'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      itemCount: liste.length,
                      itemBuilder: (_, i) => CentreCard(centre: liste[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ----------------------------------------------------------------- guides

class GuidesPage extends StatefulWidget {
  const GuidesPage({super.key});

  @override
  State<GuidesPage> createState() => _GuidesPageState();
}

class _GuidesPageState extends State<GuidesPage> {
  final tts = FlutterTts();
  int? lecture;

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  Future<void> _lire(int i) async {
    try {
      final ok = await tts.isLanguageAvailable('fr-FR');
      if (ok != true && ok != 1) {
        if (!mounted) return;
        msg(context,
            'Voix française absente. Installez-la : Réglages du téléphone > Synthèse vocale.');
        return;
      }
      await tts.setLanguage('fr-FR');
      await tts.setSpeechRate(0.45);
      tts.setCompletionHandler(() {
        if (mounted) setState(() => lecture = null);
      });
      final g = guides[i];
      final texte = '${g.titre}. ' +
          [
            for (var k = 0; k < g.etapes.length; k++)
              'Étape ${k + 1}. ${g.etapes[k]}'
          ].join(' ');
      setState(() => lecture = i);
      await tts.speak(pourVoix(texte));
    } catch (_) {
      if (!mounted) return;
      setState(() => lecture = null);
      msg(context, 'Lecture vocale indisponible sur ce téléphone.');
    }
  }

  Future<void> _stop() async {
    await tts.stop();
    if (mounted) setState(() => lecture = null);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => appeler(context, '180'),
                icon: const Icon(Icons.local_fire_department),
                label: const Text('Pompiers 180'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => appeler(context, '185'),
                icon: const Icon(Icons.medical_services),
                label: const Text('SAMU 185'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.monitor_heart, color: orange, size: 32),
            title: const Text('Minuteur de massage cardiaque',
                style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute<void>(builder: (_) => const CprPage())),
          ),
        ),
        for (var i = 0; i < guides.length; i++)
          Card(
            child: ExpansionTile(
              leading: Icon(guides[i].icone, color: guides[i].couleur, size: 30),
              title: Text(guides[i].titre,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: lecture == i
                      ? FilledButton.icon(
                          onPressed: _stop,
                          icon: const Icon(Icons.stop),
                          label: const Text('Arrêter la lecture'),
                        )
                      : FilledButton.icon(
                          onPressed: () => _lire(i),
                          icon: const Icon(Icons.volume_up),
                          label: const Text('Lire à voix haute'),
                        ),
                ),
                const SizedBox(height: 8),
                for (var k = 0; k < guides[i].etapes.length; k++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('${k + 1}. ${guides[i].etapes[k]}',
                        style: const TextStyle(fontSize: 16, height: 1.3)),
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

// ---------------------------------------------------------------- journal

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final j = store.journal;
        if (j.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Aucune alerte enregistrée.\nLes alertes SOS et les envois de position apparaîtront ici.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: orange),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Vider le journal ?'),
                      content: const Text('Toutes les alertes enregistrées seront effacées.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Annuler',
                                style: TextStyle(color: Colors.white))),
                        FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Vider')),
                      ],
                    ),
                  );
                  if (ok == true) await store.viderJournal();
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Vider le journal'),
              ),
            ),
            for (final e in j)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${e['type'] ?? ''}',
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: orange),
                      ),
                      Text(() {
                        final d = DateTime.tryParse('${e['t']}')?.toLocal();
                        return d == null ? '' : fmtDate(d);
                      }()),
                      const SizedBox(height: 6),
                      Text(((e['dest'] as List?) ?? const []).join('\n')),
                      if ('${e['lien'] ?? ''}'.isNotEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: Colors.white),
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: '${e['lien']}'));
                              if (context.mounted) msg(context, 'Lien de position copié.');
                            },
                            icon: const Icon(Icons.copy, size: 18),
                            label: const Text('Copier le lien de position'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// --------------------------------------------------------------- réglages

class ReglagesPage extends StatelessWidget {
  const ReglagesPage({super.key});

  Future<void> _importer(BuildContext context) async {
    try {
      final r = await FilePicker.platform
          .pickFiles(type: FileType.any, withData: true);
      if (r == null || r.files.isEmpty) return;
      final bytes = r.files.first.bytes;
      if (bytes == null) {
        if (context.mounted) msg(context, 'Impossible de lire ce fichier.');
        return;
      }
      final n = await store.importerCsv(utf8.decode(bytes, allowMalformed: true));
      if (!context.mounted) return;
      msg(
          context,
          n > 0
              ? '$n centres importés.'
              : 'Fichier non reconnu. Format : type;nom;zone;numeros;lat;lng');
    } catch (_) {
      if (context.mounted) msg(context, 'Import impossible.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Card(
              child: SwitchListTile(
                title: const Text('Texte agrandi'),
                subtitle: const Text('Pour lire plus facilement, même avec des gants'),
                value: store.grandTexte,
                activeColor: orange,
                onChanged: store.definirGrandTexte,
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mise à jour des numéros',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                        '${store.centres.length} centres chargés (${store.importe ? 'fichier importé' : 'données d’origine'}).'),
                    const SizedBox(height: 8),
                    const Text(
                      'Modifiez le fichier centres.csv dans Excel (colonnes : type ; nom ; zone ; numeros ; lat ; lng, '
                      'numéros séparés par /), enregistrez-le en CSV UTF-8, copiez-le sur le téléphone, puis importez-le ici. '
                      'Aucune réinstallation nécessaire.',
                      style: TextStyle(fontSize: 14, height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _importer(context),
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Importer un fichier CSV'),
                    ),
                    if (store.importe)
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        onPressed: () async {
                          await store.reinitialiserCentres();
                          if (context.mounted) msg(context, 'Données d’origine restaurées.');
                        },
                        child: const Text('Revenir aux données d’origine'),
                      ),
                  ],
                ),
              ),
            ),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Annuaire Urgence CPC · version 2\n\n'
                  'Fonctionne hors ligne. L\'alerte SOS ouvre l\'application SMS avec le message et les destinataires '
                  'déjà remplis : appuyez sur « Envoyer ». Les distances aux centres sont indicatives.',
                  style: TextStyle(fontSize: 14, height: 1.35),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
