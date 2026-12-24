import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'store.dart';

class Pos {
  final double lat;
  final double lng;
  final double acc;
  const Pos(this.lat, this.lng, this.acc);

  String get lien =>
      'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';
}

String formatNumero(String n) {
  if (n.length == 10) {
    return '${n.substring(0, 2)} ${n.substring(2, 4)} ${n.substring(4, 6)} ${n.substring(6, 8)} ${n.substring(8)}';
  }
  return n;
}

void msg(BuildContext c, String m) {
  if (!c.mounted) return;
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
}

Future<void> _ouvrir(BuildContext c, Uri uri, String erreur) async {
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) msg(c, erreur);
  } catch (_) {
    msg(c, erreur);
  }
}

Future<void> appeler(BuildContext c, String n) =>
    _ouvrir(c, Uri(scheme: 'tel', path: n), "Impossible d'ouvrir le composeur.");

Future<Pos?> obtenirPosition(BuildContext c) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      msg(c, 'Activez la localisation (GPS) du téléphone.');
      return null;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      msg(c, 'Autorisation de localisation refusée. Activez-la dans les réglages.');
      return null;
    }
    Position? p;
    try {
      p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } catch (_) {
      p = await Geolocator.getLastKnownPosition();
    }
    if (p == null) {
      msg(c, 'Position introuvable. Sortez à découvert et réessayez.');
      return null;
    }
    return Pos(p.latitude, p.longitude, p.accuracy);
  } catch (_) {
    msg(c, 'Localisation impossible.');
    return null;
  }
}

String texteUrgence(Pos p) =>
    'URGENCE ! Je suis ici : ${p.lien} '
    '(lat ${p.lat.toStringAsFixed(6)}, long ${p.lng.toStringAsFixed(6)}, '
    'précision ~${p.acc.round()} m)';

Future<void> envoyerSms(BuildContext c, String n, String nom) async {
  final pos = await obtenirPosition(c);
  if (pos == null || !c.mounted) return;
  await store.logAlerte('SMS position', ['$nom ${formatNumero(n)}'], pos.lien);
  if (!c.mounted) return;
  await _ouvrir(c, Uri.parse('sms:$n?body=${Uri.encodeComponent(texteUrgence(pos))}'),
      "Impossible d'ouvrir les SMS.");
}

Future<void> envoyerWhatsApp(BuildContext c, String n, String nom) async {
  final pos = await obtenirPosition(c);
  if (pos == null || !c.mounted) return;
  await store.logAlerte('WhatsApp position', ['$nom ${formatNumero(n)}'], pos.lien);
  if (!c.mounted) return;
  await _ouvrir(
      c,
      Uri.parse('https://wa.me/225$n?text=${Uri.encodeComponent(texteUrgence(pos))}'),
      "Impossible d'ouvrir WhatsApp.");
}

/// Alerte SOS : SMS groupé (favoris + CONIS + centre le plus proche).
Future<void> alerteSOS(BuildContext c) async {
  final pos = await obtenirPosition(c);
  if (pos == null || !c.mounted) return;

  final cibles = <String, String>{};
  for (final id in store.favs) {
    for (final ce in store.centres.where((x) => x.id == id)) {
      final n = ce.numeros.where((x) => x.length == 10).toList();
      if (n.isNotEmpty) cibles[n.first] = ce.nom;
    }
  }
  for (final ce in store.centres.where((x) => x.type == 'CONIS')) {
    final n = ce.numeros.where((x) => x.length == 10).toList();
    if (n.isNotEmpty) cibles[n.first] = ce.nom;
  }
  for (final e in store.plusProches(pos.lat, pos.lng, n: 1)) {
    final n = e.key.numeros.where((x) => x.length == 10).toList();
    if (n.isNotEmpty) cibles[n.first] = '${e.key.nom} (le plus proche)';
  }
  if (cibles.isEmpty) {
    msg(c, 'Aucun numéro de destinataire disponible.');
    return;
  }
  final nums = cibles.keys.take(7).toList();
  await store.logAlerte(
    'SOS (SMS groupé)',
    [for (final n in nums) '${cibles[n]} ${formatNumero(n)}'],
    pos.lien,
  );
  if (!c.mounted) return;
  await _ouvrir(
    c,
    Uri.parse('sms:${nums.join(',')}?body=${Uri.encodeComponent(texteUrgence(pos))}'),
    "Impossible d'ouvrir les SMS.",
  );
}
