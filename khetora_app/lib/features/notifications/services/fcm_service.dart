import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Handles Firebase Cloud Messaging setup: permission request, token
/// retrieval (sent to the backend at login - see AuthRepository), and
/// foreground/background message display. Call [FcmService.initialize]
/// once from main() after Firebase.initializeApp().
class FcmService {
  FcmService._();

  static final _messaging = FirebaseMessaging.instance;

  static Future<void> initialize({required GlobalKey<NavigatorState> navigatorKey}) async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification != null) {
        Fluttertoast.showToast(msg: '${notification.title}: ${notification.body}');
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      // Deep-link handling: message.data contains {"listing_type": ..., "listing_id": ...}
      // or {"conversation_id": ...} as set by apps.notifications.services on the backend.
      // Wire this into navigatorKey.currentContext's GoRouter once specific
      // deep-link routes are finalized for push-driven navigation.
    });
  }

  static Future<String?> getToken() => _messaging.getToken();
}
