import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class CloudMessaging {
  void Function(RemoteMessage)? onNotificationClick;
  CloudMessaging();
  final FirebaseMessaging messaging = FirebaseMessaging
      .instance; // the main class of messaging , the role is to recieve the notification
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  Future<void> initialize() async {
    // goes to be called in main.dart after Firebase.initializeApp
    // الجزء اللي بيتكرر (حفظ التوكن على اليوزر الحالي) - يحصل كل مرة
    await getAndSaveToken();

    // الجزء اللي مينفعش يتكرر (الـ listeners) - مرة واحدة بس
    if (_isInitialized) {
      print('CloudMessaging listeners already set up, skipping...');
      return;
    }

    await requestPermission();
    await listenToTokenRefresh();
    await initializeLocalNotifications();
    await createNotificationChannel();
    await listenToForegroundMessages();
    await listenToNotificationClick();
    await checkInitialMessage();

    _isInitialized = true;
  }

  Future<void> requestPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      // request permission from the user to show notification
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // if the user granted permission -> will be authorized
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }

  Future<void> getAndSaveToken() async {
    try {
      final token = await messaging.getToken();
      await saveTokentoFirebase(token);
    } on FirebaseException catch (error) {
      debugPrint('FCM token unavailable: ${error.message ?? error.code}');
    } catch (error) {
      debugPrint('FCM token unavailable: $error');
    }
  }

  Future<void> saveTokentoFirebase(String? token) async {
    final userId = FirebaseAuth
        .instance
        .currentUser
        ?.uid; // store the token in firebase firestore under the user document, so we can send notification to this user
    if (userId != null) {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'fcmToken': token,
      });
    }
  }

  Future<void> clearTokenForCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);
    await userDoc.set({
      'fcmToken': FieldValue.delete(),
    }, SetOptions(merge: true));

    await messaging.deleteToken();
  }

  Future<void> listenToTokenRefresh() async {
    messaging.onTokenRefresh.listen((newToken) async {
      try {
        await saveTokentoFirebase(newToken);
      } on FirebaseException catch (error) {
        debugPrint(
          'FCM token refresh unavailable: ${error.message ?? error.code}',
        );
      } catch (error) {
        debugPrint('FCM token refresh unavailable: $error');
      }
    });
  }

  Future<void> initializeLocalNotifications() async {
    // local notification class is resposible for showing notification when the app is in foreground
    const AndroidInitializationSettings
    initializationSettingsAndroid = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    ); // android initialization settings is used to set the icon of the notification
    final InitializationSettings
    initializationSettings = InitializationSettings(
      android:
          initializationSettingsAndroid, // put android initialization settings in the initialization settings
    );
    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  Future<void> createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'car_style_channel',
      'car_style_notifications',
      importance: Importance.high,
      playSound: true,
      description: 'General notifications',
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<void> listenToForegroundMessages() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message
          .notification; // notification is the object that contains the title and body of the notification
      if (notification == null) {
        return;
      }
      flutterLocalNotificationsPlugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'car_style_channel',
            'car_style_notifications',
            importance: Importance.high,
            playSound: true,
          ),
        ),
      );
    });
  }

  Future<void> listenToNotificationClick() async {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      onNotificationClick?.call(message);
    });
  }

  Future<void> checkInitialMessage() async {
    final RemoteMessage? message = await FirebaseMessaging.instance
        .getInitialMessage();

    if (message == null) return;

    onNotificationClick?.call(message);
  }
}

@pragma('vm:entry-point') // to ensure this function is not tree-shaken away
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print("Background Message: ${message.messageId}");
}
