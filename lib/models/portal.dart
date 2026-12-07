import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

enum Portal { student, administrator, staff }

extension PortalName on Portal {
  String get label => switch (this) {
    Portal.student => 'Student',
    Portal.administrator => 'Administrator',
    Portal.staff => 'Staff',
  };
  String get tintLabel => switch (this) {
    Portal.student => 'STUDENT PORTAL',
    Portal.administrator => 'MAINTENANCE  /  ADMIN',
    Portal.staff => 'MAINTENANCE  /  STAFF',
  };
  Color get color => this == Portal.student ? forest : teal;
}
