import 'package:material_ui/material_ui.dart';

/// Campo que, ao tocar, abre uma roda de seleção de números (ex.: 1 a 99).
class NumberWheelField extends StatelessWidget {
  const NumberWheelField({
    super.key,
    required this.controller,
    required this.label,
    this.min = 1,
    this.max = 99,
    this.sheetTitle,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final int min;
  final int max;

  /// Título da folha da roda (se não vier, usa [label]).
  final String? sheetTitle;
  final ValueChanged<int>? onChanged;

  Future<void> _pick(BuildContext context) async {
    final current = (int.tryParse(controller.text) ?? min).clamp(min, max);
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _WheelSheet(
        min: min,
        max: max,
        initial: current,
        title: sheetTitle ?? label,
      ),
    );
    if (selected == null) return;
    controller.text = '$selected';
    onChanged?.call(selected);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      showCursor: false,
      enableInteractiveSelection: false,
      onTap: () => _pick(context),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.arrow_drop_down),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 32,
          minHeight: 32,
        ),
      ),
    );
  }
}

class _WheelSheet extends StatefulWidget {
  const _WheelSheet({
    required this.min,
    required this.max,
    required this.initial,
    required this.title,
  });

  final int min;
  final int max;
  final int initial;
  final String title;

  @override
  State<_WheelSheet> createState() => _WheelSheetState();
}

class _WheelSheetState extends State<_WheelSheet> {
  late final FixedExtentScrollController _scroll;
  late int _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initial;
    _scroll = FixedExtentScrollController(
      initialItem: widget.initial - widget.min,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.title, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    ListWheelScrollView.useDelegate(
                      controller: _scroll,
                      itemExtent: 44,
                      perspective: 0.004,
                      physics: const FixedExtentScrollPhysics(),
                      onSelectedItemChanged: (i) => _value = widget.min + i,
                      childDelegate: ListWheelChildBuilderDelegate(
                        childCount: widget.max - widget.min + 1,
                        builder: (context, i) => Center(
                          child: Text(
                            '${widget.min + i}',
                            style: textTheme.titleLarge,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.pop(context, _value),
                child: const Text('Confirmar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
