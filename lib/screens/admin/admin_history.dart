import 'package:material_ui/material_ui.dart';
import '../../data/mock_data.dart';
import '../../models/portal.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/report_tiles.dart';
import '../report_detail_page.dart';

class AdminHistory extends StatelessWidget {
  const AdminHistory({super.key});

  @override
  Widget build(BuildContext context) => ScreenBody(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RoleHeader(portal: Portal.administrator),
        const PageHeading(
          title: 'Maintenance history',
          subtitle: 'Completed campus repairs.',
        ),
        const SizedBox(height: 18),
        for (final report in demoReports.where(
          (r) => r.status == 'Completed' || r.status == 'In Progress',
        ))
          AdminReportCard(
            report: report,
            onTap: () => openReport(context, report, Portal.administrator),
          ),
      ],
    ),
  );
}
