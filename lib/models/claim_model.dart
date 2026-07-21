import 'package:cloud_firestore/cloud_firestore.dart';

class Claim {
  final String claimId;
  final String patientId;
  final String claimNumber;
  final DateTime claimDate;
  final String claimStatus;
  final double reimbursementAmount;
  final String validationStatus;
  final String validationRemarks;
  final DateTime? processedDate;
  final String createdBy;

  Claim({
    required this.claimId,
    required this.patientId,
    required this.claimNumber,
    required this.claimDate,
    required this.claimStatus,
    required this.reimbursementAmount,
    required this.validationStatus,
    required this.validationRemarks,
    required this.processedDate,
    required this.createdBy,
  });

  factory Claim.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
    }

    DateTime? parseOptionalDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.tryParse(value.toString());
    }

    return Claim(
      claimId: map['claimId']?.toString() ?? '',
      patientId: map['patientId']?.toString() ?? '',
      claimNumber: map['claimNumber']?.toString() ?? '',
      claimDate: parseDate(map['claimDate']),
      claimStatus: map['claimStatus']?.toString() ?? 'Pending',
      reimbursementAmount: (map['reimbursementAmount'] as num?)?.toDouble() ?? 0.0,
      validationStatus: map['validationStatus']?.toString() ?? 'Pending',
      validationRemarks: map['validationRemarks']?.toString() ?? '',
      processedDate: parseOptionalDate(map['processedDate']),
      createdBy: map['createdBy']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'claimId': claimId,
      'patientId': patientId,
      'claimNumber': claimNumber,
      'claimDate': Timestamp.fromDate(claimDate),
      'claimStatus': claimStatus,
      'reimbursementAmount': reimbursementAmount,
      'validationStatus': validationStatus,
      'validationRemarks': validationRemarks,
      'processedDate': processedDate == null ? null : Timestamp.fromDate(processedDate!),
      'createdBy': createdBy,
    };
  }
}
