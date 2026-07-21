import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hospital_ops_mobile/models/claim_model.dart';
import 'package:hospital_ops_mobile/providers/claim_provider.dart';
import 'package:hospital_ops_mobile/providers/auth_provider.dart';
import 'package:hospital_ops_mobile/services/claim_service.dart';
import 'package:hospital_ops_mobile/utils/constants.dart';

class ClaimFormScreen extends StatefulWidget {
  final Claim? claim;
  final String? patientId;

  const ClaimFormScreen({super.key, this.claim, this.patientId});

  @override
  State<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends State<ClaimFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ClaimService _claimService = ClaimService();
  late final TextEditingController _claimIdController;
  late final TextEditingController _numberController;
  late final TextEditingController _patientController;
  late final TextEditingController _amountController;
  late final TextEditingController _remarksController;
  late final TextEditingController _createdByController;
  String _status = 'Pending';
  String _validationStatus = 'Pending';
  DateTime _claimDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _claimIdController = TextEditingController(text: widget.claim?.claimId ?? '');
    _numberController = TextEditingController(text: widget.claim?.claimNumber ?? '');
    _patientController = TextEditingController(text: widget.patientId ?? widget.claim?.patientId ?? '');
    _amountController = TextEditingController(text: widget.claim?.reimbursementAmount.toString() ?? '');
    _remarksController = TextEditingController(text: widget.claim?.validationRemarks ?? '');
    _createdByController = TextEditingController(text: widget.claim?.createdBy ?? 'admin-001');
    _status = widget.claim?.claimStatus ?? 'Pending';
    _validationStatus = widget.claim?.validationStatus ?? 'Pending';
    _claimDate = widget.claim?.claimDate ?? DateTime.now();
    if (widget.claim == null) {
      _loadNextClaimFields();
    }
  }

  @override
  void dispose() {
    _claimIdController.dispose();
    _numberController.dispose();
    _patientController.dispose();
    _amountController.dispose();
    _remarksController.dispose();
    _createdByController.dispose();
    super.dispose();
  }

  Future<void> _loadNextClaimFields() async {
    try {
      final nextClaimId = await _claimService.peekNextClaimId();
      final nextClaimNumber = await _claimService.peekNextClaimNumber();
      if (mounted) {
        _claimIdController.text = nextClaimId;
        _numberController.text = nextClaimNumber;
      }
    } catch (_) {
      if (mounted) {
        if (_claimIdController.text.isEmpty) {
          _claimIdController.text = 'C2015';
        }
        if (_numberController.text.isEmpty) {
          _numberController.text = 'CLM-10015';
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.claim == null ? 'Create Claim' : 'Edit Claim')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _claimIdController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Claim ID', hintText: 'e.g. C2015', helperText: 'Auto-generated on save'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final val = v.trim();
                  final reg = RegExp(r'^C\d+$');
                  if (!reg.hasMatch(val)) return 'Invalid format (e.g. C2015)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _patientController,
                decoration: const InputDecoration(labelText: 'Patient ID', hintText: 'e.g. P1000', helperText: 'Format: P followed by digits (e.g. P1000)'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final val = v.trim();
                  final reg = RegExp(r'^P\d+$');
                  if (!reg.hasMatch(val)) return 'Invalid format (e.g. P1000)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _numberController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Claim Number', hintText: 'e.g. CLM-10015', helperText: 'Auto-generated on save'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final val = v.trim();
                  final reg = RegExp(r'^CLM-\d+$');
                  if (!reg.hasMatch(val)) return 'Invalid format (e.g. CLM-10015)';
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
              TextFormField(controller: _amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Reimbursement Amount'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _remarksController, decoration: const InputDecoration(labelText: 'Validation Remarks')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(initialValue: _status, items: AppConstants.claimStatuses.map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(), onChanged: (v) => setState(() => _status = v ?? 'Pending'), decoration: const InputDecoration(labelText: 'Claim Status')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(initialValue: _validationStatus, items: AppConstants.validationStatuses.map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(), onChanged: (v) => setState(() => _validationStatus = v ?? 'Pending'), decoration: const InputDecoration(labelText: 'Validation Status')),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Claim Date'),
                subtitle: Text('${_claimDate.toLocal()}'.split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(context: context, initialDate: _claimDate, firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (picked != null) setState(() => _claimDate = picked);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: context.watch<ClaimProvider>().isLoading ? null : () async {
                  if (_formKey.currentState!.validate()) {
                    final provider = context.read<ClaimProvider>();
                    final authProvider = context.read<AuthProvider>();
                    final fallbackCreatedBy = authProvider.user?.uid ?? authProvider.profile?.uid ?? widget.claim?.createdBy ?? 'admin-001';
                    final createdBy = _createdByController.text.trim().isNotEmpty ? _createdByController.text.trim() : fallbackCreatedBy;
                    final claim = Claim(
                      claimId: _claimIdController.text.trim(),
                      patientId: _patientController.text.trim(),
                      claimNumber: _numberController.text.trim(),
                      claimDate: _claimDate,
                      claimStatus: _status,
                      reimbursementAmount: double.tryParse(_amountController.text) ?? 0.0,
                      validationStatus: _validationStatus,
                      validationRemarks: _remarksController.text,
                      processedDate: widget.claim?.processedDate ?? ((_status == 'Approved' || _status == 'Rejected') ? DateTime.now() : null),
                      createdBy: createdBy,
                    );
                    if (!mounted) return;
                    if (widget.claim == null) {
                      await provider.createClaim(
                        claim,
                        autoGenerateClaimId: true,
                        autoGenerateClaimNumber: true,
                      );
                    } else {
                      await provider.updateClaim(claim);
                    }
                    if (!mounted) return;
                    if (provider.error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
                      return;
                    }
                    Navigator.of(context).pop();
                  }
                },
                child: Text(widget.claim == null ? 'Create Claim' : 'Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
