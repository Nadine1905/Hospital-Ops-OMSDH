import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hospital_ops_mobile/models/analytics_model.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _analytics => _firestore.collection('analytics');

  Stream<List<AnalyticsRecord>> streamAnalytics() {
    return _analytics.orderBy('generatedDate', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => AnalyticsRecord.fromMap({...doc.data(), 'analyticsId': doc.id})).toList(),
    );
  }

  Future<void> createAnalytics(AnalyticsRecord record) async {
    await _analytics.doc(record.analyticsId).set(record.toMap());
  }

  Future<int> getAlertCount() async {
    final snapshot = await _analytics.where('anomalyDetected', isEqualTo: true).get();
    return snapshot.docs.length;
  }
}
