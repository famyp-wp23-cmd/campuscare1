
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import '../widgets/report_tiles.dart';
import '../constants/app_colors.dart';
import '../models/campus_report.dart';
import '../models/portal.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_buttons.dart';
import 'staff/staff_complete_page.dart';
import '../service/report_service.dart';
import '../service/notification_service.dart';

class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({
    super.key,
    required this.report,
    required this.portal,
  });

  final CampusReport report;
  final Portal portal;

  void _showFullScreenImage(
      BuildContext context,
      Uint8List imageBytes,
      ) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                imageBytes,
                fit: BoxFit.contain,
              ),
            ),
            IconButton.filled(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int get _currentStep {
    switch (report.status.toLowerCase()) {
      case 'assigned':
        return 1;
      case 'in progress':
        return 2;
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  Widget _buildStatusTimeline() {
    const steps = [
      ('Submitted', 'Your report has been submitted.'),
      ('Assigned', 'A maintenance staff member is assigned.'),
      ('In Progress', 'Maintenance work is in progress.'),
      ('Completed', 'The reported issue has been resolved.'),
    ];

    final currentStep = _currentStep;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Timeline',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: forest,
            ),
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < steps.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= currentStep
                              ? teal
                              : const Color(0xFFE5EBE8),
                        ),
                        child: Icon(
                          i <= currentStep
                              ? Icons.check
                              : Icons.circle_outlined,
                          size: 13,
                          color: i <= currentStep
                              ? Colors.white
                              : muted,
                        ),
                      ),
                      if (i != steps.length - 1)
                        Container(
                          width: 2,
                          height: 35,
                          color: i < currentStep
                              ? teal
                              : const Color(0xFFE5EBE8),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].$1,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: i <= currentStep ? forest : muted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          steps[i].$2,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAdminRemarks() {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.comment_outlined,
                color: teal,
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Admin Remarks',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            report.adminRemarks.isEmpty
                ? 'No remarks from the administrator yet.'
                : report.adminRemarks,
            style: const TextStyle(
              color: ink,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = portal == Portal.administrator;
    final staff = portal == Portal.staff;
    final student = !admin && !staff;
    final color = portal.color;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          admin ? 'CampusCare' : 'MY REPORTS',
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            color: forest,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              admin
                  ? 'Report details'
                  : staff
                  ? 'Work details'
                  : 'Report Details',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: forest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              admin
                  ? 'Review, assign and resolve.'
                  : staff
                  ? 'Review the assigned maintenance task.'
                  : 'View your report information and progress.',
              style: const TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),

            // Report Information
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        report.id,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      StatusPill(report.status),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Text(
                    report.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reported ${report.date}',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                  const Divider(height: 22),
                  const Text(
                    'Report Information',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  InfoLine('Issue category', report.category),
                  InfoLine('Building', report.building),
                  InfoLine('Specific location', report.location),
                  if (admin || staff)
                    InfoLine('Reported by', report.reporter),
                  if (report.assignee.isNotEmpty)
                    InfoLine('Assigned to', report.assignee),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Issue Description
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Issue Description',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    report.description,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            // Attached Photo
            if (report.imageBytes != null) ...[
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Attached Photo',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Tap for full image',
                          style: TextStyle(
                            fontSize: 10,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => _showFullScreenImage(
                        context,
                        report.imageBytes!,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: Image.memory(
                            report.imageBytes!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Student-only sections
            if (student) ...[
              const SizedBox(height: 12),
              _buildStatusTimeline(),
              const SizedBox(height: 12),
              _buildAdminRemarks(),
            ],

            // Admin and Staff actions
            if (admin || staff) ...[
              const SizedBox(height: 14),
              if (admin)
                Row(
                  children: [
                    Expanded(
                      child: WideButton(
                        label: 'Assign staff',
                        color: teal,
                        onPressed: () => _assign(context, report),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: WideButton(
                        label: 'Update status',
                        outline: true,
                        color: teal,
                        onPressed: () => _setStatus(context, report),
                      ),
                    ),
                  ],
                ),
              if (staff)
                WideButton(
                  label: 'Update work status',
                  color: teal,
                  onPressed: () => _complete(context, report),
                ),
            ],

            // Student back button
            if (student) ...[
              const SizedBox(height: 16),
              WideButton(
                label: 'Back to My Reports',
                color: forest,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ],
        ),
      ),
    );
  }


  Future<void> _assign(
      BuildContext context,
      CampusReport report,
      ) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in [
              'Noah Williams',
              'Daniel Lee',
              'Mia Chen',
            ])
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(name),
                onTap: () => Navigator.pop(context, name),
              ),
          ],
        ),
      ),
    );

    if (result == null) return;

    final oldAssignee = report.assignee;
    final oldStatus = report.status;

    report.assignee = result;
    report.status = 'Assigned';

    // 1. Save assignment to Firestore
    try {
      await ReportService.updateReport(report);
    } catch (e) {
      report.assignee = oldAssignee;
      report.status = oldStatus;

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to assign staff: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // 2. Notify the Student
    try {
      if (report.reporterEmail.trim().isNotEmpty) {
        await NotificationService.createNotification(
          recipientRole: 'student',
          recipientEmail: report.reporterEmail,
          title: 'Report Assigned',
          body: '$result has been assigned to your maintenance report.',
          reportId: report.id,
          reportTitle: report.title,
          type: 'assigned',
        );
      }
    } catch (e) {
      debugPrint('STUDENT NOTIFICATION FAILED: $e');
    }

    // 3. Notify the assigned Staff
    // Noah's Firebase account email
    final staffEmails = {
      'Noah Williams': 'noah.williams@campuscare.com',
    };

    final staffEmail = staffEmails[result];

    if (staffEmail != null) {
      try {
        await NotificationService.createNotification(
          recipientRole: 'staff',
          recipientEmail: staffEmail,
          title: 'New Task Assigned',
          body: 'You have been assigned a maintenance task: ${report.title}.',
          reportId: report.id,
          reportTitle: report.title,
          type: 'task_assigned',
        );

        debugPrint('STAFF NOTIFICATION CREATED SUCCESSFULLY');
        debugPrint('Staff: $result');
        debugPrint('Email: $staffEmail');
      } catch (e, stackTrace) {
        debugPrint('STAFF NOTIFICATION FAILED: $e');
        debugPrintStack(stackTrace: stackTrace);
      }
    } else {
      debugPrint('No Firebase email mapping found for $result');
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            staffEmail == null
                ? 'Assigned to $result. Student notification processed, but no Staff email mapping exists.'
                : 'Assigned to $result. Student and Staff notifications processed.',
          ),
        ),
      );
    }
  }



  Future<void> _setStatus(
      BuildContext context,
      CampusReport report,
      ) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final status in [
              'Pending',
              'Assigned',
              'In Progress',
              'Completed',
            ])
              ListTile(
                title: Text(status),
                trailing: report.status == status
                    ? const Icon(Icons.check, color: teal)
                    : null,
                onTap: () => Navigator.pop(context, status),
              ),
          ],
        ),
      ),
    );

    if (result == null || result == report.status) return;

    final oldStatus = report.status;

    // Update local report status
    report.status = result;

    // 1. Save status to Firestore
    try {
      await ReportService.updateReport(report);
    } catch (e) {
      report.status = oldStatus;

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // 2. Notify the Student
    if (report.reporterEmail.trim().isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Status updated, but student notification could not be sent.',
            ),
          ),
        );
      }
      return;
    }


    try {
      await NotificationService.createNotification(
        recipientRole: 'student',
        recipientEmail: report.reporterEmail,
        title: 'Report Status Updated',
        body: 'Your maintenance report "${report.title}" status has been updated to $result.',
        reportId: report.id,
        reportTitle: report.title,
        type: 'status_updated',
      );

      debugPrint('STATUS NOTIFICATION CREATED SUCCESSFULLY');
      debugPrint('Recipient: ${report.reporterEmail}');
      debugPrint('Report: ${report.id}');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to $result. Notification created.'),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('STATUS NOTIFICATION FAILED: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Notification failed: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }

  }


  Future<void> _complete(
      BuildContext context,
      CampusReport report,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StaffCompletePage(report: report),
      ),
    );
  }
}

void openReport(
    BuildContext context,
    CampusReport report,
    Portal portal,
    ) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ReportDetailPage(
        report: report,
        portal: portal,
      ),
    ),
  );
}
