import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/time_and_date_format_helpers.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

class TableCard extends StatefulWidget {
  final TableEntity table;
  final int crossAxisCount;
  final ValueChanged<bool>? onActiveChanged;
  final VoidCallback? onTap;
  final VoidCallback? onAssignTable;

  const TableCard({
    super.key,
    required this.table,
    required this.crossAxisCount,
    this.onActiveChanged,
    this.onTap,
    this.onAssignTable,
  });

  @override
  State<TableCard> createState() => _TableCardState();
}

class _TableCardState extends State<TableCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = widget.table.isActive!;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: AppRadius.extraLarge,
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? (isActive
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.15))
                    : Colors.black.withValues(alpha: 0.08),
                blurRadius: _isHovered ? 16.0 : 8.0,
                offset: Offset(0, _isHovered ? 8.0 : 4.0),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              borderRadius: AppRadius.extraLarge,
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              gradient: widget.table.status == 0
                  ? LinearGradient(colors: [AppColors.primary400, AppColors.primary600])
                  : widget.table.status == 2
                  ? LinearGradient(colors: [AppColors.secondary400, AppColors.secondary600])
                  : null,
            ),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.table.tableNumber,
                        style: Theme.of(context).textTheme.displayMedium!.copyWith(
                          color: widget.table.status == 1 ? Colors.black : Colors.white,
                          fontSize: widget.table.status == 1 ? 48.0 : null,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ),
                    widget.table.status == 1 ?
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.extraLarge2,
                        color: Colors.green.withValues(alpha: 0.1),
                      ),
                      child: Text(
                        'available'.tr(),
                        style: Theme.of(context).textTheme.bodySmall!.copyWith
                          (color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ) : SvgPicture.asset(
                      widget.table.status == 0
                        ? 'assets/icons/occupied_icon.svg'
                        : 'assets/icons/reserved_icon.svg',
                    ),
                  ],
                ),
                if(widget.table.status != 1)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsetsDirectional.only(start: 10.0),
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(5.0, 10.0, 5.0, 5.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.2),
                        borderRadius: AppRadius.overMedium,
                        border: Border.all(width: 0.5, color: Colors.white38),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: .start,
                          mainAxisAlignment: .center,
                          children: [
                            Text(
                              '${widget.table.guestCount} ${widget.table.guestCount == 1 ? 'Guest' : 'Guests' }',
                              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              widget.table.guestName!,
                              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              formatTimeHelper(widget.table.reservationStartTime),
                              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Text(
                  '${widget.table.seats} ${'seats'.tr()}',
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: widget.table.status == 1 ? Colors.black : Colors.white,
                    fontSize: widget.table.status == 1 ? 28.0 : null,
                  ),
                ),
                /*if(widget.table.status == 1)
                  ElevatedButton(
                    onPressed: widget.onAssignTable,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(250.0, 50.0),
                      backgroundColor: const Color(0xFFF3F4F6),
                      foregroundColor: Colors.black,
                    ),
                    child: Text(
                      'assignTable'.tr(),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),*/
              ],
            ),
          ),
        ),
      ),
    );
  }


}