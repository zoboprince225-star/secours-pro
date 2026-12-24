import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

final store = Store();

List<String> _champs(String ligne, String d) {
  final out = <String>[];
  final b = StringBuffer();
  var q = false;
  for (var i = 0; i < ligne.length; i++) {
    final ch = ligne[i];
    if (ch == '"') {
      if (q && i + 1 < ligne.length && ligne[i + 1] == '"') {
        b.write('"');
        i++;
      } else {
        q = !q;
      }
    } else if (ch == d && !q) {
      out.add(b.toString());
      b.clear();
    } else {
      b.write(ch);
    }
  }
  out.add(b.toString());
  return out.map((e) => e.trim()).toList();
}

double? _dbl(String s) => double.tryParse(s.replaceAll(',', '.').trim());

/// Colonnes : type;nom;zone;numeros;lat;lng  (numéros séparés par /)
List<Centre> parseCsv(String txt) {
  final t = txt.replaceFirst('\uFEFF', '');
  final lignes =
      t.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
  if (lignes.isEmpty) return [];
  final d = lignes.first.contains(';')
      ? ';'
      : (lignes.first.contains('\t') ? '\t' : ',');
  final res = <Centre>[];
  for (final l in lignes) {
    final f = _champs(l, d);
    if (f.length < 4) continue;
    final type = f[0].toUpperCase();
    if (!['CPC', 'GSPM', 'CONIS'].contains(type)) continue;
    final nom = f[1];
    if (nom.isEmpty) continue;
    final nums = f[3]
        .split(RegExp(r'[/|]'))
        .map((e) => e.replaceAll(RegExp(r'\D'), ''))
        .where((e) => e.isNotEmpty)
        .map((e) => e.length == 9 ? '0$e' : e)
        .toList();
    final lat = f.length > 4 ? _dbl(f[4]) : null;
    final lng = f.length > 5 ? _dbl(f[5]) : null;
    res.add(Centre(type, nom, f[2], nums, lat, lng));
  }
  return res;
}

class Store extends ChangeNotifier {
  static const maxFavs = 5;

  List<Centre> centres = centresParDefaut;
  List<String> favs = [];
  List<Map<String, dynamic>> journal = [];
  bool grandTexte = false;
  bool importe = false;
  SharedPreferences? _prefs;

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    favs = p.getStringList('favs') ?? [];
    grandTexte = p.getBool('grandTexte') ?? false;
    final csv = p.getString('centres_csv');
    if (csv != null) {
      final l = parseCsv(csv);
      if (l.isNotEmpty) {
        centres = l;
        importe = true;
      }
    }
    final j = p.getString('journal');
    if (j != null) {
      try {
        journal = (jsonDecode(j) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } catch (_) {
        journal = [];
      }
    }
    notifyListeners();
  }

  Future<String?> basculerFavori(String id) async {
    final f = [...favs];
    if (f.contains(id)) {
      f.remove(id);
    } else {
      if (f.length >= maxFavs) {
        return "Maximum 5 favoris. Retirez-en un d'abord.";
      }
      f.add(id);
    }
    favs = f;
    await _prefs?.setStringList('favs', f);
    notifyListeners();
    return null;
  }

  Future<void> definirGrandTexte(bool v) async {
    grandTexte = v;
    await _prefs?.setBool('grandTexte', v);
    notifyListeners();
  }

  Future<int> importerCsv(String txt) async {
    final l = parseCsv(txt);
    if (l.isEmpty) return 0;
    centres = l;
    importe = true;
    await _prefs?.setString('centres_csv', txt);
    notifyListeners();
    return l.length;
  }

  Future<void> reinitialiserCentres() async {
    centres = centresParDefaut;
    importe = false;
    await _prefs?.remove('centres_csv');
    notifyListeners();
  }

  Future<void> logAlerte(String type, List<String> dest, String lien) async {
    journal.insert(0, {
      't': DateTime.now().toIso8601String(),
      'type': type,
      'dest': dest,
      'lien': lien,
    });
    if (journal.length > 200) journal = journal.sublist(0, 200);
    await _prefs?.setString('journal', jsonEncode(journal));
    notifyListeners();
  }

  Future<void> viderJournal() async {
    journal = [];
    await _prefs?.remove('journal');
    notifyListeners();
  }

  List<MapEntry<Centre, double>> plusProches(double lat, double lng,
      {int n = 3}) {
    final l = centres
        .where((c) =>
            c.lat != null &&
            c.lng != null &&
            c.numeros.isNotEmpty &&
            c.type != 'CONIS')
        .map((c) => MapEntry(
            c, Geolocator.distanceBetween(lat, lng, c.lat!, c.lng!)))
        .toList();
    l.sort((a, b) => a.value.compareTo(b.value));
    return l.take(n).toList();
  }
}
