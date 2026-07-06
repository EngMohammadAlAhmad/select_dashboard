import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';
import 'package:select_dashboard/core/utils/base_state.dart';

class FloorSectionsDialog extends StatefulWidget {
  final List<SectionEntity> sections;
  final int restaurantId;

  const FloorSectionsDialog({
    super.key,
    required this.sections,
    required this.restaurantId,
  });

  @override
  State<FloorSectionsDialog> createState() => _FloorSectionsDialogState();
}

class _FloorSectionsDialogState extends State<FloorSectionsDialog> {
  late List<SectionEntity> _sections;
  final List<SectionEntity> _pendingSections = [];
  final TextEditingController _controllerEn = TextEditingController();
  final TextEditingController _controllerAr = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _sections = List.from(widget.sections);
  }

  @override
  void dispose() {
    _controllerEn.dispose();
    _controllerAr.dispose();
    super.dispose();
  }

  bool get isArabic => context.locale.languageCode == 'ar';

  void _showSuccessMessage(String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50.0,
        left: MediaQuery.of(context).size.width * 0.5 - 150.0,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 300.0,
            padding: const .symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: AppRadius.medium,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10.0,
                  offset: const Offset(0.0, 4.0),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    message,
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
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  void _handleAddSection() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nameEn = _controllerEn.text.trim();
    final nameAr = _controllerAr.text.trim();

    final newSection = SectionEntity(
      restaurantId: widget.restaurantId,
      nameEn: nameEn,
      nameAr: nameAr,
      descriptionEn: '',
      descriptionAr: '',
    );

    setState(() {
      _pendingSections.add(newSection);
      _sections.add(newSection);
      _controllerEn.clear();
      _controllerAr.clear();
    });

    _showSuccessMessage('tempSuccess'.tr());
  }

  Future<void> _handleSaveChanges() async {
    if (_pendingSections.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Save all pending sections one by one
    for (int i = 0; i < _pendingSections.length; i++) {
      context.read<SectionsBloc>().add(
        AddSectionEvent(sectionEntity: _pendingSections[i]),
      );

      // Wait for the result
      await _waitForBlocResult();
    }
  }

  Future<void> _waitForBlocResult() async {
    await for (final state in context.read<SectionsBloc>().stream) {
      if (state.isSuccess) {
        return;
      } else if (state.isError) {
        setState(() {
          _isSaving = false;
        });
        SnackbarService.showError(context, message: state.errorMessage);
        return;
      }
    }
  }

  void _handleRemovePendingSection(SectionEntity section) {
    setState(() {
      _pendingSections.remove(section);
      _sections.remove(section);
    });
    _showSuccessMessage('selectionRemoved'.tr());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SectionsBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (_isSaving && state.isSuccess && state.data != null) {
          setState(() {
            _sections = List.from(state.data!);
            _pendingSections.clear();
            _isSaving = false;
          });
          SnackbarService.showSuccess(context, message: state.message!);
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.extraLarge3,
        ),
        insetPadding: const .all(24.0),
        child: Container(
          width: 420.0,
          padding: const .all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.extraLarge3,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: .min,
              children: [
                _buildHeader(context),
                const SizedBox(height: 20),
                _buildSectionList(),
                const SizedBox(height: 20),
                _buildAddSection(),
                const SizedBox(height: 24),
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                'floorSections'.tr(),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'customizeYourRests'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
          child: IconButton(
            icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionList() {
    if (_sections.isEmpty) {
      return  Padding(
        padding: const .symmetric(vertical: 20),
        child: Text(
          'noSections'.tr(),
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: _sections.map((section) {
        final name = isArabic ? section.nameAr : section.nameEn;
        final isPending = _pendingSections.contains(section);

        return Padding(
          padding: const .only(bottom: 12.0),
          child: Container(
            padding: const .symmetric(horizontal: 10.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: isPending
                  ? Colors.grey.withValues(alpha: 0.1)
                  : const Color(0xFFF2F1F7),
              borderRadius: AppRadius.upMedium,
              border: isPending
                  ? .all(color: Colors.grey, width: 1.5)
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  isPending ? Icons.pending : Icons.drag_indicator,
                  color: isPending ? Colors.grey : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: .w500,
                          color: isPending ? Colors.grey[700] : Colors.black,
                        ),
                      ),
                      if (isPending)
                        Text(
                          'pendingSave'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!isPending) ...[
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      hoverColor: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius: AppRadius.tine,
                      child: SvgPicture.asset(
                        'assets/icons/edit_button.svg',
                      ),
                    ),
                  ),
                ],
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _isSaving
                        ? null
                        : () {
                      if (isPending) {
                        _handleRemovePendingSection(section);
                      } else {
                        // Handle delete for saved sections
                      }
                    },
                    hoverColor: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: AppRadius.tine,
                    child: SvgPicture.asset(
                      'assets/icons/delete_button.svg',
                      colorFilter: isPending ? const ColorFilter.mode(
                        Colors.grey,
                        BlendMode.srcIn,
                      ) : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAddSection() {
    return Form(
      key: _formKey,
      child: Container(
        padding: const .all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8FB),
          borderRadius: AppRadius.extraLarge,
        ),
        child: Column(
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40.0,
                    child: TextFormField(
                      controller: _controllerEn,
                      enabled: !_isSaving,
                      decoration: InputDecoration(
                        hintText: 'sectionNameEn'.tr(),
                        contentPadding: const .symmetric(
                          horizontal: 16.0,
                          vertical: 2.0,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: BorderSide(
                            width: 0.5,
                            color: AppColors.primary,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: BorderSide(
                            width: 0.5,
                            color: AppColors.secondary.withValues(alpha: 0.3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: BorderSide.none,
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: const BorderSide(
                            width: 0.5,
                            color: Colors.red,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'enNameReq'.tr();
                        }
                        if (value.trim().length < 2) {
                          return 'nameValidation'.tr();
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40.0,
                    child: TextFormField(
                      controller: _controllerAr,
                      enabled: !_isSaving,
                      decoration: InputDecoration(
                        hintText: 'sectionNameAr'.tr(),
                        contentPadding: const .symmetric(
                          horizontal: 16.0,
                          vertical: 2.0,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: BorderSide(
                            width: 0.5,
                            color: AppColors.primary,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: BorderSide(
                            width: 0.5,
                            color: AppColors.secondary.withValues(alpha: 0.3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: BorderSide.none,
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: AppRadius.extra2Large,
                          borderSide: const BorderSide(
                            width: 0.5,
                            color: Colors.red,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'arNameReq'.tr();
                        }
                        if (value.trim().length < 2) {
                          return 'nameValidation'.tr();
                        }
                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FloatingActionButton(
                  mini: true,
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  shape: const CircleBorder(),
                  onPressed: _isSaving ? null : _handleAddSection,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _isSaving
                          ? null
                          : const LinearGradient(
                        colors: [
                          AppColors.primary300,
                          AppColors.primary500,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      color: _isSaving ? Colors.grey : null,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.add,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _pendingSections.isEmpty
              ? Colors.grey
              : AppColors.primary500,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.upMedium,
          ),
        ),
        onPressed: _isSaving ? null : _handleSaveChanges,
        child: _isSaving
            ? const SizedBox(
          height: 24.0,
          width: 24.0,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            color: Colors.white,
          ),
        )
            : Row(
          mainAxisAlignment: .center,
          children: [
            Text(
              'saveChanges'.tr(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: .bold,
                color: Colors.white,
              ),
            ),
            if (_pendingSections.isNotEmpty) ...[
              const SizedBox(width: 8.0),
              Container(
                padding: const .symmetric(
                  horizontal: 8.0,
                  vertical: 2.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: AppRadius.medium,
                ),
                child: Text(
                  '${_pendingSections.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: .bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}