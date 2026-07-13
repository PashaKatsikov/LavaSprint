import 'package:flutter/material.dart';

/// The seven volcanic mineral colors used to fill the vessels.
enum MineralColor { cyan, green, gold, orange, red, blue, violet }

extension MineralColorAssets on MineralColor {
  static const String _base = 'assets/Lava_Sprint_gameplay_assets/';

  String get asset {
    switch (this) {
      case MineralColor.cyan:
        return '${_base}cyan_volcanic_mineral_crystal_stone_asset.webp';
      case MineralColor.green:
        return '${_base}emerald-green_volcanic_mineral_crystal_stone_asset.webp';
      case MineralColor.gold:
        return '${_base}golden_yellow_volcanic_mineral_crystal_stone_asset.webp';
      case MineralColor.orange:
        return '${_base}molten_orange_volcanic_mineral_crystal_stone_asset.webp';
      case MineralColor.red:
        return '${_base}ruby_red_volcanic_mineral_crystal_stone_asset.webp';
      case MineralColor.blue:
        return '${_base}sapphire_blue_volcanic_mineral_crystal_stone_asset.webp';
      case MineralColor.violet:
        return '${_base}violet_volcanic_mineral_crystal_stone_asset.webp';
    }
  }

  /// Approximate solid color used for glows, particles and UI accents.
  Color get uiColor {
    switch (this) {
      case MineralColor.cyan:
        return const Color(0xFF35E4E0);
      case MineralColor.green:
        return const Color(0xFF2ECC71);
      case MineralColor.gold:
        return const Color(0xFFFFC93C);
      case MineralColor.orange:
        return const Color(0xFFFF7A29);
      case MineralColor.red:
        return const Color(0xFFE8342A);
      case MineralColor.blue:
        return const Color(0xFF2D7DF6);
      case MineralColor.violet:
        return const Color(0xFF9B4DFF);
    }
  }
}
