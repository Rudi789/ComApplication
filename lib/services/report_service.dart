import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new report
  Future<void> createReport(Report report) async {
    try {
      final docRef = _firestore.collection('reports').doc();
      await docRef.set(report.toMap());
    } catch (e) {
      throw Exception('Failed to create report: $e');
    }
  }

  // Compatibility: connect Firestore to local emulator (used by tests)
  static void connectToEmulator({required String host, required int port}) {
    FirebaseFirestore.instance.useFirestoreEmulator(host, port);
  }

  // Compatibility: create a report and return the generated document id
  Future<String> createReportGetId(Report report) async {
    try {
      final docRef = _firestore.collection('reports').doc();
      await docRef.set(report.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create report: $e');
    }
  }

  // Compatibility: retrieve a single report by id
  Future<Report?> getReportById(String id) async {
    try {
      final doc = await _firestore.collection('reports').doc(id).get();
      if (!doc.exists) return null;
      return Report.fromMap(doc.data()!, id: doc.id);
    } catch (e) {
      throw Exception('Failed to get report: $e');
    }
  }

  // Get all reports
  Stream<List<Report>> getReports() {
    return _firestore
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Report.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  // Get reports by user ID
  Stream<List<Report>> getReportsByUser(String userId) {
    return _firestore
        .collection('reports')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Report.fromMap(doc.data(), id: doc.id))
              .toList(),
        );
  }

  // Update report status
  Future<void> updateReportStatus(String reportId, String status) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        'status': status,
      });
    } catch (e) {
      throw Exception('Failed to update report: $e');
    }
  }

  // Delete report
  Future<void> deleteReport(String reportId) async {
    try {
      await _firestore.collection('reports').doc(reportId).delete();
    } catch (e) {
      throw Exception('Failed to delete report: $e');
    }
  }
}
