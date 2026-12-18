import 'package:flutter/widgets.dart' show Color;

/// A project's stored colour (`color_hex`) is a key, as on web
/// (`projectColors.js`): each preset shows as its softer theme shade.
abstract final class ProjectColors {
  static const _shades = {
    '#ff7e21': Color(0xFFCF7A45),
    '#e25505': Color(0xFFB0573A),
    '#3b82f6': Color(0xFF5577A3),
    '#10b981': Color(0xFF4D8A6C),
    '#8b5cf6': Color(0xFF7B679F),
    '#ec4899': Color(0xFFB0637F),
    '#f59e0b': Color(0xFFC09040),
  };

  /// The keys a new project picks from, in turn.
  static final presets = [..._shades.keys];

  /// The shade of a preset, the colour itself for any other hex value, and
  /// the first preset for text that is no colour.
  static Color of(String hex) {
    final key = hex.trim().toLowerCase();
    final value = int.tryParse(key.replaceFirst('#', ''), radix: 16);
    final isHex = key.length == 7 && value != null;
    return _shades[key] ??
        (isHex ? Color(0xFF000000 | value) : _shades.values.first);
  }
}
