import 'package:flutter/material.dart';

class Ship {
  const Ship({
    required this.name,
    required this.imo,
    required this.alignment,
    this.showPlaceholder = false,
    this.length = '229.0 m',
    this.breadth = '32.2 m',
    this.depth = '20.5 m',
    this.deadweight = '74,500 MT',
  });

  static const sample = Ship(
    name: 'MV Ocean Star',
    imo: '9823456',
    alignment: Alignment.topCenter,
  );

  final String name;
  final String imo;
  final Alignment alignment;
  final bool showPlaceholder;
  final String length;
  final String breadth;
  final String depth;
  final String deadweight;
}
