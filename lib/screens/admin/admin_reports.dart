import 'package:material_ui/material_ui.dart';
import '../../models/portal.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/campus_report.dart';

class AdminReports extends StatefulWidget {
  const AdminReports({super.key});
  @override
  State<AdminReports> createState() => _AdminReportsState();
}

class _AdminReportsState extends State<AdminReports> {
  String search = '', status = 'All statuses', category = 'All categories';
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
    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RoleHeader(portal: Portal.administrator),
          const PageHeading(
            title: 'All reports',
            subtitle: 'Every issue. One place.',
          ),
          const SizedBox(height: 14),

          TextField(
            onChanged: (v) => setState(() => search = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search ID, student or location',
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: FilterDropdown(
                  value: category,
                  items: const [
                    'All categories',
                    'Plumbing',
                    'Electrical',
                    'Facilities',
                    'Furniture',
                  ],
                  onChanged: (v) => setState(() => category = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilterDropdown(
                  value: status,
                  items: const [
                    'All statuses',
                    'Pending',
                    'Assigned',
                    'In Progress',
                    'Completed',
                  ],
                  onChanged: (v) => setState(() => status = v),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text(
            'Recent reports',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 8),

      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading reports: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final reports = snapshot.data!.docs
              .map(_fromFirestore)
              .where(
                (r) =>
            (status == 'All statuses' ||
                r.status == status) &&
                (category == 'All categories' ||
                    r.category == category) &&
                '${r.title} ${r.id} ${r.building} ${r.reporter} ${r.location}'
                    .toLowerCase()
                    .contains(search.toLowerCase()),
          )
              .toList();

          if (reports.isEmpty) {
            return const EmptyState(
              text: 'No reports match these filters.',
            );
          }

          return ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final report in reports)
                AdminReportCard(
                  report: report,
                  onTap: () => openReport(
                    context,
                    report,
                    Portal.administrator,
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
