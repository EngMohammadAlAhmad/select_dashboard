import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/core/widgets/custom_text_field_with_star.dart';

class AddReservationDrawer extends StatefulWidget {
  final TableEntity table;
  final int restaurantId;
  final int sectionId;
  final int status;
  final Function(AddReservationParams params) onSubmit;
  final VoidCallback? onClose;

  const AddReservationDrawer({
    super.key,
    required this.table,
    required this.restaurantId,
    required this.sectionId,
    required this.status,
    required this.onSubmit,
    this.onClose,
  });

  @override
  State<AddReservationDrawer> createState() => _AddReservationDrawerState();
}

class _AddReservationDrawerState extends State<AddReservationDrawer> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;
  int _partySize = 1;

  List<TimeOfDay> get _timeSlots {
    final List<TimeOfDay> slots = [];
    for (int hour = 12; hour <= 23; hour++) {
      slots.add(TimeOfDay(hour: hour, minute: 0));
      slots.add(TimeOfDay(hour: hour, minute: 30));
    }
    slots.add(TimeOfDay(hour: 0, minute: 0));
    return slots;
  }

  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('h:mm a').format(dateTime);
  }

  String _formatDate(DateTime date) {
    return DateFormat('EEEE, MMM d, y').format(date);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.secondary,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _selectTimeSlot(TimeOfDay time) {
    setState(() {
      _selectedTime = time;
    });
  }

  void _incrementPartySize() {
    setState(() {
      if (_partySize < 20) _partySize++;
    });
  }

  void _decrementPartySize() {
    setState(() {
      if (_partySize > 1) _partySize--;
    });
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate() && _selectedTime != null) {
      final DateTime reservationDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final params = AddReservationParams(
        tableId: widget.table.id!,
        reservationStartTime: reservationDateTime.toIso8601String(),
        guestName: _guestNameController.text.trim(),
        guestMobile: _phoneController.text.trim(),
        reservationNote: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        guestCount: _partySize,
        restaurantId: widget.restaurantId,
        sectionId: widget.sectionId,
        status: widget.status,
      );

      widget.onSubmit(params);
    } else if (_selectedTime == null) {
      SnackbarService.showWarning(context, message: 'selectTimeMsg'.tr());
    }
  }

  @override
  void dispose() {
    _guestNameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 400.0,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Column(
          children: [
            Padding(
              padding: const .all(10.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          '${"table".tr()} ${widget.table.tableNumber}',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Row(
                          children: [
                            _buildStatusChip(context),
                            const SizedBox(width: 8.0),
                            Text(
                              widget.table.sectionId.toString(),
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
                      onPressed: widget.onClose ?? () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const .all(24.0),
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 5.0,
                    children: [
                      _buildCapacitySection(context),
                      _buildSectionTitle('dateAndTime'.tr()),
                      Text(
                        'date'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      _buildDateSelector(),
                      const SizedBox(height: 16.0),
                      _buildTimeSlots(),
                      const SizedBox(height: 8.0),
                      _buildSectionTitle('guestDetails'.tr()),

                      CustomTextFieldWithStar(
                        label: 'guestName'.tr(),
                        hint: 'nameHint'.tr(),
                        controller: _guestNameController,
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'fieldRequired'.tr();
                          }
                          return null;
                        },
                        labelColor: Colors.grey,
                        starColor: Colors.grey,
                      ),

                      const SizedBox(height: 16.0),

                      CustomTextFieldWithStar(
                        label: 'phoneNumber'.tr(),
                        hint: '+963 9XX XXX XXX',
                        controller: _phoneController,
                        isRequired: true,
                        keyboardType: .phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (value) {
                          final phone = value?.trim() ?? '';
                          if (phone.isEmpty) {
                            return 'fieldRequired'.tr();
                          }
                          if (phone.length != 10) {
                            return 'phoneMustBe10Digits'.tr();
                          }
                          if (!phone.startsWith('09')) {
                            return 'phoneMustStartWith09'.tr();
                          }
                          return null;
                        },
                        labelColor: Colors.grey,
                        starColor: Colors.grey,
                      ),

                      const SizedBox(height: 16.0),
                      _buildPartySizeSelector(),

                      const SizedBox(height: 8.0),

                      _buildSectionTitle('additionalInfo'.tr()),

                      CustomTextFieldWithStar(
                        label: 'notes'.tr(),
                        hint: 'notesHint'.tr(),
                        controller: _notesController,
                        isRequired: false,
                        maxLines: 3,
                        textDirection: .ltr,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Container(
              padding: const .all(24.0),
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
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const .symmetric(vertical: 16.0),
                    backgroundColor: const Color(0xFFFF6B35),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.medium,
                    ),
                  ),
                  child: Text(
                    'confirmReservation'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Colors.grey[600],
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: _selectDate,
      borderRadius: AppRadius.medium,
      child: Container(
        padding: const .symmetric(horizontal: 16.0, vertical: 14.0),
        decoration: BoxDecoration(
          border: .all(color: Colors.grey[300]!),
          borderRadius: AppRadius.medium,
          color: Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, color: AppColors.secondary, size: 20.0),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _formatDate(_selectedDate),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: .bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlots() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'availableTimes'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12.0),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _timeSlots.map((time) {
            final isSelected = _selectedTime != null &&
                _selectedTime!.hour == time.hour &&
                _selectedTime!.minute == time.minute;

            return InkWell(
              onTap: () => _selectTimeSlot(time),
              borderRadius: AppRadius.small,
              child: Container(
                width: 90.0,
                padding: const .symmetric(horizontal: 10.0, vertical: 5.0),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.secondary
                      : Colors.white,
                  borderRadius: AppRadius.small,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.secondary
                        : Colors.grey[300]!,
                  ),
                ),
                child: Center(
                  child: Text(
                    _formatTime(time),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isSelected
                          ? Colors.white
                          : Colors.black,
                      fontWeight: .w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPartySizeSelector() {
    final maxSeats = widget.table.seats ?? 1;

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'partySize'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            border: .all(color: Colors.grey[300]!),
            borderRadius: AppRadius.medium,
            color: Colors.transparent,
          ),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              IconButton(
                onPressed: _partySize > 1 ? _decrementPartySize : null,
                icon: const Icon(Icons.remove),
                color: _partySize > 1 ? AppColors.secondary : Colors.grey,
              ),
              Text(
                '$_partySize ${"guests".tr()}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                // Use dynamic maxSeats here
                onPressed: _partySize < maxSeats ? _incrementPartySize : null,
                icon: const Icon(Icons.add),
                color: _partySize < maxSeats ? AppColors.secondary : Colors.grey,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color statusColor;
    String statusText;

    switch (widget.table.status) {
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
      padding: const .symmetric(horizontal: 12.0, vertical: 4.0),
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
            '${widget.table.seats} ${'seats'.tr()}',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: AppColors.secondary,
              fontWeight: .bold,
            ),
          ),
        ],
      ),
    );
  }
}