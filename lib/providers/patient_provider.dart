import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';
import 'package:hospital_ops_mobile/services/patient_service.dart';

class PatientProvider extends ChangeNotifier {
  final PatientService _service = PatientService();

  List<Patient> _patients = [];
  bool _isLoading = false;
  String? _error;
  String _query = '';
  StreamSubscription<List<Patient>>? _subscription;

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;

  PatientProvider() {
    _loadPatients();
  }

  void setQuery(String value) {
    _query = value;
    _loadPatients();
    notifyListeners();
  }

  void _loadPatients() {
    _subscription?.cancel();
    _isLoading = true;
    _subscription = _service.streamPatients(query: _query).listen((data) {
      _patients = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _error = error.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<Patient?> createPatient(Patient patient, {bool autoGeneratePatientId = false, bool autoGeneratePhilHealthNo = false}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final created = await _service.createPatient(
        patient,
        autoGeneratePatientId: autoGeneratePatientId,
        autoGeneratePhilHealthNo: autoGeneratePhilHealthNo,
      );
      return created;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePatient(Patient patient) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.updatePatient(patient);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePatient(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.deletePatient(id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
