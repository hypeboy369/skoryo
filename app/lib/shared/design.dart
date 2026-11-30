import 'package:flutter/material.dart';

abstract final class Design {
  static const green = Color(0xff308659);
  static const club = TeamPalette(Color(0xff17334a), Color(0xffffcf75));
  static const gap = 12.0;
  static const inset = 16.0;
  static const tablet = 600.0;
  static const desktop = 1024.0;

  static ThemeData theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: green, brightness: brightness),
    typography: Typography.material2021(),
    useMaterial3: true,
  );
}

class TeamPalette {
  const TeamPalette(this.primary, this.secondary);
  final Color primary;
  final Color secondary;
}
