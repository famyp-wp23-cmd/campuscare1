import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../models/portal.dart';
import '../widgets/custom_buttons.dart';
import 'login_page.dart';

class PortalSelectionPage extends StatelessWidget {
  const PortalSelectionPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 300,
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
              color: paleTeal,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'CampusCare',
                  style: TextStyle(
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                    color: teal,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'One campus. Better care.',
                  style: TextStyle(fontSize: 17, color: ink),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your campus. Connected.',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Report an issue or coordinate the repair. Choose your portal to get started.',
                    style: TextStyle(color: muted, height: 1.45),
                  ),
                  const SizedBox(height: 28),
                  WideButton(
                    label: 'Continue as student',
                    color: teal,
                    onPressed: () => _openLogin(context, Portal.student),
                  ),
                  const SizedBox(height: 12),
                  WideButton(
                    label: 'Continue as administrator',
                    outline: true,
                    color: teal,
                    onPressed: () => _openLogin(context, Portal.administrator),
                  ),
                  const SizedBox(height: 12),
                  WideButton(
                    label: 'Continue as staff',
                    outline: true,
                    color: teal,
                    onPressed: () => _openLogin(context, Portal.staff),
                  ),
                  const Spacer(),
                  const Center(
                    child: Text(
                      'Interactive preview · sample accounts and reports',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _openLogin(BuildContext context, Portal portal) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => LoginPage(portal: portal)),
  );
}
