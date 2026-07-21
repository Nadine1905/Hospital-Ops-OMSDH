import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/config/app_router.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';
import 'package:hospital_ops_mobile/providers/patient_provider.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';
import 'package:hospital_ops_mobile/utils/constants.dart';

class PatientListScreen extends StatelessWidget {
  const PatientListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PatientProvider(),
      child: const _PatientListView(),
    );
  }
}

class _PatientListView extends StatefulWidget {
  const _PatientListView();

  @override
  State<_PatientListView> createState() => _PatientListViewState();
}

class _PatientListViewState extends State<_PatientListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientProvider>();
    return Scaffold(
      body: Container(
        decoration: AppTheme.pageBackgroundDecoration,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search patient by name, PhilHealth, or barangay'),
                onChanged: provider.setQuery,
              ),
            ),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: provider.patients.length,
                      itemBuilder: (context, index) {
                        final patient = provider.patients[index];
                        return _patientCard(context, patient);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.patientForm),
        icon: const Icon(Icons.add),
        label: const Text('Add Patient'),
      ),
    );
  }

  Widget _patientCard(BuildContext context, Patient patient) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.patientDetail, arguments: patient),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patient.fullName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('ID: ${patient.patientId}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: patient.patientStatus == 'Active' ? AppTheme.successColor.withValues(alpha: 0.12) : AppTheme.warningColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(patient.patientStatus, style: TextStyle(color: patient.patientStatus == 'Active' ? AppTheme.successColor : AppTheme.warningColor, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          onSelected: (value) async {
                            if (value == patient.patientStatus) return;
                            final provider = context.read<PatientProvider>();
                            final updated = Patient(
                              patientId: patient.patientId,
                              philHealthNo: patient.philHealthNo,
                              fullName: patient.fullName,
                              contactNumber: patient.contactNumber,
                              barangay: patient.barangay,
                              sex: patient.sex,
                              birthDate: patient.birthDate,
                              registrationDate: patient.registrationDate,
                              patientStatus: value,
                              lastConsultation: patient.lastConsultation,
                              fpeCompleted: patient.fpeCompleted,
                              consultationCompleted: patient.consultationCompleted,
                              createdBy: patient.createdBy,
                              createdAt: patient.createdAt,
                            );
                            await provider.updatePatient(updated);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Patient status updated')));
                          },
                          itemBuilder: (_) => AppConstants.patientStatuses
                              .map((status) => PopupMenuItem<String>(value: status, child: Text(status)))
                              .toList(),
                          child: const Icon(Icons.more_vert, size: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('PhilHealth No: ${patient.philHealthNo}'),
              Text('Barangay: ${patient.barangay}'),
              Text('Contact: ${patient.contactNumber}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text('Last Consultation: ${patient.lastConsultation?.toLocal().toString().split(' ').first ?? 'N/A'}')), 
                  Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
