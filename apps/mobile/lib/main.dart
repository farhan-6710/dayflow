import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/services/portal_store.dart';
import 'package:dayflow/services/theme_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Read the saved sign-in first, so the app opens on the right screen
  await api.session.load();
  await portal.load();
  await theme.load();
  // Google sign-in and email links come back to the app as dayflow:// links
  AppLinks().uriLinkStream.listen(finishAuthLink);
  runApp(DayFlowApp(data: AppData()));
}
