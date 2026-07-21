import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsRecord {
  final String analyticsId;
  final String patientId;
  final String riskLevel;
  final String predictionType;
  final String recommendation;
  final bool anomalyDetected;
  final DateTime generatedDate;

  AnalyticsRecord({
    required this.analyticsId,
    required this.patientId,
    required this.riskLevel,
    required this.predictionType,
    required this.recommendation,
    required this.anomalyDetected,
    required this.generatedDate,
  });

  factory AnalyticsRecord.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
    }

    return AnalyticsRecord(
      analyticsId: map['analyticsId']?.toString() ?? '',
      patientId: map['patientId']?.toString() ?? '',
      riskLevel: map['riskLevel']?.toString() ?? 'Low Risk',
      predictionType: map['predictionType']?.toString() ?? 'General',
      recommendation: map['recommendation']?.toString() ?? '',
      anomalyDetected: map['anomalyDetected'] as bool? ?? false,
      generatedDate: parseDate(map['generatedDate']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'analyticsId': analyticsId,
      'patientId': patientId,
      'riskLevel': riskLevel,
      'predictionType': predictionType,
      'recommendation': recommendation,
      'anomalyDetected': anomalyDetected,
      'generatedDate': Timestamp.fromDate(generatedDate),
    };
  }
}
