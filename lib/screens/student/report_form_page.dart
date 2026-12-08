import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:typed_data';

import '../../constants/app_colors.dart';
import '../../models/campus_locations.dart';
import '../../models/campus_report.dart';
import '../../models/portal.dart';
import '../../service/notification_service.dart';
import '../../service/report_service.dart';
import '../../utils/user_session.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_buttons.dart';

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _location = TextEditingController();
  final _description = TextEditingController();
  final _otherCategory = TextEditingController();

  String category = 'Plumbing';
  String building = 'Library';

  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  bool _isDuplicateWarningVisible = false;
  String _duplicateReportTitle = '';
  String _duplicateReportStatus = '';

  @override
  void initState() {
    super.initState();
    _checkDuplicateReports();
  }

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
    _otherCategory.dispose();
    super.dispose();
  }

  // --- DYNAMIC PLACEHOLDERS & HINTS ---

  String get _locationHint => switch (CampusLocations.getCategoryForBuilding(building)) {
    'West Campus' => 'e.g., PA101, Male Washroom, 2nd Floor Corridor',
    'East Campus' => 'e.g., SA204, Student Lounge, Level 1 Lobby',
    'DK Halls' => 'e.g., Front Row, Stage Area, Projection Control Room',
    'Facilities' => 'e.g., Level 2 Study Room, Cyber Lab 3, Court 1',
    _ => 'e.g., Room 101, Washroom, 2nd Floor Corridor',
  };

  String get _descriptionHint => switch (category) {
    'Facilities' =>
    'e.g., Not cooling, leaking water, loud noise, AC won\'t turn on...',
    'Electrical' =>
    'e.g., Flickering lights, no power outlet, HDMI broken, mic no sound...',
    'Plumbing' =>
    'e.g., Tap dripping continuously, clogged sink, toilet won\'t flush...',
    'Furniture' =>
    'e.g., Loose desk leg, broken chair back, damaged whiteboard...',
    _ => 'e.g., Describe the exact issue and what needs repair...',
  };

  List<String> get _quickChipsForCategory => switch (category) {
    'Plumbing' => [
      'Leaking 💧',
      'Clogged 🚫',
      'Low Pressure 🚰',
      'No Water ❌'
    ],
    'Electrical' => [
      'No Power ⚡',
      'Flickering 💡',
      'Broken Cable 🔌',
      'Short Circuit ⚠️'
    ],
    'Facilities' => [
      'Not Cooling ❄️',
      'Loud Noise 🔊',
      'Leaking Water 💧',
      'Won\'t Turn On 🔴'
    ],
    'Furniture' => [
      'Broken/Loose 🪑',
      'Unstable ⚠️',
      'Missing Part 🧩',
      'Damaged Surface 🪵'
    ],
    _ => [
      'Damaged 🛠️',
      'Needs Cleaning 🧹',
      'Safety Hazard ⚠️',
      'Urgent Fix 🚨'
    ],
  };

  // --- ACTIONS & HELPER METHODS ---

  void _insertLocationTag(String tag) {
    final current = _location.text.trim();
    if (current.isEmpty) {
      _location.text = '$tag - ';
    } else if (!current.contains(tag)) {
      _location.text = '$tag - $current';
    }
  }

  void _appendChipToDescription(String chipLabel) {
    final cleanText =
    chipLabel.replaceAll(RegExp(r'[^\w\s/\\-]'), '').trim();
    final current = _description.text.trim();
    if (current.isEmpty) {
      _description.text = cleanText;
    } else if (!current.toLowerCase().contains(cleanText.toLowerCase())) {
      _description.text = '$current, $cleanText';
    }
  }

  Future<void> _checkDuplicateReports() async {
    final activeCategory =
    category == 'Other' ? _otherCategory.text.trim() : category;
    if (activeCategory.isEmpty) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('reports')
          .where('building', isEqualTo: building)
          .limit(10)
          .get();

      final duplicates = snapshot.docs.where((doc) {
        final data = doc.data();
        final status = data['status'] as String? ?? '';
        final cat = data['category'] as String? ?? '';
        return status != 'Completed' &&
            cat.toLowerCase() == activeCategory.toLowerCase();
      }).toList();

      if (duplicates.isNotEmpty && mounted) {
        final firstDoc = duplicates.first.data();
        setState(() {
          _isDuplicateWarningVisible = true;
          _duplicateReportTitle = firstDoc['title'] as String? ?? 'Active Issue';
          _duplicateReportStatus = firstDoc['status'] as String? ?? 'In Progress';
        });
      } else if (mounted) {
        setState(() {
          _isDuplicateWarningVisible = false;
        });
      }
    } catch (_) {}
  }

  Future<void> _showBuildingPicker() async {
    String selectedCategoryTab = 'All';
    String searchQuery = '';

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            List<MapEntry<String, String>> filteredList = [];

            CampusLocations.categorizedLocations.forEach((catName, buildings) {
              if (selectedCategoryTab == 'All' || selectedCategoryTab == catName) {
                for (final b in buildings) {
                  if (searchQuery.isEmpty ||
                      b.toLowerCase().contains(searchQuery.toLowerCase())) {
                    filteredList.add(MapEntry(b, catName));
                  }
                }
              }
            });

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: line,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Campus Building / Location',
                          style: TextStyle(
                            fontSize: 18,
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
                    const SizedBox(height: 10),

                    // Search Bar
                    TextField(
                      onChanged: (v) => setSheetState(() => searchQuery = v),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search, color: forest),
                        hintText: 'Search building name, block, or DK hall...',
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Category Tabs
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          'All',
                          'West Campus',
                          'East Campus',
                          'Facilities',
                          'DK Halls',
                        ].map((tabName) {
                          final isSelected = selectedCategoryTab == tabName;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(tabName),
                              selected: isSelected,
                              selectedColor: paleGreen,
                              onSelected: (_) {
                                setSheetState(() {
                                  selectedCategoryTab = tabName;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Filtered Building List
                    Expanded(
                      child: filteredList.isEmpty
                          ? const Center(
                        child: Text(
                          'No matching campus building found.',
                          style: TextStyle(color: muted),
                        ),
                      )
                          : ListView.separated(
                        itemCount: filteredList.length,
                        separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: line),
                        itemBuilder: (context, index) {
                          final item = filteredList[index];
                          final buildingName = item.key;
                          final catName = item.value;
                          final isCurrent = buildingName == building;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            title: Text(
                              buildingName,
                              style: TextStyle(
                                fontWeight: isCurrent
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isCurrent ? forest : ink,
                              ),
                            ),
                            subtitle: Text(
                              catName,
                              style: const TextStyle(
                                  fontSize: 11, color: muted),
                            ),
                            trailing: isCurrent
                                ? const Icon(Icons.check_circle,
                                color: forest)
                                : const Icon(Icons.chevron_right,
                                color: muted, size: 20),
                            onTap: () {
                              Navigator.pop(sheetContext, buildingName);
                            },
                          );
                        },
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

    if (result != null && mounted) {
      setState(() {
        building = result;
      });
      _checkDuplicateReports();
    }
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
                              padding:
                              const EdgeInsets.symmetric(vertical: 15),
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
                              padding:
                              const EdgeInsets.symmetric(vertical: 15),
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
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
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
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (tempImage == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                Text('Please select or take a photo first.'),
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

          // 1. Issue Category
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
            ]
                .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                .toList(),
            onChanged: (v) {
              setState(() {
                category = v ?? category;
              });
              _checkDuplicateReports();
            },
          ),

          // 2. Custom Other Option Field (Placed AFTER Category & BEFORE Building)
          if (category == 'Other') ...[
            const SizedBox(height: 16),
            const FieldLabel('Other Category Specification *'),
            const SizedBox(height: 7),
            TextField(
              controller: _otherCategory,
              onChanged: (_) => _checkDuplicateReports(),
              decoration: const InputDecoration(
                hintText: 'e.g. Broken Door Handle, Pest Control',
              ),
            ),
          ],

          const SizedBox(height: 16),

          // 3. Searchable Categorized Building Selection Sheet
          const FieldLabel('Building / Location *'),
          const SizedBox(height: 7),

          InkWell(
            onTap: _showBuildingPicker,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: line),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.domain, color: forest, size: 20),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            building,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                          Text(
                            CampusLocations.getCategoryForBuilding(building),
                            style: const TextStyle(
                              fontSize: 10,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Icon(Icons.unfold_more, color: muted),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 4. Specify Location with Quick Tags & Dynamic Placeholder
          const FieldLabel('Specify Location *'),
          const SizedBox(height: 7),

          // Quick Location Tags
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              '[ Room / Lab ]',
              '[ Washroom ]',
              '[ Corridor ]',
              '[ Stairs / Lift ]',
            ]
                .map(
                  (tag) => ActionChip(
                label: Text(
                  tag,
                  style: const TextStyle(fontSize: 11, color: forest),
                ),
                backgroundColor: paleGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: line),
                ),
                onPressed: () => _insertLocationTag(
                  tag.replaceAll('[', '').replaceAll(']', '').trim(),
                ),
              ),
            )
                .toList(),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: _location,
            decoration: InputDecoration(
              hintText: _locationHint,
            ),
          ),

          // Silent Duplicate Prevention Banner
          if (_isDuplicateWarningVisible) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: amber.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: amber, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Similar active report found at $building!',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: amber,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Title: $_duplicateReportTitle (Status: $_duplicateReportStatus). Our team is processing it!',
                          style:
                          const TextStyle(fontSize: 10, color: ink),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // 5. Issue Description with Dynamic Placeholder & Quick Fault Chips
          const FieldLabel('Issue Description *'),
          const SizedBox(height: 7),

          TextField(
            controller: _description,
            minLines: 3,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: _descriptionHint,
            ),
          ),

          const SizedBox(height: 8),

          // Quick Fault Chips for Description
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _quickChipsForCategory
                .map(
                  (chip) => ActionChip(
                label: Text(
                  chip,
                  style: const TextStyle(fontSize: 11, color: ink),
                ),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: line),
                ),
                onPressed: () => _appendChipToDescription(chip),
              ),
            )
                .toList(),
          ),

          const SizedBox(height: 16),

          // 6. Upload Photo
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Upload Photo *',
                  style: TextStyle(
                      fontSize: 13,
                      color: ink,
                      fontWeight: FontWeight.w600)),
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
    if (_location.text.trim().isEmpty || _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in each required field.'),
        ),
      );
      return;
    }

    if (category == 'Other' && _otherCategory.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please specify your category for Other.'),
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
      final reporterName = UserSession.getDisplayName(Portal.student);
      final reporterEmail = user.email ?? UserSession.getEmail(Portal.student);
      final imageBytes = await _selectedImage!.readAsBytes();

      if (!mounted) return;

      final finalCategory =
      category == 'Other' ? _otherCategory.text.trim() : category;

      final report = CampusReport(
        id: 'RPT-${DateTime.now().millisecondsSinceEpoch}',
        title: finalCategory == 'Plumbing'
            ? 'Leaking tap'
            : '$finalCategory issue',
        category: finalCategory,
        building: building,
        location: _location.text.trim(),
        description: _description.text.trim(),
        reporter: reporterName,
        reporterUid: user.uid,
        reporterEmail: reporterEmail,
        date: 'Today',
        imageBytes: imageBytes,
      );

      await ReportService.createReport(report);

      await NotificationService.createNotification(
        recipientRole: 'administrator',
        recipientEmail: 'admin@campuscare.com',
        title: 'New Maintenance Report',
        body: '$reporterName submitted a new $finalCategory report.',
        reportId: report.id,
        reportTitle: report.title,
        type: 'submitted',
      );

      if (!mounted) return;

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