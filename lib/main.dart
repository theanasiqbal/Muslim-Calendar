
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:muslim_calendar/app.dart';

import 'package:muslim_calendar/services/hijri_local_notification_service.dart';

import 'firebase_options.dart';
import 'initApp.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await GetStorage.init();
  final locale = await initApp(); // get locale from init
  await HijriNotificationService.initialize();


  await HijriNotificationService.scheduleDailyNotification();

  runApp(App(initialLocale: locale));


}
