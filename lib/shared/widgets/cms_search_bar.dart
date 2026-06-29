import 'package:flutter/material.dart';

import '../../core/utils/debouncer.dart';
import '../../design_system/tokens/radii.dart';

/// Debounced search field shared by every CMS section. Emits [onChanged] after
/// the user stops typing to avoid hammering the database.
class CmsSearchBar extends StatefulWidget {
  const CmsSearchBar({
    required this.onChanged,
    this.hint = 'Search…',
    super.key,
  });

  final ValueChanged<String> onChanged;
  final String hint;

  @override
  State<CmsSearchBar> createState() => _CmsSearchBarState();
}

class _CmsSearchBarState extends State<CmsSearchBar> {
  final _debouncer = Debouncer();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                  setState(() {});
                },
              ),
        border: OutlineInputBorder(borderRadius: Radii.all(Radii.pill)),
      ),
      onChanged: (value) {
        setState(() {});
        _debouncer.run(() => widget.onChanged(value));
      },
    );
  }
}
