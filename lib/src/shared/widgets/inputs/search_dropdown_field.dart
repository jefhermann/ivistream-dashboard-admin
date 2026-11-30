import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:multi_dropdown/multi_dropdown.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';

/// Liste déroulante avec recherche distante (genres, producteurs, personnes…).
class SearchDropdownField extends StatefulWidget {
  const SearchDropdownField({
    super.key,
    required this.label,
    required this.onSelectionChange,
    required this.onSearch,
    this.preSelectedItems,
    this.singleSelect = false,
    this.isRequired = true,
  });

  final String label;
  final ValueChanged<List<String>> onSelectionChange;
  final Future<List<DropdownItem<String>>> Function(String query) onSearch;
  final bool singleSelect;
  final bool isRequired;
  final List<DropdownItem<String>>? preSelectedItems;

  @override
  State<SearchDropdownField> createState() => _SearchDropdownFieldState();
}

class _SearchDropdownFieldState extends State<SearchDropdownField> {
  final MultiSelectController<String> _controller = MultiSelectController<String>();
  Timer? _debounce;
  List<DropdownItem<String>> _selected = [];

  @override
  void initState() {
    super.initState();
    _selected = List.of(widget.preSelectedItems ?? const []);
    unawaited(_loadInitial());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    try {
      final items = await widget.onSearch('');
      if (!mounted) return;
      _setItems(items);
      if (_selected.isNotEmpty) widget.onSelectionChange(_selected.map((e) => e.value).toList());
    } on Object catch (e) {
      debugPrint('SearchDropdownField(${widget.label}) init: $e');
    }
  }

  void _onSearch(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final items = await widget.onSearch(query);
        if (mounted) _setItems(items);
      } on Object catch (e) {
        debugPrint('SearchDropdownField(${widget.label}) search: $e');
      }
    });
  }

  /// Conserve les éléments déjà sélectionnés même s'ils ne sont pas dans les résultats.
  void _setItems(List<DropdownItem<String>> fetched) {
    final selectedValues = _selected.map((e) => e.value).toSet();
    final merged = <String, DropdownItem<String>>{
      for (final item in _selected) item.value: item.copyWith(selected: true),
      for (final item in fetched) item.value: item.copyWith(selected: selectedValues.contains(item.value)),
    };
    _controller.setItems(merged.values.toList());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.outline),
    );
    return MultiDropdown<String>(
      controller: _controller,
      searchEnabled: true,
      singleSelect: widget.singleSelect,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.isRequired
          ? (items) => (items == null || items.isEmpty) ? context.l10n.commonSelectAtLeastOne : null
          : null,
      searchDecoration: SearchFieldDecoration(hintText: context.l10n.commonSearchIn(widget.label.toLowerCase())),
      onSearchChange: _onSearch,
      onSelectionChange: (ids) {
        _selected = _controller.selectedItems;
        widget.onSelectionChange(ids);
      },
      chipDecoration: ChipDecoration(
        backgroundColor: scheme.primary.withValues(alpha: .1),
        labelStyle: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600, fontSize: 12),
        borderRadius: BorderRadius.circular(8),
      ),
      dropdownDecoration: DropdownDecoration(
        backgroundColor: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        maxHeight: 320,
      ),
      fieldDecoration: FieldDecoration(
        labelText: widget.label,
        hintText: widget.label,
        border: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: scheme.primary, width: 1.6)),
        backgroundColor: scheme.surface,
      ),
      items: const [],
    );
  }
}
