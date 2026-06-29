import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';

/// Reusable chip-style tag editor (tags, tech stack, keywords, …). Type and
/// press enter/comma to add; tap × to remove. Fully controlled via [onChanged].
class TagsField extends StatefulWidget {
  const TagsField({
    required this.label,
    required this.values,
    required this.onChanged,
    this.hint = 'Type and press enter',
    super.key,
  });

  final String label;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final String hint;

  @override
  State<TagsField> createState() => _TagsFieldState();
}

class _TagsFieldState extends State<TagsField> {
  final _controller = TextEditingController();

  void _add(String raw) {
    final value = raw.trim().replaceAll(',', '');
    if (value.isEmpty || widget.values.contains(value)) {
      _controller.clear();
      return;
    }
    widget.onChanged([...widget.values, value]);
    _controller.clear();
  }

  void _remove(String value) =>
      widget.onChanged(widget.values.where((v) => v != value).toList());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: Spacing.xs),
        if (widget.values.isNotEmpty)
          Wrap(
            spacing: Spacing.xs,
            runSpacing: Spacing.xs,
            children: [
              for (final tag in widget.values)
                Chip(
                  label: Text(tag),
                  onDeleted: () => _remove(tag),
                  shape: RoundedRectangleBorder(
                    borderRadius: Radii.all(Radii.sm),
                  ),
                ),
            ],
          ),
        const SizedBox(height: Spacing.xs),
        TextField(
          controller: _controller,
          decoration: InputDecoration(hintText: widget.hint),
          onSubmitted: _add,
          inputFormatters: [
            TextInputFormatter.withFunction((oldV, newV) {
              if (newV.text.endsWith(',')) {
                _add(newV.text);
                return oldV.copyWith(text: '');
              }
              return newV;
            }),
          ],
        ),
      ],
    );
  }
}
