import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hospital_ops_mobile/models/claim_model.dart';

class ClaimService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _claims => _firestore.collection('claims');

  Stream<List<Claim>> streamClaims() {
    return _claims.orderBy('claimDate', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => Claim.fromMap({...doc.data(), 'claimId': doc.id})).toList(),
    );
  }

  Future<String> peekNextClaimId() async {
    final snapshot = await _claims.get();
    var highestClaimId = 2014;
    for (final doc in snapshot.docs) {
      final idValue = doc.id;
      final parsedNumber = int.tryParse(idValue.replaceFirst('C', ''));
      if (parsedNumber != null && parsedNumber > highestClaimId) {
        highestClaimId = parsedNumber;
      }
    }
    final nextNumber = highestClaimId + 1;
    return 'C$nextNumber';
  }

  Future<String> peekNextClaimNumber() async {
    final snapshot = await _claims.get();
    var highestClaimNumber = 10014;
    for (final doc in snapshot.docs) {
      final numberValue = doc.data()['claimNumber']?.toString() ?? '';
      final parsedNumber = int.tryParse(numberValue.replaceFirst('CLM-', ''));
      if (parsedNumber != null && parsedNumber > highestClaimNumber) {
        highestClaimNumber = parsedNumber;
      }
    }
    final nextNumber = highestClaimNumber + 1;
    return 'CLM-$nextNumber';
  }

  Future<Claim> createClaim(Claim claim, {bool autoGenerateClaimId = false, bool autoGenerateClaimNumber = false}) async {
    if (!autoGenerateClaimId && !autoGenerateClaimNumber) {
      await _claims.doc(claim.claimId).set(claim.toMap());
      return claim;
    }

    final snapshot = await _claims.get();
    var highestClaimId = 2014;
    var highestClaimNumber = 10014;
    for (final doc in snapshot.docs) {
      final idValue = doc.id;
      final parsedIdNumber = int.tryParse(idValue.replaceFirst('C', ''));
      if (parsedIdNumber != null && parsedIdNumber > highestClaimId) {
        highestClaimId = parsedIdNumber;
      }
      final numberValue = doc.data()['claimNumber']?.toString() ?? '';
      final parsedNumber = int.tryParse(numberValue.replaceFirst('CLM-', ''));
      if (parsedNumber != null && parsedNumber > highestClaimNumber) {
        highestClaimNumber = parsedNumber;
      }
    }

    if (autoGenerateClaimId) {
      highestClaimId += 1;
    }
    if (autoGenerateClaimNumber) {
      highestClaimNumber += 1;
    }

    final assignedClaim = Claim(
      claimId: autoGenerateClaimId ? 'C$highestClaimId' : claim.claimId,
      patientId: claim.patientId,
      claimNumber: autoGenerateClaimNumber ? 'CLM-$highestClaimNumber' : claim.claimNumber,
      claimDate: claim.claimDate,
      claimStatus: claim.claimStatus,
      reimbursementAmount: claim.reimbursementAmount,
      validationStatus: claim.validationStatus,
      validationRemarks: claim.validationRemarks,
      processedDate: claim.processedDate,
      createdBy: claim.createdBy,
    );

    await _claims.doc(assignedClaim.claimId).set(assignedClaim.toMap());
    return assignedClaim;
  }

  Future<void> updateClaim(Claim claim) async {
    await _claims.doc(claim.claimId).update(claim.toMap());
  }

  Future<Claim> getClaimById(String id) async {
    final doc = await _claims.doc(id).get();
    final data = doc.data();
    if (data == null) {
      throw StateError('Claim not found: $id');
    }
    return Claim.fromMap({...data, 'claimId': doc.id});
  }

  Future<void> deleteClaim(String id) async {
    await _claims.doc(id).delete();
  }

  Future<Map<String, int>> getDashboardCounts() async {
    final snapshot = await _claims.get();
    final claims = snapshot.docs.map((d) => Claim.fromMap({...d.data(), 'claimId': d.id})).toList();
    return {
      'pendingClaims': claims.where((c) => c.claimStatus == 'Pending').length,
      'approvedClaims': claims.where((c) => c.claimStatus == 'Approved').length,
      'rejectedClaims': claims.where((c) => c.claimStatus == 'Rejected').length,
    };
  }
}
