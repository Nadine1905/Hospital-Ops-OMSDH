import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/models/patient_model.dart';
import 'package:hospital_ops_mobile/models/claim_model.dart';
import 'package:hospital_ops_mobile/providers/patient_provider.dart';
import 'package:hospital_ops_mobile/screens/authentication/login_screen.dart';
import 'package:hospital_ops_mobile/screens/dashboard/dashboard_screen.dart';
import 'package:hospital_ops_mobile/screens/patients/patient_form_screen.dart';
import 'package:hospital_ops_mobile/screens/patients/patient_detail_screen.dart';
import 'package:hospital_ops_mobile/screens/claims/claim_form_screen.dart';
import 'package:hospital_ops_mobile/screens/home_shell.dart';
import 'package:hospital_ops_mobile/screens/splash_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const dashboard = '/dashboard';
  static const patientForm = '/patient-form';
  static const patientDetail = '/patient-detail';
  static const claimForm = '/claim-form';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.home:
        final args = settings.arguments as Map<String, dynamic>?;
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, animation, __) => HomeShell(initialIndex: args?['startIndex'] as int? ?? 0),
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 450),
        );
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case AppRoutes.patientForm:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => PatientProvider(),
            child: PatientFormScreen(patient: args?['patient'] as Patient?),
          ),
        );
      case AppRoutes.patientDetail:
        final patient = settings.arguments as Patient;
        return MaterialPageRoute(builder: (_) => PatientDetailScreen(patient: patient));
      case AppRoutes.claimForm:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ClaimFormScreen(claim: args?['claim'] as Claim?, patientId: args?['patientId'] as String?),
        );
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}
