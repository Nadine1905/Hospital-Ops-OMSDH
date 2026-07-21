import 'package:flutter/material.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(patient.fullName)),
      body: Container(
        decoration: AppTheme.pageBackgroundDecoration,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: double.infinity,
                child: Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patient.fullName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 20),
                        _buildDetailRow(context, 'PhilHealth No', patient.philHealthNo),
                        _buildDetailRow(context, 'Sex', patient.sex),
                        _buildDetailRow(context, 'Barangay', patient.barangay),
                        _buildDetailRow(context, 'Contact', patient.contactNumber),
                        _buildDetailRow(context, 'Status', patient.patientStatus),
                        _buildDetailRow(context, 'FPE Completed', patient.fpeCompleted ? 'Yes' : 'No'),
                        _buildDetailRow(context, 'Consultation Completed', patient.consultationCompleted ? 'Yes' : 'No'),
                        _buildDetailRow(context, 'Last Consultation', patient.lastConsultation?.toLocal().toString().split(' ').first ?? 'N/A'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
