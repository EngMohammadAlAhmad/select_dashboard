import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/themes/app_button_styles.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/tables/data/models/table_model.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/table/table_bloc.dart';

class TableDialog extends StatefulWidget {
  final int restaurantId;
  final int? currentSectionId; // Current selected section in parent screen
  final int? currentStatus; // Current selected status in parent screen

  const TableDialog({
    super.key,
    required this.restaurantId,
    this.currentSectionId,
    this.currentStatus,
  });

  @override
  State<TableDialog> createState() => _TableDialogState();
}

class _TableDialogState extends State<TableDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _tableNumberController;
  bool _isActive = true;
  int? _selectedSectionId;
  int? _selectedSeats;
  bool _isSubmitting = false;
  int? restaurantId;

  final List<int> _seatsOptions = [2, 4, 6, 8];
  String _addType = 'singleTable'.tr();
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _tableNumberController = TextEditingController();
  }

  @override
  void dispose() {
    _tableNumberController.dispose();
    super.dispose();
  }

  void _handleAdd() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedSectionId == null) {
        _showOverlayMessage('plsSelectSection'.tr(), Colors.grey);
        return;
      }

      if (_selectedSeats == null) {
        _showOverlayMessage('plsSelectCapacity'.tr(), Colors.grey);
        return;
      }

      setState(() {
        _isSubmitting = true;
      });

      if (_addType == 'singleTable'.tr()) {
        // Add single table
        final newTable = TableModel(
          id: 0,
          restaurantId: widget.restaurantId,
          sectionId: _selectedSectionId!,
          tableNumber: _tableNumberController.text.trim(),
          isActive: _isActive,
          seats: _selectedSeats!,
          qrCode: '',
        );

        context.read<TablesBloc>().add(
          AddTableEvent(
            tableEntity: newTable,
            sectionId: widget.currentSectionId, // Current screen filter, NOT the table's section
            status: widget.currentStatus,
          ),
        );
      } else {
        // Add multiple tables
        final baseTableNumber = _tableNumberController.text.trim();

        for (int i = 0; i < _quantity; i++) {
          final newTable = TableModel(
            id: 0,
            restaurantId: widget.restaurantId,
            sectionId: _selectedSectionId!, // Table's actual section
            tableNumber: baseTableNumber.isNotEmpty
                ? '$baseTableNumber-${i + 1}'
                : 'T-${i + 1}',
            isActive: _isActive,
            seats: _selectedSeats!,
            qrCode: '',
          );

          context.read<TablesBloc>().add(
            AddTableEvent(
              tableEntity: newTable,
              sectionId: widget.currentSectionId, // Screen's current filter
              status: widget.currentStatus, // Screen's current status filter
            ),
          );

          // Small delay between requests to avoid overwhelming the server
          if (i < _quantity - 1) {
            await Future.delayed(const Duration(milliseconds: 200));
          }
        }
      }

      // Listen for the result
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  void _showOverlayMessage(String message, Color color) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 50.0,
        left: 0.0,
        right: 0.0,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: 200.0,
              child: Container(
                padding: const .symmetric(horizontal: 10.0, vertical: 5.0),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: AppRadius.medium,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10.0,
                      offset: const Offset(0.0, 4.0),
                    ),
                  ],
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: .w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 1), () {
      overlayEntry.remove();
    });
  }

  void _incrementQuantity() {
    if (_quantity < 20) {
      setState(() {
        _quantity++;
      });
    }
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TablesBloc, BaseState<TablesResultEntity>>(
      listener: (context, state) {
        if (_isSubmitting) {
          // Success is detected when we get a successful refresh (not loading, not error)
          if (state.isSuccess && !state.isLoading) {
            Navigator.of(context).pop();
            // Show success message in parent context after dialog closes
            Future.microtask(() {
              SnackbarService.showSuccess(context, message: 'successAddTable'.tr());
            });
          } else if (state.isError) {
            setState(() {
              _isSubmitting = false;
            });
            // Show error using overlay
            final overlay = Overlay.of(context);
            final overlayEntry = OverlayEntry(
              builder: (context) => Positioned(
                top: 50.0,
                left: 20.0,
                right: 20.0,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const .all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: AppRadius.medium,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10.0,
                          offset: const Offset(0.0, 4.0),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Text(
                            state.errorMessage,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            overlay.insert(overlayEntry);
            Future.delayed(const Duration(seconds: 3), () {
              overlayEntry.remove();
            });
          }
        }
      },
      child: PopScope(
        canPop: !_isSubmitting,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.overMedium,
          ),
          child: Container(
            width: 450.0,
            constraints: const BoxConstraints(maxHeight: 600),
            child: Column(
              mainAxisSize: .min,
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const .all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          _buildSectionSelector(context),
                          const SizedBox(height: 24),
                          _buildAddTypeSelector(context),
                          const SizedBox(height: 24),
                          _buildTableNumberField(context),
                          if (_addType == 'multipleTables'.tr()) ...[
                            const SizedBox(height: 24),
                            _buildQuantitySelector(context),
                          ],
                          const SizedBox(height: 24),
                          _buildCapacitySelector(context),
                          const SizedBox(height: 24),
                          _buildActiveSwitch(context),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildFooter(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const .all(20.0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'addNewTables'.tr(),
              style: AppTextStyles.heading2(context).copyWith(color: AppColors.secondary, fontWeight: .bold),
            ),
          ),
          if (!_isSubmitting)
            CircleAvatar(
              backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
              child: IconButton(
                icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
                onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionSelector(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'selectSection'.tr(),
          style: AppTextStyles.bodyMedium(context).copyWith(
              fontWeight: .w600,
              color: AppColors.secondary400
          ),
        ),
        const SizedBox(height: 12),
        BlocBuilder<SectionsBloc, BaseState<List<SectionEntity>>>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(
                child: Padding(
                  padding: .all(16.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (state.isError || state.data == null || state.data!.isEmpty) {
              return GeneralErrorWidget(
                message: 'addTableHint'.tr(),
              );
            }

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: state.data!.map((section) {
                final isSelected = _selectedSectionId == section.id;
                return InkWell(
                  onTap: _isSubmitting
                      ? null
                      : () {
                    setState(() {
                      _selectedSectionId = section.id;
                    });
                  },
                  borderRadius: AppRadius.medium,
                  child: Container(
                    padding: const .symmetric(
                      horizontal: 25.0,
                      vertical: 10.0,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).brightness == Brightness.dark
                          ? AppColors.secondary.withValues(alpha: 0.1)
                          : AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: AppRadius.medium,
                    ),
                    child: Text(
                      section.nameEn,
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: isSelected ? Colors.white : AppColors.secondary,
                        fontWeight:
                        isSelected ? .w600 : .normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTableNumberField(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          _addType == 'multipleTables'.tr()
              ? 'startingNumberAutoIncrement'.tr()
              : 'tableNumber'.tr(),
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: .w600,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _tableNumberController,
          enabled: !_isSubmitting,
          decoration: InputDecoration(
            hintText: 'tableNameHint'.tr(),
            fillColor: const Color(0xFFEEEFF0),
            filled: true,
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.overMedium,
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.overMedium,
              borderSide: BorderSide.none,
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.overMedium,
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.overMedium,
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppRadius.overMedium,
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.0,
              ),
            ),
          ),
          keyboardType: TextInputType.text,
          validator: (value) {
            if (_addType == 'singleTable'.tr() &&
                (value == null || value.trim().isEmpty)) {
              return 'tableNumberValidation'.tr();
            }
            return null;
          },
        ),      ],
    );
  }

  Widget _buildAddTypeSelector(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'addType'.tr(),
          style: AppTextStyles.bodyMedium(context).copyWith(
            fontWeight: .w600,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const .all(5.0),
          margin: const .symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            borderRadius: AppRadius.overMedium,
            color: AppColors.secondary.withValues(alpha: 0.1),
          ),
          clipBehavior: Clip.none,
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _isSubmitting
                      ? null
                      : () {
                    setState(() {
                      _addType = 'singleTable'.tr();
                      _quantity = 1;
                    });
                  },
                  borderRadius: AppRadius.medium,
                  child: Container(
                    padding: const .symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: _addType == 'Single Table'
                          ? AppColors.surfaceLight : null,
                      borderRadius: AppRadius.overMedium,
                    ),
                    child: Center(
                      child: Text(
                        'singleTable'.tr(),
                        style: AppTextStyles.bodyMedium(context).copyWith(
                          fontWeight: _addType == 'singleTable'.tr()
                              ? .w600
                              : .normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: _isSubmitting
                      ? null
                      : () {
                    setState(() {
                      _addType = 'multipleTables'.tr();
                    });
                  },
                  borderRadius: AppRadius.medium,
                  child: Container(
                    padding: const .symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: _addType == 'multipleTables.tr()'
                          ? AppColors.surfaceLight : null,
                      borderRadius: AppRadius.overMedium,
                    ),
                    child: Center(
                      child: Text(
                        'multipleTables'.tr(),
                        style: AppTextStyles.bodyMedium(context).copyWith(
                          fontWeight: _addType == 'multipleTables'.tr()
                              ? .w600
                              : .normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'quantity'.tr(),
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: .w600,
          ),
        ),
        const SizedBox(height: 12.0),
        Container(
          padding: const .symmetric(horizontal: 16.0, vertical: 12.0),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1E293B)
                : const Color(0xFFF8FAFC),
            borderRadius: AppRadius.medium,
            border: .all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: _isSubmitting ? null : _decrementQuantity,
                icon: const Icon(Icons.remove),
                style: IconButton.styleFrom(
                  backgroundColor:
                  Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE8E8F0),
                  shape: const CircleBorder(),
                  padding: const .all(8),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      _quantity.toString(),
                      style: AppTextStyles.heading1(context).copyWith(
                        fontSize: 32,
                        fontWeight: .bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'tablesToAdd'.tr(),
                      style: AppTextStyles.textSecondary(context),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _isSubmitting ? null : _incrementQuantity,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5722),
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  padding: const .all(8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCapacitySelector(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'capacity_explained'.tr(),
          style: AppTextStyles.bodyMedium(context).copyWith(
            fontWeight: .w600,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10.0,
          children: _seatsOptions.map((seats) {
            final isSelected = _selectedSeats == seats;
            return Expanded(
              child: InkWell(
                onTap: _isSubmitting
                    ? null
                    : () {
                  setState(() {
                    _selectedSeats = seats;
                  });
                },
                borderRadius: AppRadius.medium,
                child: Container(
                  padding: const .symmetric(vertical: 10.0),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.secondary
                        : AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Center(
                    child: Text(
                      seats.toString(),
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: isSelected ? Colors.white : AppColors.secondary,
                        fontWeight: .bold,
                      ),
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

  Widget _buildActiveSwitch(BuildContext context) {
    return Container(
      padding: const .all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFFF8FAFC),
        borderRadius: AppRadius.medium,
        border: .all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isActive ? Icons.check_circle : Icons.cancel,
            color: _isActive ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  'tableStatus'.tr(),
                  style: AppTextStyles.bodyLarge(context),
                ),
                const SizedBox(height: 4),
                Text(
                  _isActive ? 'active'.tr() : 'inActive'.tr(),
                  style: AppTextStyles.textSecondary(context),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: _isActive,
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                setState(() => _isActive = value);
              },
              activeThumbColor: Theme.of(context).colorScheme.surface,
              activeTrackColor: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return BlocBuilder<SectionsBloc, BaseState<List<SectionEntity>>>(
      builder: (context, state) {
        final hasNoSections = state.data == null || state.data!.isEmpty;

        return Container(
          padding: const .all(20),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE2E8F0),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: .end,
            children: [
              if (!_isSubmitting)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'cancel'.tr(),
                    style: AppTextStyles.bodyMedium(context),
                  ),
                ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: (_isSubmitting || hasNoSections) ? null : _handleAdd,
                style: AppButtonStyles.primary(context).copyWith(
                  backgroundColor: WidgetStateProperty.all(
                    hasNoSections ? Colors.grey : AppColors.primary500,
                  ),
                ),
                child: _isSubmitting ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ) : Text(
                  'addTable'.tr(),
                  style: AppTextStyles.bodyMedium(context).copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}