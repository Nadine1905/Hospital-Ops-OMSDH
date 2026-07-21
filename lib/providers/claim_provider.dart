import 'package:flutter/material.dart';
import 'package:hospital_ops_mobile/models/claim_model.dart';
import 'package:hospital_ops_mobile/services/claim_service.dart';

class ClaimProvider extends ChangeNotifier {
  final ClaimService _service = ClaimService();

  List<Claim> _claims = [];
  final Set<String> _updatingIds = {};
  bool _isLoading = false;
  String? _error;

  List<Claim> get claims => _claims;
  bool isUpdating(String id) => _updatingIds.contains(id);
  bool get isLoading => _isLoading;
  String? get error => _error;

  ClaimProvider() {
    _service.streamClaims().listen((data) {
      _claims = data;
      notifyListeners();
    });
  }

  Future<Claim?> createClaim(Claim claim, {bool autoGenerateClaimId = false, bool autoGenerateClaimNumber = false}) async {
    if (_isLoading) return null;
    _isLoading = true;
    notifyListeners();
    try {
      final created = await _service.createClaim(
        claim,
        autoGenerateClaimId: autoGenerateClaimId,
        autoGenerateClaimNumber: autoGenerateClaimNumber,
      );
      final idx = _claims.indexWhere((c) => c.claimId == created.claimId);
      if (idx == -1) {
        _claims.insert(0, created);
      } else {
        _claims[idx] = created;
      }
      notifyListeners();
      return created;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateClaim(Claim claim) async {
    _isLoading = true;
    _updatingIds.add(claim.claimId);
    notifyListeners();
    try {
      await _service.updateClaim(claim);
      // fetch authoritative copy from Firestore and update local cache
      try {
        final fresh = await _service.getClaimById(claim.claimId);
        final idx = _claims.indexWhere((c) => c.claimId == fresh.claimId);
        if (idx != -1) {
          _claims[idx] = fresh;
        } else {
          _claims.insert(0, fresh);
        }
        notifyListeners();
      } catch (_) {
        // fallback: apply optimistic change if fetch fails
        final idx = _claims.indexWhere((c) => c.claimId == claim.claimId);
        if (idx != -1) {
          _claims[idx] = claim;
        } else {
          _claims.insert(0, claim);
        }
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      _updatingIds.remove(claim.claimId);
      notifyListeners();
    }
  }

  Future<void> deleteClaim(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.deleteClaim(id);
      _claims.removeWhere((c) => c.claimId == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
