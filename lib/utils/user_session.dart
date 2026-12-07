import 'package:firebase_auth/firebase_auth.dart';
import '../models/portal.dart';

class UserSession {
  static String getDisplayName(Portal portal) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        return user.displayName!.trim();
      }
      if (user.email != null && user.email!.trim().isNotEmpty) {
        final emailPrefix = user.email!.split('@').first;
        final parts = emailPrefix.split(RegExp(r'[_.]'));
        return parts
            .map((s) => s.isNotEmpty
                ? '${s[0].toUpperCase()}${s.substring(1)}'
                : s)
            .join(' ');
      }
    }
    return switch (portal) {
      Portal.student => 'Alex Morgan',
      Portal.administrator => 'Admin Alex',
      Portal.staff => 'Noah Williams',
    };
  }

  static String getFirstName(Portal portal) {
    final name = getDisplayName(portal);
    final parts = name.split(' ');
    return parts.isNotEmpty ? parts.first : name;
  }

  static String getEmail(Portal portal) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null && user.email!.isNotEmpty) {
      return user.email!;
    }
    return switch (portal) {
      Portal.student => 'alex.morgan@student.tarc.edu.my',
      Portal.administrator => 'admin@campuscare.com',
      Portal.staff => 'noah.williams@campuscare.com',
    };
  }
}
