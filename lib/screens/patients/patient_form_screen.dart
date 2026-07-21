import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';
import 'package:hospital_ops_mobile/providers/auth_provider.dart';
import 'package:hospital_ops_mobile/providers/patient_provider.dart';
import 'package:hospital_ops_mobile/services/patient_service.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';
import 'package:hospital_ops_mobile/utils/constants.dart';

class PatientFormScreen extends StatefulWidget {
  final Patient? patient;

  const PatientFormScreen({super.key, this.patient});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final PatientService _patientService = PatientService();
  late final TextEditingController _philHealthController;
  late final TextEditingController _nameController;
  late final TextEditingController _patientIdController;
  late final TextEditingController _contactController;
  late final TextEditingController _barangayController;
  late final TextEditingController _createdByController;
  String _sex = 'Male';
  String _status = 'Active';
  DateTime _birthDate = DateTime(1990);
  DateTime _registrationDate = DateTime.now();
  bool _fpe = false;
  bool _consultation = false;

  @override
  void initState() {
    super.initState();
    final patient = widget.patient;
    _philHealthController = TextEditingController(text: patient?.philHealthNo ?? '');
    _patientIdController = TextEditingController(text: patient?.patientId ?? '');
    _nameController = TextEditingController(text: patient?.fullName ?? '');
    _contactController = TextEditingController(text: patient?.contactNumber ?? '');
    _barangayController = TextEditingController(text: patient?.barangay ?? '');
    _createdByController = TextEditingController(text: patient?.createdBy ?? 'admin-001');
    _sex = patient?.sex ?? 'Male';
    _status = patient?.patientStatus ?? 'Active';
    _birthDate = patient?.birthDate ?? DateTime(1990);
    _registrationDate = patient?.registrationDate ?? DateTime.now();
    _fpe = patient?.fpeCompleted ?? false;
    _consultation = patient?.consultationCompleted ?? false;
    if (widget.patient == null) {
      _loadNextPatientIds();
    }
  }

  @override
  void dispose() {
    _philHealthController.dispose();
    _patientIdController.dispose();
    _nameController.dispose();
    _contactController.dispose();
    _barangayController.dispose();
    _createdByController.dispose();
    super.dispose();
  }

  Future<void> _loadNextPatientIds() async {
    try {
      final nextPatientId = await _patientService.peekNextPatientId();
      final nextPhilHealthNo = await _patientService.peekNextPhilHealthNo();
      if (mounted) {
        _patientIdController.text = nextPatientId;
        _philHealthController.text = nextPhilHealthNo;
      }
    } catch (_) {
      if (mounted) {
        if (_patientIdController.text.isEmpty) {
          _patientIdController.text = 'P1020';
        }
        if (_philHealthController.text.isEmpty) {
          _philHealthController.text = 'PH100020';
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.patient == null ? 'Add Patient' : 'Edit Patient')),
      body: Container(
        decoration: AppTheme.pageBackgroundDecoration,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _philHealthController,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'PhilHealth No', hintText: 'e.g. PH100020', helperText: 'Auto-generated on save'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    final val = v.trim();
                    final reg = RegExp(r'^PH\d+$');
                    if (!reg.hasMatch(val)) return 'Invalid format (e.g. PH100020)';
                    return null;
                  },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _patientIdController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Patient ID', hintText: 'e.g. P1020', helperText: 'Auto-generated on save'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final val = v.trim();
                  final reg = RegExp(r'^P\d+$');
                  if (!reg.hasMatch(val)) return 'Invalid format (e.g. P1020)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _createdByController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Created By',
                  helperText: 'Prefilled by system',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(initialValue: _sex, items: const [DropdownMenuItem(value: 'Male', child: Text('Male')), DropdownMenuItem(value: 'Female', child: Text('Female'))], onChanged: (v) => setState(() => _sex = v ?? 'Male'), decoration: const InputDecoration(labelText: 'Sex')),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Birth Date'),
                subtitle: Text('${_birthDate.toLocal()}'.split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(context: context, initialDate: _birthDate, firstDate: DateTime(1900), lastDate: DateTime.now());
                  if (picked != null) setState(() => _birthDate = picked);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _barangayController, decoration: const InputDecoration(labelText: 'Barangay'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _contactController, decoration: const InputDecoration(labelText: 'Contact Number'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(initialValue: _status, items: AppConstants.patientStatuses.map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(), onChanged: (v) => setState(() => _status = v ?? 'Active'), decoration: const InputDecoration(labelText: 'Patient Status')),
              const SizedBox(height: 12),
              SwitchListTile(value: _fpe, onChanged: (v) => setState(() => _fpe = v), title: const Text('FPE Completed')),
              SwitchListTile(value: _consultation, onChanged: (v) => setState(() => _consultation = v), title: const Text('Consultation Completed')),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: context.watch<PatientProvider>().isLoading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          final provider = context.read<PatientProvider>();
                          final authProvider = context.read<AuthProvider>();
                          final fallbackCreatedBy = authProvider.user?.uid ?? authProvider.profile?.uid ?? widget.patient?.createdBy ?? 'admin-001';
                          final createdBy = _createdByController.text.trim().isNotEmpty ? _createdByController.text.trim() : fallbackCreatedBy;
                          final patient = Patient(
                            patientId: widget.patient?.patientId ?? _patientIdController.text.trim(),
                            philHealthNo: _philHealthController.text.trim(),
                            fullName: _nameController.text.trim(),
                            sex: _sex,
                            birthDate: _birthDate,
                            barangay: _barangayController.text,
                            contactNumber: _contactController.text,
                            registrationDate: widget.patient?.registrationDate ?? _registrationDate,
                            patientStatus: _status,
                            fpeCompleted: _fpe,
                            consultationCompleted: _consultation,
                            lastConsultation: widget.patient?.lastConsultation,
                            createdBy: createdBy,
                            createdAt: widget.patient?.createdAt ?? DateTime.now(),
                          );
                          if (!mounted) return;
                          final scaffoldMessenger = ScaffoldMessenger.of(context);
                          final navigator = Navigator.of(context);
                          if (widget.patient == null) {
                            await provider.createPatient(
                              patient,
                              autoGeneratePatientId: true,
                              autoGeneratePhilHealthNo: true,
                            );
                          } else {
                            await provider.updatePatient(patient);
                          }
                          if (!mounted) return;
                          if (provider.error != null) {
                            scaffoldMessenger.showSnackBar(SnackBar(content: Text(provider.error!)));
                            return;
                          }
                          navigator.pop();
                        }
                      },
                child: Text(widget.patient == null ? 'Create Patient' : 'Save Changes'),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
