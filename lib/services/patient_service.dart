import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';

class PatientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _patients => _firestore.collection('patients');

  Stream<List<Patient>> streamPatients({String query = ''}) {
    return _patients.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      final items = snapshot.docs
          .map((doc) => Patient.fromMap({...doc.data(), 'patientId': doc.id}))
          .toList();
      if (query.isEmpty) return items;
      final q = query.toLowerCase();
      return items.where((patient) {
        return patient.fullName.toLowerCase().contains(q) ||
            patient.philHealthNo.toLowerCase().contains(q) ||
            patient.barangay.toLowerCase().contains(q);
      }).toList();
    });
  }

  static const int _minPatientNumber = 1020;
  static const int _minPhilHealthNumber = 100020;

  int _parseNumberFromString(String source, int minValue) {
    final digits = RegExp(r'\d+').stringMatch(source) ?? '';
    return int.tryParse(digits) ?? minValue - 1;
  }

  int _parsePatientNumber(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return _parseNumberFromString(value, _minPatientNumber);
    return _minPatientNumber - 1;
  }

  int _parsePhilHealthNumber(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return _parseNumberFromString(value, _minPhilHealthNumber);
    return _minPhilHealthNumber - 1;
  }

  Future<Map<String, int>> _getHighestPatientNumbers() async {
    final snapshot = await _patients.get();
    var highestPatientNumber = _minPatientNumber - 1;
    var highestPhilHealthNumber = _minPhilHealthNumber - 1;

    for (final doc in snapshot.docs) {
      final currentPatientNumber = _parsePatientNumber(doc.id);
      if (currentPatientNumber > highestPatientNumber) {
        highestPatientNumber = currentPatientNumber;
      }
      final currentPhilHealthNumber = _parsePhilHealthNumber(doc.data()['philHealthNo']);
      if (currentPhilHealthNumber > highestPhilHealthNumber) {
        highestPhilHealthNumber = currentPhilHealthNumber;
      }
    }

    return {
      'patient': highestPatientNumber,
      'philHealth': highestPhilHealthNumber,
    };
  }

  Future<String> peekNextPatientId() async {
    final numbers = await _getHighestPatientNumbers();
    final nextNumber = numbers['patient']! + 1;
    return 'P${nextNumber < _minPatientNumber ? _minPatientNumber : nextNumber}';
  }

  Future<String> peekNextPhilHealthNo() async {
    final numbers = await _getHighestPatientNumbers();
    final nextNumber = numbers['philHealth']! + 1;
    return 'PH${nextNumber < _minPhilHealthNumber ? _minPhilHealthNumber : nextNumber}';
  }

  Future<Patient> createPatient(Patient patient, {bool autoGeneratePatientId = false, bool autoGeneratePhilHealthNo = false}) async {
    if (!autoGeneratePatientId && !autoGeneratePhilHealthNo) {
      await _patients.doc(patient.patientId).set(patient.toMap());
      return patient;
    }

    final highestNumbers = await _getHighestPatientNumbers();
    var nextPatientNumber = highestNumbers['patient']!;
    var nextPhilHealthNumber = highestNumbers['philHealth']!;

    if (autoGeneratePatientId) {
      nextPatientNumber += 1;
    } else {
      nextPatientNumber = int.tryParse(patient.patientId.replaceFirst('P', '')) ?? nextPatientNumber;
    }

    if (nextPatientNumber < _minPatientNumber) {
      nextPatientNumber = _minPatientNumber;
    }

    if (autoGeneratePhilHealthNo) {
      nextPhilHealthNumber += 1;
    } else {
      nextPhilHealthNumber = int.tryParse(patient.philHealthNo.replaceFirst('PH', '')) ?? nextPhilHealthNumber;
    }

    if (nextPhilHealthNumber < _minPhilHealthNumber) {
      nextPhilHealthNumber = _minPhilHealthNumber;
    }

    final assignedPatient = Patient(
      patientId: autoGeneratePatientId ? 'P$nextPatientNumber' : patient.patientId,
      philHealthNo: autoGeneratePhilHealthNo ? 'PH$nextPhilHealthNumber' : patient.philHealthNo,
      fullName: patient.fullName,
      sex: patient.sex,
      birthDate: patient.birthDate,
      barangay: patient.barangay,
      contactNumber: patient.contactNumber,
      registrationDate: patient.registrationDate,
      patientStatus: patient.patientStatus,
      fpeCompleted: patient.fpeCompleted,
      consultationCompleted: patient.consultationCompleted,
      lastConsultation: patient.lastConsultation,
      createdBy: patient.createdBy,
      createdAt: patient.createdAt,
    );

    await _patients.doc(assignedPatient.patientId).set(assignedPatient.toMap());
    return assignedPatient;
  }

  Future<void> updatePatient(Patient patient) async {
    await _patients.doc(patient.patientId).update(patient.toMap());
  }

  Future<void> deletePatient(String id) async {
    await _patients.doc(id).delete();
  }

  Future<Patient?> getPatient(String id) async {
    final doc = await _patients.doc(id).get();
    if (!doc.exists) return null;
    return Patient.fromMap({...doc.data()!, 'patientId': doc.id});
  }

  Future<Map<String, int>> getDashboardCounts() async {
    final snapshot = await _patients.get();
    final patients = snapshot.docs.map((d) => Patient.fromMap({...d.data(), 'patientId': d.id})).toList();
    return {
      'totalPatients': patients.length,
      'activePatients': patients.where((p) => p.patientStatus == 'Active').length,
      'inactivePatients': patients.where((p) => p.patientStatus == 'Inactive').length,
    };
  }
}
