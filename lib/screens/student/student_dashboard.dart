import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../../constants/app_colors.dart';
import '../../models/campus_report.dart';
import '../../models/portal.dart';
import '../../utils/user_session.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_buttons.dart';
import '../../widgets/headers.dart';
import '../../widgets/metric_cards.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';
import 'ai_chat_page.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({
    super.key,
    required this.onCreate,
    required this.onOpenReports,
  });
  final VoidCallback onCreate, onOpenReports;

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
    final firstName = UserSession.getFirstName(Portal.student);

    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudentHeader(
            greeting: 'Hi, $firstName',
            subtitle: 'Welcome back. Let’s make campus better.',
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: forest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'See an issue?\nBe part of the fix.',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 21,
                          height: 1.3,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.build_outlined,
                      color: Color(0xFFDCEBB6),
                      size: 32,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ActionButton(
                  label: 'Submit New Report',
                  color: const Color(0xFFE4F0C5),
                  textColor: forest,
                  icon: Icons.add,
                  onPressed: onCreate,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // CampusCare AI Assistant Card
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AIChatPage(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: paleGreen,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.smart_toy_outlined,
                      color: forest,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CampusCare AI Assistant',
                          style: TextStyle(
                            color: ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Need help? Ask me anything.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: forest,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (user == null)
            _buildMetricsAndRecentList(context, [])
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('reports')
                  .where('reporterUid', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final documents = snapshot.data?.docs ?? [];
                final sortedDocuments = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(documents);

                sortedDocuments.sort((a, b) {
                  final aTime = a.data()['createdAt'];
                  final bTime = b.data()['createdAt'];

                  final aDate = aTime is Timestamp ? aTime.toDate() : DateTime(2000);
                  final bDate = bTime is Timestamp ? bTime.toDate() : DateTime(2000);

                  return bDate.compareTo(aDate);
                });

                final reports = sortedDocuments.map(_fromFirestore).toList();
                return _buildMetricsAndRecentList(context, reports);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildMetricsAndRecentList(
      BuildContext context,
      List<CampusReport> reports,
      ) {
    final totalCount = reports.length.toString().padLeft(2, '0');
    final pendingCount = reports
        .where((r) => r.status == 'Pending' || r.status == 'Assigned')
        .length
        .toString()
        .padLeft(2, '0');
    final inProgressCount = reports
        .where((r) => r.status == 'In Progress')
        .length
        .toString()
        .padLeft(2, '0');
    final completedCount = reports
        .where((r) => r.status == 'Completed')
        .length
        .toString()
        .padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(value: totalCount, label: 'Total Reports'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                value: pendingCount,
                label: 'Pending Reports',
                valueColor: amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                value: inProgressCount,
                label: 'In Progress',
                valueColor: teal,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                value: completedCount,
                label: 'Completed Reports',
                valueColor: forest,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionTitle(
          'Recent Reports',
          action: reports.isNotEmpty ? 'View all' : null,
          onAction: reports.isNotEmpty ? onOpenReports : null,
        ),
        const SizedBox(height: 10),
        for (final report in reports.take(3))
          StudentReportTile(
            report: report,
            onTap: () => openReport(context, report, Portal.student),
          ),
        if (reports.isEmpty)
          const EmptyState(
            text: 'No reports submitted yet. See an issue? Submit a new report!',
          ),
      ],
    );
  }
}