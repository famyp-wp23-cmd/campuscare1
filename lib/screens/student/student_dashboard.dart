import 'package:material_ui/material_ui.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/portal.dart';
import '../../utils/user_session.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_buttons.dart';
import '../../widgets/headers.dart';
import '../../widgets/metric_cards.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({
    super.key,
    required this.onCreate,
    required this.onOpenReports,
  });
  final VoidCallback onCreate, onOpenReports;

  @override
  Widget build(BuildContext context) {
    final name = UserSession.getDisplayName(Portal.student);
    final firstName = UserSession.getFirstName(Portal.student);
    final email = UserSession.getEmail(Portal.student);

    final isDemoAlex = email == 'alex.morgan@student.tarc.edu.my' ||
        email == 'alex.morgan@university.edu' ||
        name == 'Alex Morgan';

    final userReports = isDemoAlex
        ? demoReports
        : demoReports
            .where((r) =>
                r.reporter.toLowerCase() == name.toLowerCase() ||
                r.reporter.toLowerCase() == email.toLowerCase() ||
                r.reporter.toLowerCase() == firstName.toLowerCase())
            .toList();

    final totalCount = userReports.length.toString().padLeft(2, '0');
    final pendingCount = userReports
        .where((r) =>
            r.status == 'Pending' ||
            r.status == 'Assigned' ||
            r.status == 'In Progress')
        .length
        .toString()
        .padLeft(2, '0');
    final completedCount = userReports
        .where((r) => r.status == 'Completed')
        .length
        .toString()
        .padLeft(2, '0');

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
          const SizedBox(height: 22),
          const SectionTitle('Your reports at a glance'),
          const SizedBox(height: 12),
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
              const SizedBox(width: 10),
              Expanded(
                child: MetricCard(value: completedCount, label: 'Completed Reports'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SectionTitle(
            'Recent Reports',
            action: userReports.isNotEmpty ? 'View all' : null,
            onAction: userReports.isNotEmpty ? onOpenReports : null,
          ),
          const SizedBox(height: 10),
          for (final report in userReports.take(3))
            StudentReportTile(
              report: report,
              onTap: () => openReport(context, report, Portal.student),
            ),
          if (userReports.isEmpty)
            const EmptyState(
              text: 'No reports submitted yet. See an issue? Submit a new report!',
            ),
        ],
      ),
    );
  }
}
