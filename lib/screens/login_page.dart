import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../widgets/google_sign_in_button_stub.dart'
if (dart.library.js_interop) 'package:google_sign_in_web/web_only.dart'
as google_web;
import '../constants/app_colors.dart';
import '../models/portal.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_buttons.dart';
import 'app_shell.dart';
import 'recovery_page.dart';
import 'registration_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.portal});

  final Portal portal;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _showPassword = false;
  bool _isGoogleSigningIn = false;
  bool _isEmailSigningIn = false;
  StreamSubscription<GoogleSignInAuthenticationEvent>?
  _googleAuthSubscription;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      _googleAuthSubscription =
          GoogleSignIn.instance.authenticationEvents.listen(
                (event) {
              if (event is GoogleSignInAuthenticationEventSignIn) {
                _handleWebGoogleSignIn(event.user);
              }
            },
            onError: (error) {
              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Google Sign-In failed: $error'),
                ),
              );
            },
          );
    }
  }
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _googleAuthSubscription?.cancel();
    super.dispose();
  }

  // Google Sign-In with domain validation & redirect to set password
  Future<void> _handleWebGoogleSignIn(
      GoogleSignInAccount googleUser,
      ) async {
    if (!mounted || _isGoogleSigningIn) return;

    setState(() {
      _isGoogleSigningIn = true;
    });

    try {
      final email = googleUser.email;

      // Only allow TAR UMT student accounts
      if (!email.toLowerCase().endsWith('@student.tarc.edu.my')) {
        await GoogleSignIn.instance.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please use your TAR UMT student email account.',
            ),
          ),
        );
        return;
      }

      // Get Google ID token
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Google ID token is unavailable.');
      }

      // Sign in with Firebase
      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;

      final hasPassword = userCredential.user?.providerData.any(
            (provider) => provider.providerId == 'password',
      ) ??
          false;

      if (hasPassword) {
        _enter(context);
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RegistrationPage(
              initialEmail: email,
              initialName: googleUser.displayName,
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google Sign-In failed: ${e.message}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google Sign-In failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleSigningIn = false;
        });
      }
    }
  }
  Future<void> _signInWithGoogle() async {
    if (_isGoogleSigningIn || kIsWeb) return;

    setState(() {
      _isGoogleSigningIn = true;
    });

    try {
      // Open Google Account selection
      final googleUser = await GoogleSignIn.instance.authenticate();

      final email = googleUser.email;

      if (!email.toLowerCase().endsWith('@student.tarc.edu.my')) {
        await GoogleSignIn.instance.signOut();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Access denied. Only @student.tarc.edu.my email accounts are allowed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Get Google authentication token
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Google ID Token is missing.');
      }

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      // Authenticate with Firebase
      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;

      final user = userCredential.user;

      if (user == null) {
        throw Exception('Firebase user could not be created.');
      }

      // Check whether CampusCare password has been linked
      final hasPasswordProvider = user.providerData.any(
            (provider) => provider.providerId == 'password',
      );

      if (hasPasswordProvider) {
        // Existing user: go directly to Dashboard
        _enter(context);
      } else {
        // New Google user: go to Registration Page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RegistrationPage(
              initialEmail: email,
              initialName: googleUser.displayName,
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Firebase login failed: ${e.message}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google Sign-In failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleSigningIn = false;
        });
      }
    }
  }

  Future<void> _signInWithEmailPassword() async {
    if (_isEmailSigningIn) return;

    final email = _email.text.trim();
    final password = _password.text;

    // Validate empty fields
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email and password.'),
        ),
      );
      return;
    }

    // Only allow student email
    if (!email.toLowerCase().endsWith('@student.tarc.edu.my')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please use your @student.tarc.edu.my email.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isEmailSigningIn = true;
    });

    try {
      // Sign in with Firebase Email and Password
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      // Successful login
      _enter(context);

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
          backgroundColor: Colors.red,
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _isEmailSigningIn = false;
        });
      }
    }
  }

  Future<void> _signInWithPresetAccount() async {
    if (_isEmailSigningIn) return;

    final email = _email.text.trim().toLowerCase();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email and password.'),
        ),
      );
      return;
    }

    // Preset accounts for Admin and Staff
    final Map<String, String> accounts =
    widget.portal == Portal.administrator
        ? {
      'admin@campuscare.com': 'Admin@123',
    }
        : widget.portal == Portal.staff
        ? {
      'staff@campuscare.com': 'Staff@123',
      'noah.williams@campuscare.com': 'Staff@456',
    }
        : {};

    // Validate the original Demo Login credentials
    if (accounts[email] != password) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid email or password.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isEmailSigningIn = true;
    });

    try {
      // Clear previous Student / Admin / Staff Firebase session
      await FirebaseAuth.instance.signOut();

      // Sign in Admin or Staff using Firebase Authentication
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      // Enter the correct portal
      _enter(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'user-not-found':
          message = 'Firebase account not found.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Firebase email or password is incorrect.';
          break;
        case 'invalid-email':
          message = 'Invalid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Firebase login failed.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isEmailSigningIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.portal.color;
    final isStudent = widget.portal == Portal.student;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: page,
        leading: const BackButton(),
        title: Text(
          widget.portal.tintLabel,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            color: muted,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 10, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CampusCare',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      Text(
                        widget.portal.label.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          letterSpacing: 2,
                          color: muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                'Welcome Back',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                isStudent
                    ? 'A better campus starts with you.\nLog in to report an issue and track its progress.'
                    : 'Sign in to coordinate campus maintenance.',
                style: const TextStyle(
                  color: muted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              const FieldLabel('Email Address'),
              const SizedBox(height: 8),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.mail_outline),
                  hintText: 'you@university.edu',
                ),
              ),
              const SizedBox(height: 20),
              const FieldLabel('Password'),
              const SizedBox(height: 8),
              TextField(
                controller: _password,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  hintText: 'Enter your password',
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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecoveryPage(),
                    ),
                  ),
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              WideButton(
                label: _isEmailSigningIn ? 'Signing in...' : 'Login',
                color: color,
                trailing: Icons.arrow_forward,
                onPressed: () {
                  if (widget.portal == Portal.student) {
                    _signInWithEmailPassword();
                  } else {
                    _signInWithPresetAccount();
                  }
                },
              ),
              if (isStudent) ...[
                const SizedBox(height: 16),

                const Center(
                  child: Text(
                    'or',
                    style: TextStyle(color: muted),
                  ),
                ),

                const SizedBox(height: 12),

                if (kIsWeb)
                  Center(
                    child: google_web.renderButton(),
                  )
                else
                  WideButton(
                    label: _isGoogleSigningIn
                        ? 'Signing in...'
                        : 'Continue with Google',
                    outline: true,
                    color: color,
                    onPressed: () {
                      if (!_isGoogleSigningIn) {
                        _signInWithGoogle();
                      }
                    },
                  ),

                const SizedBox(height: 18),

                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text(
                        'New to campus? ',
                        style: TextStyle(color: muted),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegistrationPage(),
                          ),
                        ),
                        child: Text(
                          'Register',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 26),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.home_work_outlined,
                      color: forest,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Small reports. Better spaces.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: forest,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Let’s take care of our campus, together.',
                            style: TextStyle(
                              fontSize: 11,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Change portal',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Existing normal login navigation
  void _enter(BuildContext context) => Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => AppShell(portal: widget.portal),
    ),
        (_) => false,
  );
}
