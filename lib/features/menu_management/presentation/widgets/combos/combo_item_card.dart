import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';

class ComboItemCard extends StatelessWidget {
  final ComboEntity combo;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onAvailabilityChanged;

  const ComboItemCard({
    super.key,
    required this.combo,
    this.onView,
    this.onEdit,
    this.onCopy,
    this.onDelete,
    this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: .all(10.0),
      child: Row(
        children: [
          // Combo Image
          _buildComboImage(context),
          const SizedBox(width: 10.0),
          // Combo Details
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: .start,
              children: [
                _buildComboName(context),
                const SizedBox(height: 4.0),
                _buildComboId(context),
              ],
            ),
          ),
          Expanded(flex: 3, child: _buildBasePrice(context)),
          Expanded(flex: 3, child: _buildStatusToggle(context)),
          _buildActions(context),
        ],
      ),
    );
  }

  Widget _buildComboImage(BuildContext context) {
    return Container(
      width: 45.0,
      height: 45.0,
      decoration: BoxDecoration(
        borderRadius: AppRadius.small,
        color: Colors.grey.shade200,
        image: combo.image != null && combo.image!.isNotEmpty
            ? DecorationImage(
          image: _getImageProvider(combo.image!),
          opacity: combo.isActive ? 1.0 : 0.3,
          fit: BoxFit.cover,
        )
            : null,
      ),
      child: combo.image == null || combo.image!.isEmpty
          ? Icon(
        Icons.restaurant_menu,
        size: 28.0,
        color: Colors.grey.shade400,
      )
          : null,
    );
  }

  ImageProvider _getImageProvider(String imageUrl) {
    // Check if it's a base64 encoded image
    if (imageUrl.startsWith('/9j/') || // JPEG
        imageUrl.startsWith('iVBORw0KGgo') || // PNG
        imageUrl.startsWith('R0lGODlh') || // GIF
        imageUrl.startsWith('data:image')) { // data URI format

      // Handle base64 string
      String base64String = imageUrl;

      // If it's a data URI (e.g., "data:image/jpeg;base64,/9j/..."), extract the base64 part
      if (imageUrl.contains('base64,')) {
        base64String = imageUrl.split('base64,').last;
      }

      try {
        return MemoryImage(base64Decode(base64String));
      } catch (e) {
        debugPrint('Error decoding base64 image: $e');
        return AssetImage('assets/images/logo.png'); // fallback
      }
    }

    // Otherwise, treat as network URL
    return NetworkImage(imageUrl);
  }

  Widget _buildComboName(BuildContext context) {
    final locale = context.locale.languageCode;
    final name = locale == 'ar' ? combo.name_ar : combo.name_en;

    return Text(
      name,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: combo.isActive ? Colors.black : Colors.grey,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildComboId(BuildContext context) {
    final locale = context.locale.languageCode;
    //final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayName = locale == 'en' ? combo.name_ar : combo.name_en;

    return Text(
      displayName,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: combo.isActive
            ? Colors.grey.shade600
            : Colors.grey.shade400,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildBasePrice(BuildContext context) {
    return Text(
      '${combo.price} ${'syp'.tr()}',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: combo.isActive ? Theme.of(context).colorScheme.secondary : Colors.grey,
      ),
    );
  }

  Widget _buildStatusToggle(BuildContext context) {
    return Row(
      children: [
        Transform.scale(
          scale: 0.7,
          child: Switch(
            value: combo.isActive,
            onChanged: onAvailabilityChanged,
            activeThumbColor: Theme.of(context).colorScheme.surface,
            activeTrackColor: Colors.green,
          ),
        ),
        Container(
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            shape: .circle,
            color: combo.isActive
                ? Colors.green
                : Colors.grey.shade400,
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          combo.isActive ? 'active'.tr() : 'inActive'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: combo.isActive ? Colors.green : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      spacing: 8.0,
      children: [
        _buildActionButton(
          iconPath: 'assets/icons/view_small.svg',
          onTap: onView ?? () {},
        ),
        _buildActionButton(
          iconPath: 'assets/icons/edit_small.svg',
          onTap: onEdit ?? () {},
        ),
        _buildActionButton(
          iconPath: 'assets/icons/duplicate_small.svg',
          onTap: () {},
        ),
        _buildActionButton(
          iconPath: 'assets/icons/delete_small.svg',
          onTap: onDelete ?? () {},
          color: Colors.red[400],
        ),
      ],
    );
  }

  Padding _buildActionButton({
    required String iconPath,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Padding(
      padding: const .symmetric(horizontal: 5.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: .circular(6.0),
        child: SvgPicture.asset(iconPath),
      ),
    );
  }
}