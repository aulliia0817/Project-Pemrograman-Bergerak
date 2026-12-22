import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Satu orang (teman) di aplikasi.
class Person {
  const Person({
    required this.id,
    required this.name,
    required this.color,
    this.subtitle,
  });

  final String id;
  final String name;
  final Color color;

  /// Mis. "Kamu · yang membuat tagihan".
  final String? subtitle;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
  bool get isMe => id == People.kamu.id;
}

/// Teman contoh dari desain Figma.
class People {
  People._();

  static const kamu = Person(id: 'kamu', name: 'Kamu', color: AppColors.avatarKamu);
  static const rina = Person(id: 'rina', name: 'Rina', color: AppColors.avatarRina);
  static const dimas = Person(id: 'dimas', name: 'Dimas', color: AppColors.avatarDimas);
  static const sari = Person(id: 'sari', name: 'Sari', color: AppColors.avatarSari);

  static const all = [kamu, rina, dimas, sari];

  static const _palette = [
    AppColors.avatarKamu,
    AppColors.avatarRina,
    AppColors.avatarDimas,
    AppColors.avatarSari,
  ];

  /// Membuat teman baru dengan warna avatar bergilir.
  static Person create(String name, int index) => Person(
        id: '${name.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        color: _palette[index % _palette.length],
      );
}
