import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/cache/hive_service.dart';
import 'features/notifications/services/fcm_service.dart';
import 'firebase_options.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// Background FCM messages (app killed/backgrounded) are handled by a
/// top-level function per Firebase's plugin requirements.
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundMessageHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundMessageHandler);

  await HiveService.init();
  await FcmService.initialize(navigatorKey: navigatorKey);

  runApp(const ProviderScope(child: KhetoraApp()));
}
