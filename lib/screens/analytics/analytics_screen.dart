import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/models/analytics_model.dart';
import 'package:hospital_ops_mobile/providers/analytics_provider.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AnalyticsProvider(),
      child: const _AnalyticsView(),
    );
  }
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalyticsProvider>();
    return Scaffold(
      body: Container(
        decoration: AppTheme.pageBackgroundDecoration,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text('AI Recommendations', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (provider.records.isEmpty)
              const Card(child: Padding(padding: EdgeInsets.all(12), child: Text('No analytics generated yet.')))
            else
              ...provider.records.map((record) => _analyticsCard(context, record)),
          ],
        ),
      ),
    );
  }

  Widget _analyticsCard(BuildContext context, AnalyticsRecord record) {
    final color = record.riskLevel.contains('High')
        ? AppTheme.dangerColor
        : record.riskLevel.contains('Medium')
            ? AppTheme.warningColor
            : AppTheme.successColor;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(record.predictionType, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                  child: Text(record.riskLevel, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(record.recommendation),
            const SizedBox(height: 8),
            Text('Generated: ${record.generatedDate.toLocal().toString().split(' ').first}', style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
