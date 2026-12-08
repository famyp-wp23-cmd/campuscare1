import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/portal.dart';
import '../utils/user_session.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/headers.dart';
import 'portal_selection_page.dart';
import '../constants/app_colors.dart';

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


  Future<void> _changePassword(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in again.')),
      );
      return;
    }

    final hasPasswordProvider = user.providerData.any(
          (provider) => provider.providerId == 'password',
    );

    final hasGoogleProvider = user.providerData.any(
          (provider) => provider.providerId == 'google.com',
    );

    if (!hasPasswordProvider && !hasGoogleProvider) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password change is not supported for this account.'),
        ),
      );
      return;
    }

    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool isUpdating = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Change password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasPasswordProvider) ...[
                  TextField(
                    controller: currentPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Current Password',
                      hintText: 'Enter current password',
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    hintText: 'Enter new password',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    hintText: 'Confirm new password',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Use at least 8 characters, including a number.',
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
                if (!hasPasswordProvider) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'You will need to verify your Google account.',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isUpdating
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: isUpdating
                  ? null
                  : () async {
                final currentPassword =
                    currentPasswordController.text;
                final newPassword = newPasswordController.text;
                final confirmPassword =
                    confirmPasswordController.text;

                if (hasPasswordProvider &&
                    currentPassword.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your current password.'),
                    ),
                  );
                  return;
                }

                if (newPassword.isEmpty ||
                    confirmPassword.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all fields.'),
                    ),
                  );
                  return;
                }

                if (newPassword.length < 8 ||
                    !RegExp(r'\d').hasMatch(newPassword)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Password must be at least 8 characters and include a number.',
                      ),
                    ),
                  );
                  return;
                }

                if (newPassword != confirmPassword) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Passwords do not match.'),
                    ),
                  );
                  return;
                }

                if (hasPasswordProvider &&
                    currentPassword == newPassword) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'New password must be different from current password.',
                      ),
                    ),
                  );
                  return;
                }

                setDialogState(() {
                  isUpdating = true;
                });

                try {
                  if (hasPasswordProvider) {
                    final credential =
                    EmailAuthProvider.credential(
                      email: user.email!,
                      password: currentPassword,
                    );

                    await user.reauthenticateWithCredential(
                      credential,
                    );
                  } else {
                    final googleUser =
                    await GoogleSignIn.instance.authenticate();

                    final googleAuth = googleUser.authentication;

                    final credential =
                    GoogleAuthProvider.credential(
                      idToken: googleAuth.idToken,
                    );

                    await user.reauthenticateWithCredential(
                      credential,
                    );
                  }

                  await user.updatePassword(newPassword);

                  if (!dialogContext.mounted) return;

                  if (!dialogContext.mounted) return;

                  setDialogState(() {
                    isUpdating = false;
                  });

                  Navigator.of(dialogContext).pop();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password updated successfully!'),
                    ),
                  );
                } on FirebaseAuthException catch (e) {
                  if (!dialogContext.mounted) return;

                  String message;

                  switch (e.code) {
                    case 'wrong-password':
                    case 'invalid-credential':
                    case 'invalid-login-credentials':
                      message = 'Current password is incorrect.';
                      break;
                    case 'weak-password':
                      message = 'Please choose a stronger password.';
                      break;
                    case 'requires-recent-login':
                      message = 'Please log in again and retry.';
                      break;
                    case 'network-request-failed':
                      message = 'Network error. Please try again.';
                      break;
                    default:
                      message = e.message ??
                          'Failed to update password.';
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );

                  setDialogState(() {
                    isUpdating = false;
                  });
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Something went wrong. Please try again.',
                      ),
                    ),
                  );

                  setDialogState(() {
                    isUpdating = false;
                  });
                }
              },
              child: Text(
                isUpdating ? 'Updating...' : 'Update Password',
              ),
            ),
          ],
        ),
      ),
    );

    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
  }

}
