import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';
import 'package:hospital_ops_mobile/models/user_profile.dart';

int nextGeneratedNumber({required int minValue, required List<int> existingValues}) {
  final sorted = existingValues.toList()..sort();
  var nextValue = minValue;
  for (final value in sorted) {
    if (value == nextValue) {
      nextValue += 1;
    } else if (value > nextValue) {
      break;
    }
  }
  return nextValue;
}

void main() {
  group('Firestore model parsing', () {
    test('Patient parses Firestore Timestamp values correctly', () {
      final birthDate = DateTime(1995, 6, 15, 10, 30);
      final createdAt = DateTime(2024, 1, 2, 3, 4);

      final patient = Patient.fromMap({
        'patientId': 'P001',
        'philHealthNo': 'PH123',
        'fullName': 'Juan Dela Cruz',
        'sex': 'Male',
        'birthDate': Timestamp.fromDate(birthDate),
        'barangay': 'San Pedro',
        'contactNumber': '09171234567',
        'registrationDate': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'patientStatus': 'Active',
        'fpeCompleted': true,
        'consultationCompleted': false,
        'lastConsultation': null,
        'createdBy': 'staff-1',
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(patient.birthDate, equals(birthDate));
      expect(patient.createdAt, equals(createdAt));
    });

    test('UserProfile parses Firestore Timestamp values correctly', () {
      final createdAt = DateTime(2024, 2, 3, 4, 5);

      final profile = UserProfile.fromMap({
        'name': 'Nurse Jane',
        'email': 'jane@example.com',
        'role': 'Nurse',
        'createdAt': Timestamp.fromDate(createdAt),
      }, 'uid-123');

      expect(profile.createdAt, equals(createdAt));
      expect(profile.uid, 'uid-123');
    });

    test('Patient ID generation skips existing values without using counters', () {
      expect(nextGeneratedNumber(minValue: 1020, existingValues: [1020, 1021, 1023]), equals(1022));
      expect(nextGeneratedNumber(minValue: 1020, existingValues: []), equals(1020));
    });

    test('Claim number generation skips existing values without using counters', () {
      expect(nextGeneratedNumber(minValue: 10015, existingValues: [10015, 10016, 10018]), equals(10017));
      expect(nextGeneratedNumber(minValue: 10015, existingValues: []), equals(10015));
    });
  });
}
