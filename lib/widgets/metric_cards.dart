import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.value,
    required this.label,
    this.valueColor = forest,
  });
  final String value, label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Container(
    height: 76,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            height: 1,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
        const Spacer(),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9, color: muted),
        ),
      ],
    ),
  );
}

class AdminMetric extends StatelessWidget {
  const AdminMetric({
    super.key,
    required this.value,
    required this.label,
    required this.note,
    required this.bg,
    this.valueColor = teal,
  });
  final String value, label, note;
  final Color bg, valueColor;

  @override
  Widget build(BuildContext context) => Container(
    height: 100,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11)),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 27,
            height: 1,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
        const Spacer(),
        Text(
          note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: muted, fontSize: 9),
        ),
      ],
    ),
  );
}

class BarChartItem extends StatelessWidget {
  const BarChartItem({super.key, required this.value});
  final int value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('$value', style: const TextStyle(fontSize: 9, color: teal)),
      const SizedBox(height: 4),
      Container(
        width: 24,
        height: value * 8.0,
        decoration: BoxDecoration(
          color: teal.withValues(alpha: .3),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    ],
  );
}
