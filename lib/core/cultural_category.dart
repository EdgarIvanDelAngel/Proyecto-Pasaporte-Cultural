import 'package:flutter/material.dart';

/// Categorías culturales oficiales de Pasaporte Cultural.
///
/// Se utilizan de forma consistente en filtros, reglas de retos, formularios y datos semilla.
enum CulturalCategory {
  museo(
    key: 'museo',
    label: 'Museo',
    pluralLabel: 'Museos',
    icon: Icons.museum_outlined,
    colorValue: 0xFF2E5A88,
  ),
  galeria(
    key: 'galeria',
    label: 'Galería',
    pluralLabel: 'Galerías',
    icon: Icons.palette_outlined,
    colorValue: 0xFFB5543E,
  ),
  centroCultural(
    key: 'centro_cultural',
    label: 'Centro cultural',
    pluralLabel: 'Centros culturales',
    icon: Icons.theater_comedy_outlined,
    colorValue: 0xFF2D7A5E,
  );

  final String key;
  final String label;
  final String pluralLabel;
  final IconData icon;
  final int colorValue;

  const CulturalCategory({
    required this.key,
    required this.label,
    required this.pluralLabel,
    required this.icon,
    required this.colorValue,
  });

  Color get color => Color(colorValue);

  static CulturalCategory fromKey(String rawKey) {
    final normalized = rawKey.trim().toLowerCase();
    for (final category in CulturalCategory.values) {
      if (category.key == normalized ||
          category.label.toLowerCase() == normalized) {
        return category;
      }
    }
    throw ArgumentError('Categoría cultural no reconocida: "$rawKey".');
  }
}
