import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_buttons.dart';

class RecoveryPage extends StatelessWidget {
  const RecoveryPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reset password')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Account recovery',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        const Text(
          'Enter your campus email and we’ll send a reset link.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 22),
        const FieldLabel('Email Address'),
        const SizedBox(height: 8),
        const TextField(
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(hintText: 'you@university.edu'),
        ),
        const SizedBox(height: 20),
        WideButton(
          label: 'Send reset link',
          color: forest,
          onPressed: () => showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Check your email'),
              content: Text(
                'If an account exists for that address, a reset link has been sent.',
              ),
              actions: [CloseButton()],
            ),
          ),
        ),
      ],
    ),
  );
}
