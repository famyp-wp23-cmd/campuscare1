import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/campus_report.dart';
import '../models/portal.dart';
import 'admin/admin_dashboard.dart';
import 'admin/admin_history.dart';
import 'admin/admin_reports.dart';
import 'profile_page.dart';
import 'staff/staff_dashboard.dart';
import 'staff/staff_work_list.dart';
import 'student/report_form_page.dart';
import 'student/student_dashboard.dart';
import 'student/student_reports.dart';
import 'updates_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.portal});
  final Portal portal;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  Color get color => widget.portal.color;
  List<String> get tabs => switch (widget.portal) {
    Portal.student => ['Home', 'Reports', 'Updates', 'Profile'],
    Portal.administrator => [
      'Overview',
      'Reports',
      'History',
      'Updates',
      'Profile',
    ],    Portal.staff => ['Home', 'My Work', 'Updates', 'Profile'],
  };

  @override
  Widget build(BuildContext context) {
    final pages = switch (widget.portal) {
      Portal.student => <Widget>[
        StudentDashboard(
          onCreate: _createReport,
          onOpenReports: () => setState(() => tab = 1),
        ),
        StudentReports(onCreate: _createReport),
        UpdatesPage(portal: widget.portal),
        ProfilePage(portal: widget.portal),
      ],
      Portal.administrator => <Widget>[
        AdminDashboard(onReports: () => setState(() => tab = 1)),
        const AdminReports(),
        const AdminHistory(),
        UpdatesPage(portal: widget.portal),
        ProfilePage(portal: widget.portal),
      ],
      Portal.staff => <Widget>[
        const StaffDashboard(),
        const StaffWorkList(),
        UpdatesPage(portal: widget.portal),
        ProfilePage(portal: widget.portal),
      ],
    };

    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: color.withValues(alpha: .12),
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          for (final item in tabs)
            NavigationDestination(
              icon: Icon(_navIcon(item)),
              selectedIcon: Icon(_navIcon(item), color: color),
              label: item,
            ),
        ],
      ),
    );
  }

  IconData _navIcon(String label) => switch (label) {
    'Home' || 'Overview' => Icons.home_outlined,
    'Reports' => Icons.receipt_long_outlined,
    'My Work' => Icons.assignment_outlined,
    'Updates' => Icons.notifications_none,
    'History' => Icons.history,
    _ => Icons.person_outline,
  };

  Future<void> _createReport() async {
    final report = await Navigator.push<CampusReport>(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormPage()),
    );
    if (report != null && mounted) {
      setState(() {
        demoReports.insert(0, report);
        tab = 1;
      });
    }
  }
}
