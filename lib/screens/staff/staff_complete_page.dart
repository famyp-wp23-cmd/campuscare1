import 'package:material_ui/material_ui.dart';
import '../../constants/app_colors.dart';
import '../../models/campus_report.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_buttons.dart';
import '../../service/report_service.dart';
import '../../service/notification_service.dart';

class StaffCompletePage extends StatefulWidget {
  const StaffCompletePage({super.key, required this.report});
  final CampusReport report;
  @override
  State<StaffCompletePage> createState() => _StaffCompletePageState();
}

class _StaffCompletePageState extends State<StaffCompletePage> {
  String status = 'Completed';
  bool _isSaving = false;
  final note = TextEditingController(
    text: 'The repair is complete and the area is safe to use.',
  );

  Future<void> _saveUpdate() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final oldStatus = widget.report.status;

    // Update report status locally
    widget.report.status = status;

    // 1. Save status to Firestore
    try {
      await ReportService.updateReport(widget.report);
    } catch (e) {
      widget.report.status = oldStatus;

      if (mounted) {
        setState(() {
          _isSaving = false;
        });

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
    String? notificationError;

    if (widget.report.reporterEmail.trim().isEmpty) {
      notificationError = 'Student email is missing.';
    } else {
      try {
        await NotificationService.createNotification(
          recipientRole: 'student',
          recipientEmail: widget.report.reporterEmail,
          title: 'Report Status Updated',
          body: 'Your maintenance report "${widget.report.title}" status has been updated to $status.',
          reportId: widget.report.id,
          reportTitle: widget.report.title,
          type: 'status_updated',
        );

        debugPrint('STAFF STATUS NOTIFICATION CREATED SUCCESSFULLY');
        debugPrint('Recipient: ${widget.report.reporterEmail}');
        debugPrint('New status: $status');
      } catch (e, stackTrace) {
        notificationError = e.toString();

        debugPrint('STAFF STATUS NOTIFICATION FAILED: $e');
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (notificationError == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status updated to $status. Student has been notified.',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status updated, but notification failed: $notificationError',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }

    Navigator.pop(context);
  }

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Complete work')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Confirm the repair is finished.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.report.id,
                style: const TextStyle(color: teal, fontSize: 11),
              ),
              const SizedBox(height: 7),
              Text(
                widget.report.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Current status'),
        const SizedBox(height: 7),
        ReadOnlyField(widget.report.status),
        const SizedBox(height: 16),
        const FieldLabel('New status *'),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: status,
          items: [
            'In Progress',
            'Completed',
          ].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
          onChanged: (v) => setState(() => status = v ?? status),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Completion note'),
        const SizedBox(height: 7),
        TextField(controller: note, minLines: 3, maxLines: 4),
        const SizedBox(height: 20),
        WideButton(
          label: _isSaving ? 'Saving...' : 'Save update',
          color: teal,
          onPressed: _saveUpdate,
        ),
      ],
    ),
  );
}
