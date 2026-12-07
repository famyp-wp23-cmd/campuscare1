import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../models/campus_report.dart';

class StudentReportTile extends StatelessWidget {
  const StudentReportTile({super.key, required this.report, required this.onTap});
  final CampusReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: report.category == 'Electrical' ? paleAmber : paleGreen,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                categoryIcon(report.category),
                color: forest,
                size: 19,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    report.building,
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                  Text(
                    '${report.id} · ${report.date}',
                    style: const TextStyle(fontSize: 9, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            StatusPill(report.status),
          ],
        ),
      ),
    ),
  );
}

class AdminReportCard extends StatelessWidget {
  const AdminReportCard({super.key, required this.report, required this.onTap});
  final CampusReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: Color(0xFFE3EBEB)),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  report.id,
                  style: const TextStyle(
                    color: teal,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
                StatusPill(report.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              report.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              '${report.category}  ·  ${report.building}',
              style: const TextStyle(fontSize: 10, color: muted),
            ),
            const SizedBox(height: 3),
            Text(
              '${report.reporter}  ·  ${report.date}',
              style: const TextStyle(fontSize: 9, color: muted),
            ),
            const SizedBox(height: 9),
            Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: paleTeal,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Text(
                    'View details',
                    style: TextStyle(
                      color: teal,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.arrow_forward, size: 15, color: teal),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final bg = status == 'Completed'
        ? const Color(0xFFEAF3E4)
        : status == 'Pending'
        ? paleAmber
        : paleTeal;
    final fg = status == 'Completed'
        ? const Color(0xFF337955)
        : status == 'Pending'
        ? amber
        : teal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(color: fg, fontSize: 9, fontWeight: FontWeight.w600),
      ),
    );
  }
}

IconData categoryIcon(String category) => switch (category) {
  'Plumbing' => Icons.water_drop_outlined,
  'Electrical' => Icons.lightbulb_outline,
  'Facilities' => Icons.ac_unit,
  'Furniture' => Icons.chair_alt_outlined,
  _ => Icons.build_outlined,
};
