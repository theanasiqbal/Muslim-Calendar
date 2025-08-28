import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:muslim_calendar/app.dart';

import 'initApp.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await initApp();
  runApp(const App());
}

