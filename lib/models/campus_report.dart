
import 'dart:typed_data';

class CampusReport {
  CampusReport({
    required this.id,
    required this.title,
    required this.category,
    required this.building,
    required this.location,
    required this.description,
    required this.reporter,
    required this.date,
    this.status = 'Pending',
    this.assignee = '',
    this.imageBytes,
    this.adminRemarks = '',
    this.reporterUid = '',
    this.reporterEmail = '',
  });

  final String id;
  final String title;
  final String category;
  final String building;
  final String location;
  final String description;
  final String reporter;
  final String date;
  final Uint8List? imageBytes;

  final String reporterUid;
  final String reporterEmail;

  String status;
  String assignee;
  String adminRemarks;
}
