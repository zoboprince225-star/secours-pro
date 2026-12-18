import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

String formatNumero(String n) {
  if (n.length == 10) {
    return '${n.substring(0, 2)} ${n.substring(2, 4)} ${n.substring(4, 6)} ${n.substring(6, 8)} ${n.substring(8)}';
  }
  return n;
}

void _msg(BuildContext c, String m) {
  if (!c.mounted) return;
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
}

Future<void> _ouvrir(BuildContext c, Uri uri, String erreur) async {
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) _msg(c, erreur);
  } catch (_) {
    _msg(c, erreur);
  }
}

Future<void> appeler(BuildContext c, String n) =>
    _ouvrir(c, Uri(scheme: 'tel', path: n), "Impossible d'ouvrir le composeur.");

Future<String?> messagePosition(BuildContext c) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      _msg(c, 'Activez la localisation (GPS) du téléphone.');
      return null;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      _msg(c, 'Autorisation de localisation refusée. Activez-la dans les réglages.');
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
      _msg(c, 'Position introuvable. Sortez à découvert et réessayez.');
      return null;
    }
    final lat = p.latitude.toStringAsFixed(6);
    final lon = p.longitude.toStringAsFixed(6);
    return 'URGENCE ! Je suis ici : https://maps.google.com/?q=$lat,$lon '
        '(lat $lat, long $lon, précision ~${p.accuracy.round()} m)';
  } catch (_) {
    _msg(c, 'Localisation impossible.');
    return null;
  }
}

Future<void> envoyerSms(BuildContext c, String n) async {
  final m = await messagePosition(c);
  if (m == null || !c.mounted) return;
  await _ouvrir(c, Uri.parse('sms:$n?body=${Uri.encodeComponent(m)}'),
      "Impossible d'ouvrir les SMS.");
}

Future<void> envoyerWhatsApp(BuildContext c, String n) async {
  final m = await messagePosition(c);
  if (m == null || !c.mounted) return;
  await _ouvrir(c, Uri.parse('https://wa.me/225$n?text=${Uri.encodeComponent(m)}'),
      "Impossible d'ouvrir WhatsApp.");
}
