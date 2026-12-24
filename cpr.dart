import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'actions.dart';
import 'theme.dart';

class CprPage extends StatefulWidget {
  const CprPage({super.key});

  @override
  State<CprPage> createState() => _CprPageState();
}

class _CprPageState extends State<CprPage> {
  static const bpm = 110;
  static const cycle = 39; // 30 compressions + 9 temps de pause (~5 s)
  Timer? _timer;
  final _sw = Stopwatch();
  bool actif = false;
  bool mode302 = true;
  int tick = 0;
  bool pulse = false;

  bool get enCompression => !mode302 || (tick % cycle) < 30;

  void _beat() {
    if (enCompression) {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.click);
    }
    if (mounted) setState(() => pulse = !pulse);
  }

  void _demarrer() {
    tick = 0;
    _sw
      ..reset()
      ..start();
    actif = true;
    WakelockPlus.enable();
    _beat();
    _timer = Timer.periodic(Duration(milliseconds: 60000 ~/ bpm), (_) {
      tick++;
      _beat();
    });
    setState(() {});
  }

  void _arreter() {
    _timer?.cancel();
    _sw.stop();
    actif = false;
    WakelockPlus.disable();
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  String get _duree {
    final s = _sw.elapsed.inSeconds;
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final comp = enCompression;
    final numero = mode302
        ? ((tick % cycle) < 30 ? '${(tick % cycle) + 1}' : '2')
        : '${tick + 1}';
    final taille = pulse ? 250.0 : 220.0;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: nuit,
        foregroundColor: Colors.white,
        title: const Text('Massage cardiaque'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => appeler(context, '180'),
                  icon: const Icon(Icons.call),
                  label: const Text('Appeler le 180'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => appeler(context, '185'),
                  icon: const Icon(Icons.call),
                  label: const Text('SAMU 185'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Cycles 30 compressions / 2 insufflations'),
            subtitle: const Text('Désactivé : massage continu seul'),
            value: mode302,
            onChanged: actif ? null : (v) => setState(() => mode302 = v),
          ),
          const SizedBox(height: 12),
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: taille,
              height: taille,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: actif ? (comp ? orange : Colors.white) : nuit2,
                border: Border.all(color: orange, width: 4),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actif ? numero : '110',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: actif ? nuit : Colors.white,
                    ),
                  ),
                  Text(
                    actif ? (comp ? 'COMPRESSEZ' : 'INSUFFLATIONS') : 'par minute',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: actif ? nuit : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              actif
                  ? 'Durée $_duree   ·   Cycles complets ${tick ~/ cycle}'
                  : 'Prêt',
              style: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(72),
              backgroundColor: actif ? Colors.white : orange,
              foregroundColor: nuit,
            ),
            onPressed: actif ? _arreter : _demarrer,
            child: Text(actif ? 'ARRÊTER' : 'DÉMARRER',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Victime allongée sur le dos, sur un plan dur. Talon d\'une main au centre de la poitrine, '
            'l\'autre main dessus, bras tendus. Enfoncez de 5 à 6 cm (adulte), laissez remonter '
            'complètement, au rythme du battement. Les insufflations ne se font que si vous y êtes formé. '
            'Ne vous arrêtez pas avant l\'arrivée des secours ou la reprise de la respiration.',
            style: TextStyle(fontSize: 14, height: 1.35),
          ),
        ],
      ),
    );
  }
}
