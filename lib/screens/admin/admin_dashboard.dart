import 'package:material_ui/material_ui.dart';
import '../../constants/app_colors.dart';
import '../../data/mock_data.dart';
import '../../models/portal.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/metric_cards.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, required this.onReports});
  final VoidCallback onReports;

  @override
  Widget build(BuildContext context) => ScreenBody(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RoleHeader(portal: Portal.administrator),
        const PageHeading(
          title: 'Dashboard',
          subtitle: 'A clearer view of your campus.',
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: teal,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'WEDNESDAY, 18 NOV 2026',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Good morning, Alex.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '12 reports need your attention',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: onReports,
                    icon: const Icon(Icons.arrow_forward, size: 19),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: teal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Expanded(
              child: AdminMetric(
                value: '128',
                label: 'Total reports',
                note: 'All campus submissions',
                bg: paleTeal,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: AdminMetric(
                value: '12',
                label: 'Pending reports',
                note: 'Awaiting assignment',
                bg: paleAmber,
                valueColor: amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: AdminMetric(
                value: '24',
                label: 'In progress',
                note: 'Repairs underway',
                bg: paleTeal,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: AdminMetric(
                value: '84',
                label: 'Completed',
                note: 'Issues resolved',
                bg: Color(0xFFEDF7F0),
                valueColor: Color(0xFF337955),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          '8 assigned reports are waiting to start.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 18),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Report statistics',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'This week',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                '32  submitted · 28 resolved',
                style: TextStyle(color: ink, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  4,
                  6,
                  3,
                  7,
                  5,
                  4,
                  3,
                ].map((n) => BarChartItem(value: n)).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionTitle(
          'Recent maintenance reports',
          action: 'See all',
          onAction: onReports,
        ),
        const SizedBox(height: 8),
        for (final report in demoReports.take(3))
          AdminReportCard(
            report: report,
            onTap: () => openReport(context, report, Portal.administrator),
          ),
      ],
    ),
  );
}
