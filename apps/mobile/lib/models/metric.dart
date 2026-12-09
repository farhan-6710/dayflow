import 'package:flutter/widgets.dart' show IconData;

/// Which pale tile sits behind a metric's icon.
enum MetricTone { neutral, warm, amber }

/// One summary number with its label and icon.
class Metric {
  const Metric({
    required this.label,
    required this.value,
    required this.icon,
    this.tone = MetricTone.neutral,
  });

  final String label;
  final String value;
  final IconData icon;
  final MetricTone tone;
}
