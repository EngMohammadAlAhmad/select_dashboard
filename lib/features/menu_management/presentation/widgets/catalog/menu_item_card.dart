import 'dart:convert';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class MenuItemCard extends StatefulWidget {
  final String title;
  final String description;
  final String price;
  final String? imageUrl;
  final bool isAvailable;
  final bool isPopular;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onAvailabilityChanged;

  final int crossAxiCount;
  final double width;

  const MenuItemCard({
    super.key,
    required this.title,
    required this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
    this.isPopular = false,
    this.onEdit,
    this.onCopy,
    this.onDelete,
    this.onAvailabilityChanged,
    required this.crossAxiCount,
    required this.width,
  });

  @override
  State<MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends State<MenuItemCard> {
  bool _isHovered = false;

  double _itemHeight() {
    if (widget.width < 600.0) {
      if (widget.crossAxiCount == 1) return 150.0;
    }
    if (widget.width < 900.0) {
      if (widget.crossAxiCount == 1) return 180.0;
      if (widget.crossAxiCount == 3) return 110.0;
      return 160.0;
    }
    return 200.0;
  }

  bool get _hasValidImage =>
      widget.imageUrl != null && widget.imageUrl!.trim().isNotEmpty;

  bool _isBase64Image(String imageString) {
    // Check if it's a base64 string (common patterns)
    return imageString.startsWith('iVBORw0KGgo') || // PNG
        imageString.startsWith('/9j/') || // JPEG
        imageString.startsWith('R0lGODlh') || // GIF
        imageString.startsWith('data:image'); // Data URI
  }

  Widget _buildImage() {
    if (!_hasValidImage) return _buildDefaultImage();

    final imageString = widget.imageUrl!.trim();

    // Handle base64 images
    if (_isBase64Image(imageString)) {
      try {
        String base64String = imageString;

        // Remove data URI prefix if present (e.g., "data:image/png;base64,")
        if (base64String.contains(',')) {
          base64String = base64String.split(',').last;
        }

        // Decode base64 to bytes
        Uint8List imageBytes = base64Decode(base64String);

        return Image.memory(
          imageBytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Error loading base64 image: $error');
            return _buildDefaultImage();
          },
        );
      } catch (e) {
        debugPrint('Error decoding base64 image: $e');
        return _buildDefaultImage();
      }
    }

    // Handle network URLs
    return Image.network(
      imageString,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Error loading network image: $error');
        return _buildDefaultImage();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.overMedium,
          color: Theme.of(context).colorScheme.surface,
          boxShadow: _isHovered
              ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10.0,
              offset: const Offset(0.0, 4.0),
            ),
          ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: _itemHeight(),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16.0),
                      topRight: Radius.circular(16.0),
                    ),
                    color: Colors.grey.withValues(alpha: 0.15),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16.0),
                      topRight: Radius.circular(16.0),
                    ),
                    child: _buildImage(),
                  ),
                ),

                if (!widget.isAvailable)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16.0),
                          topRight: Radius.circular(16.0),
                        ),
                        color: Colors.black.withValues(alpha: 0.6),
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          decoration: BoxDecoration(
                            borderRadius: AppRadius.upMedium,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'unavailable'.tr(),
                            style: AppTextStyles.bodyMedium(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                if (widget.isPopular)
                  Positioned(
                    top: 8.0,
                    left: 8.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: AppRadius.large,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.white, size: 14),
                          const SizedBox(width: 4.0),
                          Text(
                            'popular'.tr(),
                            style: AppTextStyles.bodySmall(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_isHovered)
                  Positioned(
                    top: 10.0,
                    right: 10.0,
                    child: Row(
                      spacing: 5.0,
                      children: [
                        _ActionButton(
                            icon: 'assets/icons/edit_button_small.svg',
                            onTap: widget.onEdit),
                        _ActionButton(
                            icon: 'assets/icons/copy_button_small.svg',
                            onTap: widget.onCopy),
                        _ActionButton(
                            icon: 'assets/icons/delete_button_small.svg',
                            onTap: widget.onDelete),
                      ],
                    ),
                  ),
              ],
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: AppTextStyles.heading4(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    Expanded(
                      child: Text(
                        widget.description,
                        style: AppTextStyles.bodyMedium(context).copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    Text(
                      '\$${widget.price}',
                      style: AppTextStyles.statNumber(context).copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Divider(indent: 15.0, endIndent: 15.0),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'available'.tr(),
                            style: AppTextStyles.bodyMedium(context)
                                .copyWith(color: Colors.black87),
                          ),
                          Transform.scale(
                            scale: 0.8,
                            child: Switch(
                              value: widget.isAvailable,
                              onChanged: widget.onAvailabilityChanged,
                              activeThumbColor:
                              Theme.of(context).colorScheme.surface,
                              activeTrackColor:
                              Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultImage() {
    return Center(
      child: SvgPicture.asset(
        'assets/images/brand2.svg',
        width: 60.0,
        height: 60.0,
        colorFilter: ColorFilter.mode(
          Colors.grey.withValues(alpha: 0.6),
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon;
  final VoidCallback? onTap;

  const _ActionButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SvgPicture.asset(icon),
    );
  }
}