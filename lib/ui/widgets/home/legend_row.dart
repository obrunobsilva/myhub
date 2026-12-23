import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';

class LegendRow extends StatelessWidget {
  const LegendRow({super.key, required this.color, required this.label, required this.value});

  final Color color;
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          CircleAvatar(radius: 5, backgroundColor: color),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(brl.format(value)),
        ]),
      );
}
