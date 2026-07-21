import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotificationModel {
  final String notificationId;
  final String title;
  final String message;
  final String patientId;
  final bool isRead;
  final DateTime createdAt;

  AppNotificationModel({
    required this.notificationId,
    required this.title,
    required this.message,
    required this.patientId,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotificationModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
    }

    return AppNotificationModel(
      notificationId: map['notificationId']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      message: map['message']?.toString() ?? '',
      patientId: map['patientId']?.toString() ?? '',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'notificationId': notificationId,
      'title': title,
      'message': message,
      'patientId': patientId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
