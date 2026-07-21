import 'package:hospital_ops_mobile/models/analytics_model.dart';
import 'package:hospital_ops_mobile/models/claim_model.dart';
import 'package:hospital_ops_mobile/models/notification_model.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';

class SampleDataGenerator {
  static final List<String> _firstNames = [
    'Maria', 'Jose', 'Ana', 'Rico', 'Liza', 'Ben', 'Cris', 'Nina', 'Ramon', 'Elena',
    'Paolo', 'Mina', 'Arnel', 'Rosalie', 'Jetro', 'Katrina', 'Noel', 'Jessa', 'Renz', 'Carmela',
    'Tomas', 'Ariane', 'Edgar', 'Marlon', 'Teresa', 'Victor', 'Sharon', 'Karl', 'Rhea', 'Dennis',
    'Lourdes', 'Erwin', 'Patrick', 'Jocelyn', 'Mikhael', 'Grace', 'Renato', 'Tina', 'Emmanuel', 'Joan',
    'Bobby', 'Aldrin', 'Faith', 'Chris', 'Arlene', 'Glen', 'Mylene', 'Julius', 'Leah', 'Aiza',
  ];

  static final List<String> _lastNames = [
    'Dela Cruz', 'Santos', 'Reyes', 'Aguilar', 'Lopez', 'Miranda', 'Garcia', 'Ramos', 'Navarro', 'Mendoza',
    'Tolentino', 'Bautista', 'Dominguez', 'Castro', 'Pascual', 'Villanueva', 'Cruz', 'Fernandez', 'Salazar', 'Bermudez',
    'Panganiban', 'Villamor', 'Atienza', 'Ortega', 'Luzon', 'Magsino', 'De Leon', 'Roldan', 'Tomacruz', 'Mabini',
    'Aquino', 'Cayanan', 'Pardo', 'Bonifacio', 'Soria', 'Bacalso', 'Mariano', 'Lanting', 'Velasco', 'Paragas',
    'Montes', 'Serna', 'Esguerra', 'Banaag', 'Romero', 'Luna', 'Dizon', 'Pineda', 'Rosales', 'Picardo',
  ];

  static final List<String> _barangays = [
    'Baco', 'Pinamalayan', 'Calapan', 'Naujan', 'Victoria', 'Mansalay', 'Gloria', 'Puerto Galera', 'Socorro', 'Roxas',
  ];

  static List<Patient> generatePatients([int count = 50]) {
    return List.generate(count, (index) {
      final firstName = _firstNames[index % _firstNames.length];
      final lastName = _lastNames[index % _lastNames.length];
      final date = DateTime.now().subtract(Duration(days: index * 7));
      final birthDate = DateTime(1980 + (index % 30), 1 + (index % 12), 1 + (index % 28));
      return Patient(
        patientId: 'P${1000 + index}',
        philHealthNo: 'PH${100000 + index}',
        fullName: '$firstName $lastName',
        sex: index.isEven ? 'Male' : 'Female',
        birthDate: birthDate,
        barangay: _barangays[index % _barangays.length],
        contactNumber: '09${(100000000 + index).toString().substring(0, 9)}',
        registrationDate: date,
        patientStatus: index % 6 == 0 ? 'Inactive' : 'Active',
        fpeCompleted: index % 3 != 0,
        consultationCompleted: index % 4 != 0,
        lastConsultation: date.subtract(Duration(days: 20 + (index % 40))),
        createdBy: 'admin-001',
        createdAt: date.subtract(const Duration(days: 120)),
      );
    });
  }

  static List<Claim> generateClaims(List<Patient> patients, [int count = 50]) {
    return List.generate(count, (index) {
      final patient = patients[index % patients.length];
      final claimDate = DateTime.now().subtract(Duration(days: index * 3));
      final statusIndex = index % 3;
      final status = statusIndex == 0 ? 'Pending' : statusIndex == 1 ? 'Approved' : 'Rejected';
      return Claim(
        claimId: 'C${2000 + index}',
        patientId: patient.patientId,
        claimNumber: 'CLM-${10000 + index}',
        claimDate: claimDate,
        claimStatus: status,
        reimbursementAmount: 5000 + (index * 1250.0),
        validationStatus: status == 'Pending' ? 'Pending' : (status == 'Approved' ? 'Approved' : 'Rejected'),
        validationRemarks: status == 'Pending' ? 'Awaiting review.' : 'Reviewed by claims officer.',
        processedDate: status == 'Pending' ? null : claimDate.add(const Duration(days: 2)),
        createdBy: 'admin-001',
      );
    });
  }

  static List<AnalyticsRecord> generateAnalytics(List<Patient> patients, [int count = 50]) {
    return List.generate(count, (index) {
      final patient = patients[index % patients.length];
      final risk = index % 4 == 0
          ? 'High Risk'
          : index % 3 == 0
              ? 'Medium Risk'
              : 'Low Risk';
      return AnalyticsRecord(
        analyticsId: 'A${3000 + index}',
        patientId: patient.patientId,
        riskLevel: risk,
        predictionType: index % 2 == 0 ? 'Incomplete Consultation' : 'Inactive Follow-Up',
        recommendation: risk == 'High Risk'
            ? 'Escalate for immediate consultation and claim validation.'
            : risk == 'Medium Risk'
                ? 'Schedule follow-up and review pending documents.'
                : 'Continue routine monitoring.',
        anomalyDetected: index % 5 == 0,
        generatedDate: DateTime.now().subtract(Duration(days: index)),
      );
    });
  }

  static List<AppNotificationModel> generateNotifications(List<Patient> patients, [int count = 20]) {
    return List.generate(count, (index) {
      final patient = patients[index % patients.length];
      final isRead = index % 3 == 0;
      return AppNotificationModel(
        notificationId: 'N${4000 + index}',
        title: index % 2 == 0 ? 'Upcoming Consultation' : 'Claim Review',
        message: index % 2 == 0
            ? 'Reminder: ${patient.fullName} has an upcoming consultation this week.'
            : 'Claim update for ${patient.fullName} requires follow-up.',
        patientId: patient.patientId,
        isRead: isRead,
        createdAt: DateTime.now().subtract(Duration(hours: index * 4)),
      );
    });
  }
}
