import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:mobkit_dashed_border/mobkit_dashed_border.dart';
import 'package:desktop_drop/desktop_drop.dart';

/// A reusable widget for image upload with drag & drop support
///
/// Features:
/// - Click to upload from gallery
/// - Drag & drop support
/// - Image preview with remove option
/// - Automatic base64 encoding
/// - Image validation (type and size)
/// - Customizable UI text
class ImageUploadWidget extends StatefulWidget {
  /// Callback when image is selected and processed
  final ValueChanged<ImageUploadResult> onImageSelected;

  /// Callback when image is removed
  final VoidCallback? onImageRemoved;

  /// Initial base64 image (for edit mode)
  final String? initialImageBase64;

  /// Maximum image dimensions (width & height)
  final int maxImageSize;

  /// Image quality (1-100)
  final int imageQuality;

  /// Height of the upload container
  final double height;

  /// Upload text (default: based on upload type)
  final String? uploadText;

  /// Upload type for localized text ('category', 'item', 'combo')
  final ImageUploadType uploadType;

  /// Show helper tip at bottom
  final bool showTip;

  /// Custom tip text
  final String? customTipText;

  const ImageUploadWidget({
    super.key,
    required this.onImageSelected,
    this.onImageRemoved,
    this.initialImageBase64,
    this.maxImageSize = 1024,
    this.imageQuality = 85,
    this.height = 180.0,
    this.uploadText,
    this.uploadType = ImageUploadType.general,
    this.showTip = true,
    this.customTipText,
  });

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  String? _selectedImageBase64;
  XFile? _selectedImageFile;
  bool _isDragging = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _selectedImageBase64 = widget.initialImageBase64;
  }

  @override
  void didUpdateWidget(ImageUploadWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialImageBase64 != oldWidget.initialImageBase64) {
      setState(() {
        _selectedImageBase64 = widget.initialImageBase64;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: widget.maxImageSize.toDouble(),
        maxHeight: widget.maxImageSize.toDouble(),
        imageQuality: widget.imageQuality,
      );

      if (image != null) {
        await _processImage(image);
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          message: '${'failedPickImage'.tr()} $e',
        );
      }
    }
  }

  Future<void> _processImage(XFile image) async {
    try {
      // Verify it's an image
      final String mimeType = image.mimeType ?? '';
      if (!mimeType.startsWith('image/')) {
        if (mounted) {
          SnackbarService.showError(
            context,
            message: 'pleaseSelectValidImage'.tr(),
          );
        }
        return;
      }

      // Convert image to base64
      final bytes = await image.readAsBytes();
      final base64String = base64Encode(bytes);

      setState(() {
        _selectedImageFile = image;
        _selectedImageBase64 = base64String;
      });

      // Notify parent widget
      widget.onImageSelected(
        ImageUploadResult(
          base64String: base64String,
          file: image,
          fileName: image.name,
          fileSize: bytes.length,
        ),
      );
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
          context,
          message: '${'failedProcessImage'.tr()} $e',
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageFile = null;
      _selectedImageBase64 = null;
    });
    widget.onImageRemoved?.call();
  }

  String _getUploadText() {
    if (widget.uploadText != null) return widget.uploadText!;

    switch (widget.uploadType) {
      case ImageUploadType.category:
        return 'clickToUploadCategoryPhoto'.tr();
      case ImageUploadType.item:
        return 'clickToUploadItemPhoto'.tr();
      case ImageUploadType.combo:
        return 'uploadImage'.tr();
      case ImageUploadType.general:
        return 'uploadImage'.tr();
    }
  }

  String _getLabelText() {
    switch (widget.uploadType) {
      case ImageUploadType.category:
        return 'categoryPhoto'.tr();
      case ImageUploadType.item:
        return 'itemPhoto'.tr();
      case ImageUploadType.combo:
        return 'comboPhoto'.tr();
      case ImageUploadType.general:
        return 'photo'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getLabelText(),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        _buildUploadArea(),
        if (widget.showTip) ...[
          const SizedBox(height: 8),
          _buildTip(),
        ],
      ],
    );
  }

  Widget _buildUploadArea() {
    return DropTarget(
      onDragEntered: (details) {
        setState(() {
          _isDragging = true;
        });
      },
      onDragExited: (details) {
        setState(() {
          _isDragging = false;
        });
      },
      onDragDone: (details) async {
        setState(() {
          _isDragging = false;
        });

        if (details.files.isNotEmpty) {
          final file = details.files.first;
          await _processImage(file);
        }
      },
      child: InkWell(
        onTap: _pickImage,
        borderRadius: AppRadius.medium,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            border: DashedBorder.fromBorderSide(
              dashLength: 10.0,
              side: BorderSide(
                color: _isDragging
                    ? AppColors.secondary
                    : Colors.grey[300]!,
                width: _isDragging ? 3.0 : 2.0,
              ),
            ),
            borderRadius: AppRadius.ordinary,
            color: _isDragging
                ? AppColors.secondary.withValues(alpha: 0.05)
                : Colors.transparent,
          ),
          child: _hasImage()
              ? _buildImagePreview()
              : _buildUploadPlaceholder(),
        ),
      ),
    );
  }

  bool _hasImage() {
    return _selectedImageFile != null ||
        (_selectedImageBase64 != null && _selectedImageBase64!.isNotEmpty);
  }

  Widget _buildImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: AppRadius.medium,
          child: _buildImageWidget(),
        ),
        Positioned(
          top: 8.0,
          right: 8.0,
          child: IconButton(
            onPressed: _removeImage,
            icon: const CircleAvatar(
              backgroundColor: Colors.red,
              child: Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageWidget() {
    if (_selectedImageFile != null) {
      return kIsWeb
          ? Image.network(
        _selectedImageFile!.path,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
      )
          : Image.file(
        File(_selectedImageFile!.path),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
      );
    } else if (_selectedImageBase64 != null) {
      // Display from base64 (for initial image in edit mode)
      return Image.memory(
        base64Decode(_selectedImageBase64!),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildUploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: _isDragging ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SvgPicture.asset(
            'assets/icons/upload.svg',
            colorFilter: _isDragging
                ? ColorFilter.mode(AppColors.secondary, BlendMode.srcIn)
                : null,
          ),
        ),
        const SizedBox(height: 12.0),
        Text(
          _isDragging ? 'dropImageHere'.tr() : _getUploadText(),
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            color: _isDragging
                ? AppColors.secondary
                : AppColors.secondary.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        if (!_isDragging)
          Text(
            'clickOrDragAndDrop'.tr(),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
      ],
    );
  }

  Widget _buildTip() {
    return Row(
      children: [
        const Icon(Icons.lightbulb_outline, size: 16, color: Colors.orange),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            widget.customTipText ?? 'photoTip'.tr(),
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}

/// Result object containing image data
class ImageUploadResult {
  final String base64String;
  final XFile file;
  final String fileName;
  final int fileSize;

  const ImageUploadResult({
    required this.base64String,
    required this.file,
    required this.fileName,
    required this.fileSize,
  });
}

/// Types of image upload for localized text
enum ImageUploadType {
  category,
  item,
  combo,
  general,
}