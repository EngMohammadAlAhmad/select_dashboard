import 'dart:convert';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/time_and_date_format_helpers.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

class TableDetailsDrawer extends StatelessWidget {
  final TableEntity table;
  final VoidCallback onPrintQR;
  final VoidCallback onAddReservation;
  final VoidCallback onDeleteTable;
  final VoidCallback? onClose;

  const TableDetailsDrawer({
    super.key,
    required this.table,
    required this.onPrintQR,
    required this.onAddReservation,
    required this.onDeleteTable,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 400,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          /*boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10.0,
              offset: const Offset(-2.0, 0.0),
            ),
          ],*/
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          '${"table".tr()} ${table.tableNumber}',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildStatusChip(context),
                            const SizedBox(width: 8),
                            Text(
                              table.sectionId.toString(),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
                      onPressed: onClose ?? () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const .all(24.0),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    // Capacity
                    _buildCapacitySection(context),
                    const SizedBox(height: 32),
                    // QR Code
                    _buildSectionTitle(context, 'qrCode'.tr()),
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        width: MediaQuery.sizeOf(context).width,
                        height: 350.0,
                        padding: const .all(30.0),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.1),
                          borderRadius: AppRadius.overMedium,
                        ),
                        child: Container(
                          padding: const .all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: AppRadius.large,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10.0,
                                offset: const Offset(0.0, 4.0),
                              ),
                            ],
                          ),
                          child: _buildQRCode(180),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onPrintQR,
                        icon: const Icon(Icons.local_print_shop_outlined),
                        label: const Text('Print QR'),
                        style: OutlinedButton.styleFrom(
                          padding: const .symmetric(vertical: 16),
                          backgroundColor: AppColors.secondary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Reservations Timeline
                    if(table.status != 1) _buildSectionTitle(context, 'timeline'.tr()),
                    const SizedBox(height: 16.0),
                    if(table.status != 1) _buildReservationsTimeline(context),

                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ),

            // Bottom Actions
            Container(
              padding: const .all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10.0,
                    offset: const Offset(0.0, -2.0),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onAddReservation,
                      icon: const Icon(Icons.add),
                      label: Text('addReservation'.tr()),
                      style: ElevatedButton.styleFrom(
                        padding: const .symmetric(vertical: 16),
                        backgroundColor: const Color(0xFFFF6B35),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onDeleteTable,
                      icon: const Icon(Icons.delete_outline),
                      label: Text('deleteTable'.tr()),
                      style: OutlinedButton.styleFrom(
                        padding: const .symmetric(vertical: 16),
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: AppColors.secondary,
        letterSpacing: 0.5,
      ),
    );
  }

  Container _buildCapacitySection(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      padding: const .symmetric(horizontal: 25.0, vertical: 15.0),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.1),
        borderRadius: AppRadius.overMedium,
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 5.0,
        children: [
          Text(
            "capacity".tr(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.grey[600],
              letterSpacing: 0.5,
            ),
          ),
          Text(
            '${table.seats} ${'seats'.tr()}',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: AppColors.secondary,
              fontWeight: .bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color statusColor;
    String statusText;

    switch (table.status) {
      case 0: // Occupied
        statusColor = AppColors.primary600;
        statusText = 'occupied'.tr();
        break;
      case 1: // Available
        statusColor = Colors.green;
        statusText = 'available'.tr();
        break;
      case 2: // Reserved
        statusColor = AppColors.secondary600;
        statusText = 'reserved'.tr();
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'unknown'.tr();
    }

    return Container(
      padding: const .symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: AppRadius.medium,
        border: .all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        statusText,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: statusColor,
          fontWeight: .w600,
        ),
      ),
    );
  }

  Widget _buildQRCode(double size) {
    try {
      if (table.qrCode != null && table.qrCode!.isNotEmpty) {
        if (table.qrCode!.startsWith('iVBOR') || table.qrCode!.contains('base64')) {
          Uint8List bytes = base64Decode(table.qrCode!);
          return ClipRRect(
            borderRadius: AppRadius.small,
            child: Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
          );
        } else {
          return QrImageView(
            data: table.qrCode!,
            version: QrVersions.auto,
            size: size,
            backgroundColor: Colors.white,
          );
        }
      }
    } catch (e) {
      // Fallback to generating QR from table number
    }

    return QrImageView(
      data: 'table_${table.tableNumber}',
      version: QrVersions.auto,
      size: size,
      backgroundColor: Colors.white,
    );
  }

  Widget _buildReservationsTimeline(BuildContext context) {
    /*final reservations = [
      {'time': '6:00 PM', 'name': 'Sarah Johnson', 'isPast': true},
      {'time': '7:30 PM', 'name': 'Mike Davis', 'isPast': true},
      {'time': '9:00 PM', 'name': 'Emma Wilson', 'isPast': false},
      {'time': '10:30 PM', 'name': 'James Brown', 'isPast': false},
    ];
    */
    return Column(
      children: [
        // UPCOMING Section
        Container(
          width: double.infinity,
          padding: const .symmetric(vertical: 8.0, horizontal: 12.0),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.1),
            borderRadius: AppRadius.small,
          ),
          child: Text(
            'UPCOMING',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: .w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        _buildReservationItem(
          context,
          formatTimeHelper(table.reservationStartTime),
          formatDateHelper(table.reservationStartTime),
          table.guestName!,
          table.guestCount!,
          false,
        ),
      ],
    );
  }

  Widget _buildReservationItem(
      BuildContext context,
      String time,
      String date,
      String name,
      int guests,
      bool isPast,
      ) {
    return Padding(
      padding: const .only(bottom: 12.0),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: .spaceBetween,
            spacing: 25.0,
            children: [
              Container(
                width: 8.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: isPast
                      ? Colors.grey
                      : AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 8.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 8.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 8.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              spacing: 10.0,
              children: [
                Text(
                  date,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: .w600,
                    color: isPast ? Colors.grey : Colors.black,
                  ),
                ),
                Text(
                  name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isPast ? Colors.grey : Colors.grey[600],
                  ),
                ),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: .w600,
                    color: isPast ? Colors.grey : Colors.black,
                  ),
                ),
                Text(
                  '$guests ${guests == 1 ? 'Guest' : 'Guests'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isPast ? Colors.grey : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}