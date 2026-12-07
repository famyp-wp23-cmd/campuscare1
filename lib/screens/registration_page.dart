import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_colors.dart';
import '../models/portal.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_buttons.dart';
import 'app_shell.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({
    super.key,
    this.initialEmail,
    this.initialName,
  });

  final String? initialEmail;
  final String? initialName;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isRegistering = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialName ?? '',
    );
    _emailController = TextEditingController(
      text: widget.initialEmail ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isRegistering) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields.'),
        ),
      );
      return;
    }

    if (!email.toLowerCase().endsWith('@student.tarc.edu.my')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Only @student.tarc.edu.my email accounts are allowed.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (password.length < 8 || !RegExp(r'\d').hasMatch(password)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password must be at least 8 characters and include a number.',
          ),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match.'),
        ),
      );
      return;
    }

    setState(() {
      _isRegistering = true;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        // Google user: link CampusCare password.
        if (currentUser.email?.toLowerCase() != email.toLowerCase()) {
          throw FirebaseAuthException(
            code: 'email-mismatch',
            message: 'The email must match your Google account.',
          );
        }

        final hasPasswordProvider = currentUser.providerData.any(
          (provider) => provider.providerId == 'password',
        );

        if (!hasPasswordProvider) {
          final credential = EmailAuthProvider.credential(
            email: email,
            password: password,
          );
          await currentUser.linkWithCredential(credential);
        }
        await currentUser.updateDisplayName(name);
      } else {
        // New student: create Firebase Email/Password account.
        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await credential.user?.updateDisplayName(name);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account setup completed successfully!'),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const AppShell(
            portal: Portal.student,
          ),
        ),
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Registration failed: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRegistering = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Create your account'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Join your campus community.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 22),
          const FieldLabel('Full Name'),
          const SizedBox(height: 7),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Enter your full name',
            ),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Email Address (@student.tarc.edu.my)'),
          const SizedBox(height: 7),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            readOnly: widget.initialEmail != null,
            decoration: const InputDecoration(
              hintText: 'yourname@student.tarc.edu.my',
            ),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Password'),
          const SizedBox(height: 7),
          TextField(
            controller: _passwordController,
            obscureText: !_showPassword,
            decoration: InputDecoration(
              hintText: 'Set your password',
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _showPassword = !_showPassword;
                  });
                },
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Confirm Password'),
          const SizedBox(height: 7),
          TextField(
            controller: _confirmPasswordController,
            obscureText: !_showConfirmPassword,
            decoration: InputDecoration(
              hintText: 'Confirm your password',
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _showConfirmPassword = !_showConfirmPassword;
                  });
                },
                icon: Icon(
                  _showConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Use at least 8 characters, including a number.',
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          WideButton(
            label: _isRegistering
                ? 'Registering...'
                : 'Register & Complete Setup',
            color: forest,
            onPressed: () {
              if (!_isRegistering) {
                _register();
              }
            },
          ),
        ],
      ),
    ),
  );
}
