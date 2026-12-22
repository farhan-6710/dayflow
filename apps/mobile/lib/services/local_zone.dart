import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The phone's time zone, for scheduling reminder alerts at local time.
abstract final class LocalZone {
  static bool _loaded = false;

  /// Sets `tz.local` to the phone's zone and returns its name.
  /// The full zone data is loaded because many phones report old names
  /// ("Asia/Calcutta", "US/Pacific") that the smaller data set leaves out.
  static Future<String> apply() async {
    if (!_loaded) {
      tz_data.initializeTimeZones();
      _loaded = true;
    }
    final zone = await FlutterTimezone.getLocalTimezone();
    final name = zone.identifier;
    tz.setLocalLocation(_locationOf(name));
    return name;
  }

  /// An unknown zone falls back to UTC: each alert still fires at the right
  /// moment, only shifting by an hour across a daylight-saving change.
  static tz.Location _locationOf(String name) {
    try {
      return tz.getLocation(name);
    } on tz.LocationNotFoundException catch (e) {
      debugPrint('Unknown time zone "$name", using UTC: $e');
      return tz.UTC;
    }
  }
}
