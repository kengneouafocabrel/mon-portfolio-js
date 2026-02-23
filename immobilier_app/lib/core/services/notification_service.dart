import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:immobilier_app/core/constants/app_constants.dart';
import 'package:immobilier_app/data/models/notification_model.dart'
    as app_notif;

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final AwesomeNotifications _awesomeNotifications = AwesomeNotifications();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize timezone
      tz.initializeTimeZones();

      // Configure AwesomeNotifications (timeout pour web)
      await _awesomeNotifications.initialize(
        null,
        [
          NotificationChannel(
            channelKey: AppConstants.notificationChannelId,
            channelName: AppConstants.notificationChannelName,
            channelDescription: AppConstants.notificationChannelDescription,
            defaultColor: Colors.blue,
            ledColor: Colors.white,
            importance: NotificationImportance.High,
            channelShowBadge: true,
            onlyAlertOnce: true,
            playSound: true,
            criticalAlerts: true,
          ),
        ],
      ).timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          print('Notification initialization timeout (web mode)');
          return false;
        },
      );

      // Configure local notifications
      const initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initializationSettingsIOS = DarwinInitializationSettings();
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          _onNotificationTap(response);
        },
      ).timeout(
        const Duration(seconds: 2),
        onTimeout: () {
          print('Local notification initialization timeout (web mode)');
          return false;
        },
      );

      _initialized = true;
    } catch (e) {
      print('Error initializing notifications: $e');
      _initialized = true; // Marquer comme initialisé même en cas d'erreur pour ne pas bloquer l'app
    }
  }

  Future<void> schedulePaymentReminder({
    required String title,
    required String body,
    required DateTime dueDate,
    required String paymentId,
    int daysBefore = 3,
  }) async {
    final reminderDate = dueDate.subtract(Duration(days: daysBefore));

    await _awesomeNotifications.createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: AppConstants.notificationChannelId,
        title: title,
        body: body,
        payload: {'type': 'payment_reminder', 'paymentId': paymentId},
      ),
      schedule: NotificationCalendar(
        year: reminderDate.year,
        month: reminderDate.month,
        day: reminderDate.day,
        hour: 9,
        minute: 0,
        second: 0,
        millisecond: 0,
        repeats: false,
        allowWhileIdle: true,
        preciseAlarm: true,
      ),
    );
  }

  Future<void> scheduleContractRenewalReminder({
    required String title,
    required String body,
    required DateTime renewalDate,
    required String contractId,
    int daysBefore = 30,
  }) async {
    final reminderDate = renewalDate.subtract(Duration(days: daysBefore));

    await _awesomeNotifications.createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: AppConstants.notificationChannelId,
        title: title,
        body: body,
        payload: {'type': 'contract_renewal', 'contractId': contractId},
      ),
      schedule: NotificationCalendar(
        year: reminderDate.year,
        month: reminderDate.month,
        day: reminderDate.day,
        hour: 10,
        minute: 0,
        second: 0,
        millisecond: 0,
        repeats: false,
        allowWhileIdle: true,
        preciseAlarm: true,
      ),
    );
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    await _awesomeNotifications.createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        channelKey: AppConstants.notificationChannelId,
        title: title,
        body: body,
        payload: data != null ? {...data, 'type': type} : {'type': type},
      ),
    );
  }

  Future<void> showPaymentSuccessNotification({
    required String amount,
    required String reference,
  }) async {
    await showInstantNotification(
      title: 'Paiement réussi',
      body:
          'Votre paiement de $amount pour la référence $reference a été traité avec succès.',
      type: 'payment_success',
      data: {'amount': amount, 'reference': reference},
    );
  }

  Future<void> showPaymentReminderNotification({
    required String amount,
    required DateTime dueDate,
    required String reference,
  }) async {
    final formattedDate = '${dueDate.day}/${dueDate.month}/${dueDate.year}';

    await showInstantNotification(
      title: 'Rappel de paiement',
      body:
          'Pensez à régler votre loyer de $amount avant le $formattedDate (Réf: $reference)',
      type: 'payment_reminder',
      data: {
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'reference': reference
      },
    );
  }

  Future<void> showDocumentReadyNotification({
    required String documentType,
    required String documentName,
  }) async {
    await showInstantNotification(
      title: 'Document prêt',
      body: 'Votre $documentType "$documentName" est maintenant disponible.',
      type: 'document_ready',
      data: {'documentType': documentType, 'documentName': documentName},
    );
  }

  Future<List<app_notif.NotificationModel>> getPendingNotifications() async {
    final pendingNotifications =
        await _awesomeNotifications.listScheduledNotifications();

    return pendingNotifications.map((notification) {
      return app_notif.NotificationModel(
        notificationId: notification.content!.id.toString(),
        userId: '',
        title: notification.content!.title ?? '',
        message: notification.content!.body ?? '',
        type: notification.content!.payload?['type'] ?? 'general',
        data: notification.content!.payload,
        read: false,
        createdAt: DateTime.now(),
      );
    }).toList();
  }

  Future<void> cancelNotification(int id) async {
    await _awesomeNotifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _awesomeNotifications.cancelAll();
  }

  Future<bool> requestNotificationPermissions() async {
    return await _awesomeNotifications.requestPermissionToSendNotifications();
  }

  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null) {
      final data = jsonDecode(payload);
      _handleNotificationTap(data);
    }
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    final type = data['type'];

    switch (type) {
      case 'payment_reminder':
        // Navigate to payment details
        break;
      case 'contract_renewal':
        // Navigate to contract renewal
        break;
      case 'payment_success':
        // Show payment success details
        break;
      case 'document_ready':
        // Open document
        break;
    }
  }

  Future<void> rescheduleAllNotifications({
    required List<app_notif.NotificationModel> notifications,
  }) async {
    await cancelAllNotifications();

    for (final notification in notifications) {
      if (notification.isPaymentReminder) {
        // Reschedule payment reminder
      } else if (notification.isContractRenewal) {
        // Reschedule contract renewal
      }
    }
  }
}
