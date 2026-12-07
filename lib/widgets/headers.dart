import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';
import '../models/portal.dart';

class BrandLine extends StatelessWidget {
  const BrandLine({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: 15),
    child: Text(
      'CAMPUSCARE',
      style: TextStyle(
        color: forest,
        fontSize: 9,
        letterSpacing: 1.7,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class StudentHeader extends StatelessWidget {
  const StudentHeader({super.key, required this.greeting, required this.subtitle});
  final String greeting, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const BrandLine(),
      Row(
        children: [
          Expanded(
            child: Text(
              greeting,
              style: const TextStyle(
                fontSize: 27,
                color: forest,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: line),
            ),
          ),
        ],
      ),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
    ],
  );
}

class RoleHeader extends StatelessWidget {
  const RoleHeader({super.key, required this.portal});
  final Portal portal;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: paleTeal,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.menu, color: portal.color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CampusCare',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              Text(
                portal.tintLabel,
                style: const TextStyle(
                  fontSize: 8,
                  color: muted,
                  letterSpacing: .5,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: Icon(Icons.person_outline, color: portal.color),
        ),
      ],
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w700,
          fontSize: 24,
        ),
      ),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
    ],
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Text(
            action!,
            style: const TextStyle(
              color: forest,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ],
  );
}
