
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/campus_report.dart';
import '../../models/portal.dart';
import '../../utils/user_session.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';

class StaffWorkList extends StatelessWidget {
  const StaffWorkList({super.key});

  CampusReport _fromFirestore(
      QueryDocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data();

    return CampusReport(
      id: doc.id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      building: data['building'] ?? '',
      location: data['location'] ?? '',
      description: data['description'] ?? '',
      reporter: data['reporter'] ?? '',
      reporterUid: data['reporterUid'] ?? '',
      reporterEmail: data['reporterEmail'] ?? '',
      date: data['date'] ?? '',
      status: data['status'] ?? 'Pending',
      assignee: data['assignee'] ?? '',
      adminRemarks: data['adminRemarks'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final staffName = UserSession.getDisplayName(Portal.staff);

    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RoleHeader(portal: Portal.staff),
          const PageHeading(
            title: 'My Work',
            subtitle: 'Tasks assigned to you.',
          ),
          const SizedBox(height: 16),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('reports')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(
                  'Error loading tasks: ${snapshot.error}',
                );
              }

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final reports = snapshot.data!.docs
                  .map(_fromFirestore)
                  .where(
                    (report) =>
                report.assignee.toLowerCase().trim() ==
                    staffName.toLowerCase().trim(),
              )
                  .toList();

              if (reports.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: Text(
                      'No tasks have been assigned to you yet.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  for (final report in reports)
                    AdminReportCard(
                      report: report,
                      onTap: () => openReport(
                        context,
                        report,
                        Portal.staff,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
