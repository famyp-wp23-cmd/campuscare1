
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/campus_report.dart';

class ReportService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final CollectionReference<Map<String, dynamic>>
  _reports = _firestore.collection('reports');

  // Save report to Firestore
  static Future<void> createReport(CampusReport report) async {
    await _reports.doc(report.id).set({
      'reportId': report.id,
      'title': report.title,
      'category': report.category,
      'building': report.building,
      'location': report.location,
      'description': report.description,
      'reporter': report.reporter,
      'reporterUid': report.reporterUid,
      'reporterEmail': report.reporterEmail,
      'date': report.date,
      'status': report.status,
      'assignee': report.assignee,
      'adminRemarks': report.adminRemarks,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Update report
  static Future<void> updateReport(CampusReport report) async {
    await _reports.doc(report.id).update({
      'status': report.status,
      'assignee': report.assignee,
      'adminRemarks': report.adminRemarks,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
