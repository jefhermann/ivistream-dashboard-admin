import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/shared/extensions/extensions.dart';
import 'package:ivistream_dashboard_admin/src/shared/models/image_upload.dart';

/// Sélecteur d'image (poster, bannière, photo…) intégré à un `Form`.
class ImagePickerField extends StatefulWidget {
  const ImagePickerField({
    super.key,
    required this.label,
    required this.onImageSelected,
    this.initialImageUrl,
    this.validator,
    this.height = 200,
    this.width = double.infinity,
    this.maxWidth = 1600,
  });

  final String label;
  final String? initialImageUrl;
  final double height;
  final double width;
  final double maxWidth;
  final void Function(Uint8List? bytes, String? fileName) onImageSelected;
  final FormFieldValidator<Uint8List?>? validator;

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _bytes;
  bool _removedRemote = false;
  bool _isLoading = false;

  Future<void> _pick(FormFieldState<Uint8List?> field) async {
    setState(() => _isLoading = true);
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: widget.maxWidth);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (ImageUpload.detectType(bytes) == null) return context.showError(context.l10n.commonImageFormat);
      if (bytes.length > ImageUpload.maxBytes) return context.showError(context.l10n.commonImageTooLarge);
      setState(() {
        _bytes = bytes;
        _removedRemote = false;
      });
      field.didChange(bytes);
      widget.onImageSelected(bytes, file.name);
    } on Object {
      if (mounted) context.showError(context.l10n.commonImageLoadFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _remove(FormFieldState<Uint8List?> field) {
    setState(() {
      _bytes = null;
      _removedRemote = true;
    });
    field.didChange(null);
    widget.onImageSelected(null, null);
  }

  bool get _hasRemote => !_removedRemote && (widget.initialImageUrl?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return FormField<Uint8List?>(
      validator: widget.validator,
      builder: (field) {
        final hasImage = _bytes != null || _hasRemote;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.label, style: context.textTheme.labelLarge),
            const SizedBox(height: 8),
            Material(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _isLoading ? null : () => _pick(field),
                child: Container(
                  height: widget.height,
                  width: widget.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: field.hasError ? scheme.error : scheme.outline,
                      width: field.hasError ? 1.6 : 1,
                    ),
                  ),
                  child: _content(context),
                ),
              ),
            ),
            if (hasImage)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _remove(field),
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                  icon: const Icon(LucideIcons.trash2, size: 16),
                  label: Text(context.l10n.commonRemove),
                ),
              ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(field.errorText!, style: TextStyle(color: scheme.error, fontSize: 12)),
              ),
          ],
        );
      },
    );
  }

  Widget _content(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    if (_bytes != null) return Image.memory(_bytes!, fit: BoxFit.cover, width: double.infinity);
    if (_hasRemote) {
      return Image.network(
        widget.initialImageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, _, _) => Center(child: Icon(LucideIcons.imageOff, color: context.colors.onSurfaceVariant)),
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(LucideIcons.imagePlus, color: context.colors.onSurfaceVariant, size: 32),
        const SizedBox(height: 8),
        Text(context.l10n.commonPickImage, style: context.textTheme.bodySmall),
      ],
    );
  }
}
