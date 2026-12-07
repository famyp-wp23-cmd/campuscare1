
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../constants/app_colors.dart';
import '../../models/campus_report.dart';
import '../../models/portal.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';

class StudentReports extends StatefulWidget {
  const StudentReports({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  State<StudentReports> createState() => _StudentReportsState();
}

class _StudentReportsState extends State<StudentReports> {
  String filter = 'All';
  String search = '';

  // Convert Firestore document into CampusReport
  CampusReport _fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data()!;

    return CampusReport(
      id: doc.id,
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      building: data['building'] as String? ?? '',
      location: data['location'] as String? ?? '',
      description: data['description'] as String? ?? '',
      reporter: data['reporter'] as String? ?? '',
      date: data['date']?.toString() ?? '',
      status: data['status'] as String? ?? 'Pending',
      assignee: data['assignee'] as String? ?? '',
      adminRemarks: data['adminRemarks'] as String? ?? '',
      reporterUid: data['reporterUid'] as String? ?? '',
      reporterEmail: data['reporterEmail'] as String? ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLine(),

          Row(
            children: [
              const Expanded(
                child: PageHeading(
                  title: 'My Reports',
                  subtitle:
                  'Every report is a step toward a better campus.',
                ),
              ),
              IconButton.filled(
                onPressed: widget.onCreate,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: forest,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          TextField(
            onChanged: (v) => setState(() => search = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search by report ID or issue',
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 7,
            children: ['All', 'Pending', 'Completed']
                .map(
                  (x) => ChoiceChip(
                label: Text(x),
                selected: filter == x,
                onSelected: (_) {
                  setState(() => filter = x);
                },
                selectedColor: paleGreen,
              ),
            )
                .toList(),
          ),

          const SizedBox(height: 14),

          // Check Firebase login
          if (user == null)
            const EmptyState(
              text: 'Please log in to view your reports.',
            )
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('reports')
                  .where(
                'reporterUid',
                isEqualTo: user.uid,
              )
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return EmptyState(
                    text:
                    'Failed to load reports: ${snapshot.error}',
                  );
                }

                final documents =
                    snapshot.data?.docs ?? [];

                // Convert Firestore documents
                final userReports = documents
                    .map(_fromFirestore)
                    .toList();

                // Sort by creation time, newest first
                final sortedDocuments =
                List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
                  documents,
                );

                sortedDocuments.sort((a, b) {
                  final aTime = a.data()['createdAt'];
                  final bTime = b.data()['createdAt'];

                  final aDate = aTime is Timestamp
                      ? aTime.toDate()
                      : DateTime(2000);

                  final bDate = bTime is Timestamp
                      ? bTime.toDate()
                      : DateTime(2000);

                  return bDate.compareTo(aDate);
                });

                final sortedReports = sortedDocuments
                    .map(_fromFirestore)
                    .toList();

                final reports = sortedReports
                    .where(
                      (r) =>
                  (filter == 'All' ||
                      r.status == filter) &&
                      '${r.title} ${r.id}'
                          .toLowerCase()
                          .contains(search.toLowerCase()),
                )
                    .toList();

                if (reports.isEmpty) {
                  return const EmptyState(
                    text: 'No reports match your search.',
                  );
                }

                return Column(
                  children: [
                    for (final report in reports)
                      StudentReportTile(
                        report: report,
                        onTap: () => openReport(
                          context,
                          report,
                          Portal.student,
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
