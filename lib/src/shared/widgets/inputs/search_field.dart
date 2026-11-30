import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';

/// Champ de recherche avec anti-rebond (ne déclenche pas une requête par frappe).
class SearchField extends HookWidget {
  const SearchField({
    super.key,
    required this.onChanged,
    this.initialValue,
    this.hint,
    this.debounce = const Duration(milliseconds: 400),
    this.width,
  });

  final ValueChanged<String> onChanged;
  final String? initialValue;
  final String? hint;
  final Duration debounce;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: initialValue);
    final timer = useRef<Timer?>(null);
    useListenable(controller);
    useEffect(
      () =>
          () => timer.value?.cancel(),
      const [],
    );

    void emit(String value, {bool immediate = false}) {
      timer.value?.cancel();
      if (immediate) {
        onChanged(value.trim());
      } else {
        timer.value = Timer(debounce, () => onChanged(value.trim()));
      }
    }

    final field = TextField(
      controller: controller,
      onChanged: emit,
      onSubmitted: (v) => emit(v, immediate: true),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint ?? context.l10n.commonSearch,
        isDense: true,
        prefixIcon: const Icon(LucideIcons.search, size: 18),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(LucideIcons.x, size: 16),
                onPressed: () {
                  controller.clear();
                  emit('', immediate: true);
                },
              ),
      ),
    );

    return width == null ? field : SizedBox(width: width, child: field);
  }
}
