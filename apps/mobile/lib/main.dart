import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const DayFlowApp());
}
