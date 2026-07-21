import 'package:flutter/material.dart';
import 'package:hospital_ops_mobile/config/app_router.dart';
import 'package:hospital_ops_mobile/services/patient_service.dart';
import 'package:hospital_ops_mobile/services/claim_service.dart';
import 'package:hospital_ops_mobile/services/analytics_service.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PatientService _patientService = PatientService();
  final ClaimService _claimService = ClaimService();
  final AnalyticsService _analyticsService = AnalyticsService();

  Map<String, int> _patientCounts = {};
  Map<String, int> _claimCounts = {};
  int _alertCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final patientCounts = await _patientService.getDashboardCounts();
    final claimCounts = await _claimService.getDashboardCounts();
    final alertCount = await _analyticsService.getAlertCount();
    if (!mounted) return;
    setState(() {
      _patientCounts = patientCounts;
      _claimCounts = claimCounts;
      _alertCount = alertCount;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
                final crossAxisCount = width >= 1300
                    ? 4
                    : width >= 1024
                      ? 3
                      : width >= 320
                        ? 2
                        : 1;
              final pagePadding = width >= 1200 ? 18.0 : 8.0;
              final cardSpacing = width >= 900 ? 10.0 : 6.0;

              return RefreshIndicator(
                onRefresh: _loadData,
                child: Container(
                  decoration: AppTheme.pageBackgroundDecoration,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(pagePadding, 8, pagePadding, MediaQuery.of(context).padding.bottom + 16),
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: cardSpacing),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hospital Overview',
                                    style: Theme.of(context).textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Live summary of patient status, claim activity, and alerts across the hospital.',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.primaryColor.withAlpha(160)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text('Live', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                            ),
                            ],
                        ),
                      ),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: cardSpacing,
                        crossAxisSpacing: cardSpacing,
                        childAspectRatio: width >= 1300
                            ? 1.8
                            : width >= 1024
                                ? 1.6
                                : width >= 720
                                    ? 1.3
                                    : 1.1,
                      children: [
                        _statCard('Total Patients', (_patientCounts['totalPatients'] ?? 0).toString(), Icons.people, AppTheme.primaryColor),
                        _statCard('Active Patients', (_patientCounts['activePatients'] ?? 0).toString(), Icons.favorite, AppTheme.secondaryColor),
                        _statCard('Inactive Patients', (_patientCounts['inactivePatients'] ?? 0).toString(), Icons.sick_outlined, AppTheme.warningColor),
                        _statCard('Pending Claims', (_claimCounts['pendingClaims'] ?? 0).toString(), Icons.receipt, AppTheme.warningColor),
                        _statCard('Approved Claims', (_claimCounts['approvedClaims'] ?? 0).toString(), Icons.check_circle, AppTheme.successColor),
                        _statCard('Rejected Claims', (_claimCounts['rejectedClaims'] ?? 0).toString(), Icons.cancel, AppTheme.dangerColor),
                        _statCard('AI Alerts', _alertCount.toString(), Icons.auto_awesome, AppTheme.dangerColor),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: cardSpacing),
                      child: Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 12),
                              LayoutBuilder(builder: (context, actionConstraints) {
                                final actions = [
                                  _quickAction(
                                    Icons.person_add,
                                    'Add Patient',
                                    () => Navigator.of(context).pushNamed(AppRoutes.patientForm),
                                    width: null,
                                  ),
                                  _quickAction(
                                    Icons.receipt_long,
                                    'Create Claim',
                                    () => Navigator.of(context).pushNamed(AppRoutes.claimForm),
                                    width: null,
                                  ),
                                  _quickAction(
                                    Icons.insights,
                                    'View Analytics',
                                    () => Navigator.of(context).pushReplacementNamed(
                                      AppRoutes.home,
                                      arguments: {'startIndex': 3},
                                    ),
                                    width: null,
                                  ),
                                  _quickAction(
                                    Icons.notifications,
                                    'Alerts',
                                    () => Navigator.of(context).pushReplacementNamed(
                                      AppRoutes.home,
                                      arguments: {'startIndex': 4},
                                    ),
                                    width: null,
                                  ),
                                ];

                                // On wide layouts, render a single row where each button
                                // expands to evenly fill the available width with small gaps.
                                if (actionConstraints.maxWidth >= 600) {
                                  return Row(
                                    children: actions
                                        .map((btn) => Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                                child: btn,
                                              ),
                                            ))
                                        .toList(),
                                  );
                                }

                                // On narrow screens, stack buttons vertically full-width.
                                return Column(
                                  children: actions
                                      .map((btn) => Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 6),
                                            child: SizedBox(width: double.infinity, child: btn),
                                          ))
                                      .toList(),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
            },
          );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onPressed, {double? width}) {
    return SizedBox(
      width: width ?? 160,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(Colors.white),
          foregroundColor: WidgetStateProperty.all(AppTheme.primaryColor),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
              return AppTheme.primaryColor.withValues(alpha: 0.08);
            }
            if (states.contains(WidgetState.pressed)) {
              return AppTheme.primaryColor.withValues(alpha: 0.16);
            }
            return null;
          }),
          elevation: WidgetStateProperty.all(1),
          shadowColor: WidgetStateProperty.all(Colors.black12),
          padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
          shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
          side: WidgetStateProperty.all(BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.14))),
          mouseCursor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.disabled) ? SystemMouseCursors.basic : SystemMouseCursors.click),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
