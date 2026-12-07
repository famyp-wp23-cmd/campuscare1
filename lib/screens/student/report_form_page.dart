import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../../constants/app_colors.dart';
import '../../models/campus_report.dart';
import '../../models/portal.dart';
import '../../utils/user_session.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_buttons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../service/report_service.dart';
import '../../service/notification_service.dart';


class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});
  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _location = TextEditingController(text: 'Ground floor · Restroom');
  final _description = TextEditingController(
    text: 'The tap keeps dripping even when fully closed. Water is collecting around the washbasin.',
  );
  String category = 'Plumbing', building = 'Library';
  
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _showUploadBottomSheet() async {
    XFile? tempImage = _selectedImage;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> chooseImage(ImageSource source) async {
              try {
                final XFile? image = await _picker.pickImage(
                  source: source,
                  imageQuality: 85,
                );

                if (image != null) {
                  setSheetState(() {
                    tempImage = image;
                  });
                }
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      source == ImageSource.camera
                          ? 'Failed to take photo: $e'
                          : 'Failed to select photo: $e',
                    ),
                  ),
                );
              }
            }

            return Container(
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: line,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Upload Image *',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: forest,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'A photo is required to help us process the repair.',
                      style: TextStyle(
                        fontSize: 13,
                        color: muted,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Gallery and Camera options
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => chooseImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Gallery'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: forest,
                              side: const BorderSide(color: line),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => chooseImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Take Photo'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: forest,
                              side: const BorderSide(color: line),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Selected Photo *',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Image preview
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: page,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: line),
                      ),
                      child: tempImage == null
                          ? const SizedBox(
                              height: 110,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 32,
                                      color: forest,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'No photo selected (Required)',
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: FutureBuilder<Uint8List>(
                                    future: tempImage!.readAsBytes(),
                                    builder: (context, snapshot) {
                                      if (snapshot.hasError) {
                                        return const SizedBox(
                                          width: 75,
                                          height: 75,
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: muted,
                                          ),
                                        );
                                      }

                                      if (!snapshot.hasData) {
                                        return const SizedBox(
                                          width: 75,
                                          height: 75,
                                          child: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      }

                                      return Image.memory(
                                        snapshot.data!,
                                        width: 75,
                                        height: 75,
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: forest,
                                            size: 15,
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            'Photo Selected',
                                            style: TextStyle(
                                              color: forest,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        tempImage!.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  onPressed: () {
                                    setSheetState(() {
                                      tempImage = null;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  tooltip: 'Remove photo',
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 20),

                    // Confirm upload
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (tempImage == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select or take a photo first.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          setState(() {
                            _selectedImage = tempImage;
                          });

                          Navigator.pop(sheetContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: forest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Confirm Upload',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImage == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: forest,
              size: 28,
            ),
            SizedBox(height: 5),
            Text(
              'Add a photo (Required *)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: forest,
                fontSize: 12,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'JPG or PNG · Max 10 MB',
              style: TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: FutureBuilder<Uint8List>(
              future: _selectedImage!.readAsBytes(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    width: 70,
                    height: 70,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                return Image.memory(
                  snapshot.data!,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: forest,
                      size: 16,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Photo Attached',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: forest,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedImage!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap to change photo',
                  style: TextStyle(
                    fontSize: 10,
                    color: teal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const BackButton(),
      title: const Text(
        'CAMPUSCARE',
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.5,
          color: forest,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 2, 24, 22),
        children: [
          const Text(
            'Submit a report',
            style: TextStyle(
              fontSize: 27,
              color: forest,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tell us what needs a little attention.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          const Text(
            '* Required fields',
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 18),
          const FieldLabel('Issue Category *'),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: category,
            items: [
              'Plumbing',
              'Electrical',
              'Facilities',
              'Furniture',
              'Other',
            ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => category = v ?? category),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Building *'),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: building,
            items: [
              'Library',
              'Block A',
              'Block B',
              'Lecture hall',
            ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => building = v ?? building),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Specific Location *'),
          const SizedBox(height: 7),
          TextField(controller: _location),
          const SizedBox(height: 16),
          const FieldLabel('Issue Description *'),
          const SizedBox(height: 7),
          TextField(controller: _description, minLines: 3, maxLines: 4),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Upload Photo *', style: TextStyle(fontSize: 13, color: ink, fontWeight: FontWeight.w600)),
              Text(
                'Required · 1 photo',
                style: TextStyle(fontSize: 10, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _showUploadBottomSheet,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: page,
                border: Border.all(color: line, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(14),
              ),
              child: _buildImagePreview(),
            ),
          ),
          const SizedBox(height: 20),
          WideButton(
            label: 'Submit Report',
            color: forest,
            onPressed: _submit,
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Your report goes directly to campus maintenance.',
              style: TextStyle(fontSize: 10, color: muted),
            ),
          ),
        ],
      ),
    ),
  );


  Future<void> _submit() async {
    if (_location.text.trim().isEmpty ||
        _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in each required field.'),
        ),
      );
      return;
    }

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please upload a photo of the issue before submitting.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in again before submitting.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final reporterName =
      UserSession.getDisplayName(Portal.student);

      final reporterEmail =
          user.email ?? UserSession.getEmail(Portal.student);

      final imageBytes = await _selectedImage!.readAsBytes();

      if (!mounted) return;

      // Create report object
      final report = CampusReport(
        id: 'RPT-${DateTime.now().millisecondsSinceEpoch}',
        title: category == 'Plumbing'
            ? 'Leaking tap'
            : '$category issue',
        category: category,
        building: building,
        location: _location.text.trim(),
        description: _description.text.trim(),
        reporter: reporterName,
        reporterUid: user.uid,
        reporterEmail: reporterEmail,
        date: 'Today',
        imageBytes: imageBytes,
      );

      // Save report to Firestore
      await ReportService.createReport(report);

      // Notify Admin
      await NotificationService.createNotification(
        recipientRole: 'administrator',
        recipientEmail: 'admin@campuscare.com',
        title: 'New Maintenance Report',
        body: '$reporterName submitted a new $category report.',
        reportId: report.id,
        reportTitle: report.title,
        type: 'submitted',
      );

      if (!mounted) return;

      // Return report to AppShell
      Navigator.pop(context, report);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

}
