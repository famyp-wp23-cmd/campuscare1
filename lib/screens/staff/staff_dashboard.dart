import 'package:material_ui/material_ui.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/portal.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/metric_cards.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';

class StaffDashboard extends StatelessWidget {
  const StaffDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final assigned = demoReports
        .where((r) => r.assignee == 'Noah Williams')
        .toList();
    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RoleHeader(portal: Portal.staff),
          const PageHeading(
            title: 'My Work',
            subtitle: 'Your assigned maintenance tasks.',
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: teal,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WEDNESDAY, 18 NOV 2026',
                  style: TextStyle(color: Colors.white, fontSize: 9),
                ),
                SizedBox(height: 7),
                Text(
                  'Good morning, Noah.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'You have 3 assigned tasks.',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: AdminMetric(
                  value: '06',
                  label: 'Assigned tasks',
                  note: 'Work assigned to you',
                  bg: paleTeal,
                  valueColor: teal,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: AdminMetric(
                  value: '02',
                  label: 'To start',
                  note: 'Waiting to begin',
                  bg: paleAmber,
                  valueColor: amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: AdminMetric(
                  value: '03',
                  label: 'In progress',
                  note: 'Active jobs',
                  bg: paleTeal,
                  valueColor: teal,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: AdminMetric(
                  value: '01',
                  label: 'Completed',
                  note: 'Tasks finished',
                  bg: Color(0xFFEDF7F0),
                  valueColor: Color(0xFF337955),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          SectionTitle('My assigned work', action: 'See all', onAction: () {}),
          const SizedBox(height: 8),
          for (final report in assigned)
            AdminReportCard(
              report: report,
              onTap: () => openReport(context, report, Portal.staff),
            ),
        ],
      ),
    );
  }
}
