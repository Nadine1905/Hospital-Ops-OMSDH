import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String patientId;
  final String philHealthNo;
  final String fullName;
  final String sex;
  final DateTime birthDate;
  final String barangay;
  final String contactNumber;
  final DateTime registrationDate;
  final String patientStatus;
  final bool fpeCompleted;
  final bool consultationCompleted;
  final DateTime? lastConsultation;
  final String createdBy;
  final DateTime createdAt;

  Patient({
    required this.patientId,
    required this.philHealthNo,
    required this.fullName,
    required this.sex,
    required this.birthDate,
    required this.barangay,
    required this.contactNumber,
    required this.registrationDate,
    required this.patientStatus,
    required this.fpeCompleted,
    required this.consultationCompleted,
    required this.lastConsultation,
    required this.createdBy,
    required this.createdAt,
  });

  factory Patient.fromMap(Map<String, dynamic> map) {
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

    return Patient(
      patientId: map['patientId']?.toString() ?? '',
      philHealthNo: map['philHealthNo']?.toString() ?? '',
      fullName: map['fullName']?.toString() ?? '',
      sex: map['sex']?.toString() ?? '',
      birthDate: parseDate(map['birthDate']),
      barangay: map['barangay']?.toString() ?? '',
      contactNumber: map['contactNumber']?.toString() ?? '',
      registrationDate: parseDate(map['registrationDate']),
      patientStatus: map['patientStatus']?.toString() ?? 'Active',
      fpeCompleted: map['fpeCompleted'] as bool? ?? false,
      consultationCompleted: map['consultationCompleted'] as bool? ?? false,
      lastConsultation: parseOptionalDate(map['lastConsultation']),
      createdBy: map['createdBy']?.toString() ?? '',
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'philHealthNo': philHealthNo,
      'fullName': fullName,
      'sex': sex,
      'birthDate': Timestamp.fromDate(birthDate),
      'barangay': barangay,
      'contactNumber': contactNumber,
      'registrationDate': Timestamp.fromDate(registrationDate),
      'patientStatus': patientStatus,
      'fpeCompleted': fpeCompleted,
      'consultationCompleted': consultationCompleted,
      'lastConsultation': lastConsultation == null ? null : Timestamp.fromDate(lastConsultation!),
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
