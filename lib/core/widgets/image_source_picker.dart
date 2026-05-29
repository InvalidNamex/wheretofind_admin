import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wheretofind/core/localization/app_locale.dart';
import 'package:wheretofind/core/services/storage_service.dart';

/// A reusable widget that lets the user either pick an image from the device
/// (uploading it to Supabase Storage) or paste an external URL.
///
/// Returns the final image URL string via [onImageSelected].
class ImageSourcePicker extends StatefulWidget {
  final String bucket;
  final String? currentImageUrl;
  final ValueChanged<String?> onImageSelected;

  const ImageSourcePicker({
    super.key,
    required this.bucket,
    this.currentImageUrl,
    required this.onImageSelected,
  });

  @override
  State<ImageSourcePicker> createState() => _ImageSourcePickerState();
}

class _ImageSourcePickerState extends State<ImageSourcePicker> {
  final _urlController = TextEditingController();
  final _storageService = StorageService();
  String? _previewUrl;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _previewUrl = widget.currentImageUrl;
    if (widget.currentImageUrl != null) {
      _urlController.text = widget.currentImageUrl!;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await picked.readAsBytes();
      final url = await _storageService.uploadImage(
        bucket: widget.bucket,
        fileName: picked.name,
        bytes: Uint8List.fromList(bytes),
        mimeType: picked.mimeType,
      );
      setState(() {
        _previewUrl = url;
        _urlController.text = url;
        _uploading = false;
      });
      widget.onImageSelected(url);
    } catch (e) {
      setState(() => _uploading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  void _onUrlSubmitted(String url) {
    setState(() => _previewUrl = url.isNotEmpty ? url : null);
    widget.onImageSelected(url.isNotEmpty ? url : null);
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Preview
        if (_previewUrl != null && _previewUrl!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: _previewUrl!,
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => Container(
                      height: 150,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.broken_image, size: 48),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _previewUrl = null;
                        _urlController.clear();
                      });
                      widget.onImageSelected(null);
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Upload button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _uploading ? null : _pickImage,
            icon: _uploading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload),
            label: Text(AppLocale.tr('upload_image', locale)),
          ),
        ),
        const SizedBox(height: 8),

        // Or paste URL
        TextField(
          controller: _urlController,
          decoration: InputDecoration(
            labelText: AppLocale.tr('paste_url', locale),
            prefixIcon: const Icon(Icons.link),
          ),
          onChanged: _onUrlSubmitted,
        ),
      ],
    );
  }
}
