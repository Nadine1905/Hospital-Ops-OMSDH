import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/config/app_router.dart';
import 'package:hospital_ops_mobile/models/claim_model.dart';
import 'package:hospital_ops_mobile/providers/claim_provider.dart';
import 'package:hospital_ops_mobile/theme/app_theme.dart';
import 'package:hospital_ops_mobile/utils/constants.dart';

class ClaimListScreen extends StatelessWidget {
  const ClaimListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ClaimListView();
  }
}

class _ClaimListView extends StatefulWidget {
  const _ClaimListView();

  @override
  State<_ClaimListView> createState() => _ClaimListViewState();
}

class _ClaimListViewState extends State<_ClaimListView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClaimProvider>();
    final all = provider.claims;
    final filtered = _query.trim().isEmpty
        ? all
        : all.where((c) {
            final q = _query.toLowerCase();
            return c.claimNumber.toLowerCase().contains(q) ||
                c.patientId.toLowerCase().contains(q) ||
                c.claimStatus.toLowerCase().contains(q) ||
                c.validationStatus.toLowerCase().contains(q) ||
                c.validationRemarks.toLowerCase().contains(q) ||
                c.reimbursementAmount.toString().contains(q);
          }).toList();

    return Scaffold(
      body: Container(
        decoration: AppTheme.pageBackgroundDecoration,
        child: provider.isLoading
            ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search claim #, patient ID, status, or remarks',
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text('No claims found'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final claim = filtered[index];
                              return _claimCard(context, claim);
                            },
                          ),
                  ),
                ],
              ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.claimForm),
        icon: const Icon(Icons.add),
        label: const Text('Create Claim'),
      ),
    );
  }

  Widget _claimCard(BuildContext context, Claim claim) {
    final provider = context.watch<ClaimProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Claim #${claim.claimNumber}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: _statusColor(claim.claimStatus).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                      child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(claim.claimStatus, style: TextStyle(color: _statusColor(claim.claimStatus), fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      provider.isUpdating(claim.claimId)
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              onSelected: (value) async {
                                final provider = context.read<ClaimProvider>();
                                DateTime? processed = (value == 'Approved' || value == 'Rejected') ? DateTime.now() : null;
                                final updated = Claim(
                                  claimId: claim.claimId,
                                  patientId: claim.patientId,
                                  claimNumber: claim.claimNumber,
                                  claimDate: claim.claimDate,
                                  claimStatus: value,
                                  reimbursementAmount: claim.reimbursementAmount,
                                  validationStatus: value,
                                  validationRemarks: claim.validationRemarks,
                                  processedDate: processed,
                                  createdBy: claim.createdBy,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updating status...')));
                                await provider.updateClaim(updated);
                                if (provider.error == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Claim status updated')));
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${provider.error}')));
                                }
                              },
                              itemBuilder: (_) => AppConstants.claimStatuses
                                  .map((s) => PopupMenuItem<String>(value: s, child: Text(s)))
                                  .toList(),
                              child: const Icon(Icons.more_vert, size: 18),
                            ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Patient ID: ${claim.patientId}'),
            Text('Amount: ₱${claim.reimbursementAmount.toStringAsFixed(2)}'),
            Text('Validation Status: ${claim.validationStatus}'),
            Text('Remarks: ${claim.validationRemarks}'),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved':
        return AppTheme.successColor;
      case 'Rejected':
        return AppTheme.dangerColor;
      default:
        return AppTheme.warningColor;
    }
  }
}
