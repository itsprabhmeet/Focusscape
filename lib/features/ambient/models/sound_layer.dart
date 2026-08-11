import 'package:flutter/material.dart';

class SoundLayer {
  final String id;
  final String name;
  final IconData icon;
  final Color accentColor;
  double volume;
  bool isActive;

  SoundLayer({
    required this.id,
    required this.name,
    required this.icon,
    required this.accentColor,
    this.volume = 0.5,
    this.isActive = false,
  });

  /// Serialize the mutable state for database storage.
  Map<String, dynamic> toMap() => {
        'sound_id': id,
        'volume': volume,
        'is_active': isActive,
      };

  /// Restore mutable state from a database row onto the matching default layer.
  void applyFromMap(Map<String, dynamic> map) {
    volume = (map['volume'] as num?)?.toDouble() ?? 0.5;
    isActive = (map['is_active'] as int?) == 1;
  }

  static List<SoundLayer> defaultLayers() {
    return [
      SoundLayer(
        id: 'rain',
        name: 'Rain',
        icon: Icons.water_drop_outlined,
        accentColor: const Color(0xFF4FC3F7),
      ),
      SoundLayer(
        id: 'thunder',
        name: 'Thunder',
        icon: Icons.bolt_outlined,
        accentColor: const Color(0xFFFFAB40),
      ),
      SoundLayer(
        id: 'cafe',
        name: 'Café',
        icon: Icons.coffee_outlined,
        accentColor: const Color(0xFFBCAAA4),
      ),
      SoundLayer(
        id: 'waves',
        name: 'Waves',
        icon: Icons.waves_outlined,
        accentColor: const Color(0xFF80DEEA),
      ),
      SoundLayer(
        id: 'fire',
        name: 'Fireplace',
        icon: Icons.local_fire_department_outlined,
        accentColor: const Color(0xFFFF8A65),
      ),
      SoundLayer(
        id: 'wind',
        name: 'Wind',
        icon: Icons.air_outlined,
        accentColor: const Color(0xFFA5D6A7),
      ),
      SoundLayer(
        id: 'birds',
        name: 'Birds',
        icon: Icons.park_outlined,
        accentColor: const Color(0xFFAED581),
      ),
      SoundLayer(
        id: 'whitenoise',
        name: 'White Noise',
        icon: Icons.graphic_eq_outlined,
        accentColor: const Color(0xFFCE93D8),
      ),
    ];
  }
}
