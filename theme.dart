import 'package:flutter/material.dart';

const nuit = Color(0xFF0B1F3A);
const nuit2 = Color(0xFF16345F);
const nuitProfond = Color(0xFF081528);
const orange = Color(0xFFFF7A00);

ThemeData themeApp() {
  final base = ColorScheme.fromSeed(seedColor: nuit, brightness: Brightness.dark);
  final cs = base.copyWith(
    primary: orange,
    onPrimary: nuit,
    secondary: orange,
    onSecondary: nuit,
    primaryContainer: orange,
    onPrimaryContainer: nuit,
    secondaryContainer: orange,
    onSecondaryContainer: nuit,
    surface: nuit,
    onSurface: Colors.white,
    surfaceContainerLow: nuit2,
    surfaceContainer: nuit2,
    surfaceContainerHigh: nuit2,
    outline: Colors.white54,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: nuit,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: nuit2,
      hintStyle: const TextStyle(color: Colors.white60),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

class Logo extends StatelessWidget {
  final double taille;
  const Logo({super.key, this.taille = 36});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: taille,
      height: taille,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield, size: taille, color: Colors.white),
          Icon(Icons.add, size: taille * 0.7, color: orange),
        ],
      ),
    );
  }
}
