import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/portal.dart';
import '../utils/user_session.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/headers.dart';
import 'portal_selection_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.portal});
  final Portal portal;

  @override
  Widget build(BuildContext context) {
    final name = UserSession.getDisplayName(portal);
    final email = UserSession.getEmail(portal);
    final color = portal.color;

    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLine(),
          const PageHeading(
            title: 'My Profile',
            subtitle: 'Your campus account, all in one place.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${portal.label} · CampusCare',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '✓ Verified account',
                      style: TextStyle(color: Color(0xFFDCEBB6), fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Account details',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Panel(
            child: Column(
              children: [
                InfoLine('Full Name', name),
                InfoLine('Email Address', email),
              ],
            ),
          ),
          const SizedBox(height: 14),
          WideButton(
            label: 'Change password',
            outline: true,
            color: color,
            onPressed: () => _changePassword(context),
          ),
          const SizedBox(height: 18),
          WideButton(
            label: 'Logout',
            outline: true,
            color: const Color(0xFFAA5148),
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn.instance.signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const PortalSelectionPage()),
        (_) => false,
      );
    }
  }

  Future<void> _changePassword(BuildContext context) => showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Change password'),
      content: const Text(
        'Password changes are shown in this interactive preview.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}
