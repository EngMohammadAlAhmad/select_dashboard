import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotions_bloc/promotions_bloc.dart';
import 'package:mobkit_dashed_border/mobkit_dashed_border.dart';
import 'package:desktop_drop/desktop_drop.dart';

// ──────────────────────────────────────────────────
// Enums & helpers
// ──────────────────────────────────────────────────

enum PromotionType { fixedAmount, percentage }

enum CheckboxState { checked, unchecked, indeterminate }

// ──────────────────────────────────────────────────
// Dialog widget
// ──────────────────────────────────────────────────

class CreateCampaignDialog extends StatefulWidget {
  final int restaurantId;

  const CreateCampaignDialog({
    super.key,
    required this.restaurantId,
  });

  @override
  State<CreateCampaignDialog> createState() => _CreateCampaignDialogState();
}

class _CreateCampaignDialogState extends State<CreateCampaignDialog> {
  int _currentStep = 0;
  bool _isCreating = false;

  // ── Step 1 fields ──
  final _nameEnController = TextEditingController();
  final _nameArController = TextEditingController();
  final _descEnController = TextEditingController();
  final _descArController = TextEditingController();
  final _discountValueController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  PromotionType _promotionType = PromotionType.percentage;

  String? _selectedImageBase64;
  XFile? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();
  // Drag & drop state
  bool _isDragging = false;

  // ── Step 2 – Linked Items (identical logic to AddModifiersGroupDialog) ──
  final _searchController = TextEditingController();
  String _searchQuery = '';

  List<MainCategoryEntity> _categories = [];
  final Map<int, List<dynamic>> _categoryItems = {};
  final Map<int, bool> _expandedCategories = {};
  final Map<int, bool> _loadingCategories = {};

  final Set<int> _selectedFullCategories = {};
  final Set<int> _selectedItemIds = {};
  final Map<int, Set<int>> _categoryItemsMap = {};

  @override
  void initState() {
    super.initState();
    _nameEnController.addListener(_onFieldChanged);
    _nameArController.addListener(_onFieldChanged);
    _discountValueController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() => setState(() {});

  @override
  void dispose() {
    _nameEnController.removeListener(_onFieldChanged);
    _nameArController.removeListener(_onFieldChanged);
    _discountValueController.removeListener(_onFieldChanged);
    _nameEnController.dispose();
    _nameArController.dispose();
    _descEnController.dispose();
    _descArController.dispose();
    _discountValueController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _isStep1Valid() {
    return _nameEnController.text.trim().isNotEmpty &&
        _nameArController.text.trim().isNotEmpty &&
        _startDate != null &&
        _endDate != null &&
        _discountValueController.text.trim().isNotEmpty &&
        (_selectedImageBase64?.isNotEmpty ?? false);
  }

  String _formatDate(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? (_startDate != null ? _startDate!.add(const Duration(days: 1)) : now));

    final first = isStart ? now : (_startDate ?? now);
    final last = DateTime(now.year + 5);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: last,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary: AppColors.secondary,
          ),
        ),
        child: child!,
      ),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        // Reset end if it's now before start
        if (_endDate != null && _endDate!.isBefore(_startDate!)) {
          _endDate = null;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  // ──────────────────────────────────────────────────
  // Step 2 – Category / Item helpers
  // ──────────────────────────────────────────────────

  void _fetchCategories() {
    context.read<CatalogBloc>().add(
      GetAllCategoriesEvent(restaurantId: widget.restaurantId),
    );
  }

  void _fetchCategoryItems(int categoryId) {
    setState(() => _loadingCategories[categoryId] = true);
    context.read<CatalogBloc>().add(
      GetItemsByCategoryEvent(
        categoryId: categoryId,
        restaurantId: widget.restaurantId,
      ),
    );
  }

  void _toggleCategoryExpansion(int categoryId) {
    final isExpanded = _expandedCategories[categoryId] ?? false;
    setState(() => _expandedCategories[categoryId] = !isExpanded);
    if (!isExpanded && !_categoryItems.containsKey(categoryId)) {
      _fetchCategoryItems(categoryId);
    }
  }

  void _toggleFullCategory(int categoryId, bool? value) {
    setState(() {
      if (value == true) {
        _selectedFullCategories.add(categoryId);
        _selectedItemIds.removeAll(_categoryItemsMap[categoryId] ?? {});
      } else {
        _selectedFullCategories.remove(categoryId);
        _selectedItemIds.removeAll(_categoryItemsMap[categoryId] ?? {});
      }
    });
  }

  void _toggleItem(int categoryId, int itemId, bool? value) {
    setState(() {
      if (value == true) {
        _selectedItemIds.add(itemId);
        _selectedFullCategories.remove(categoryId);
      } else {
        _selectedItemIds.remove(itemId);
        if (_selectedFullCategories.contains(categoryId)) {
          _selectedFullCategories.remove(categoryId);
          final all = _categoryItemsMap[categoryId] ?? {};
          for (final id in all) {
            if (id != itemId) _selectedItemIds.add(id);
          }
        }
      }
    });
  }

  CheckboxState _getCategoryCheckboxState(int categoryId) {
    if (_selectedFullCategories.contains(categoryId)) return CheckboxState.checked;
    final all = _categoryItemsMap[categoryId] ?? {};
    if (all.isEmpty) return CheckboxState.unchecked;
    final selected = all.where(_selectedItemIds.contains).toSet();
    if (selected.isEmpty) return CheckboxState.unchecked;
    if (selected.length == all.length) return CheckboxState.checked;
    return CheckboxState.indeterminate;
  }

  List<MainCategoryEntity> _getFilteredCategories() {
    if (_searchQuery.isEmpty) return _categories;
    return _categories.where((cat) {
      if (cat.name.toLowerCase().contains(_searchQuery.toLowerCase())) return true;
      final items = _categoryItems[cat.id] ?? [];
      return items.any((item) =>
      (item.nameEn ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (item.nameAr ?? '').contains(_searchQuery));
    }).toList();
  }

  void _saveCampaign() {

    final linkedItems = LinkedItems(
      fullCategories: _selectedFullCategories.toList(),
      specificItems: _selectedItemIds.toList(),
    );

    final params = AddPromotionParams(
      restaurantId: widget.restaurantId,
      nameEn: _nameEnController.text.trim(),
      nameAr: _nameArController.text.trim(),
      descriptionEn: _descEnController.text.trim(),
      descriptionAr: _descArController.text.trim(),
      availableFrom: _formatDate(_startDate!),
      availableUntil: _formatDate(_endDate!),
      discountValue: double.parse(_discountValueController.text.trim()),
      image: _selectedImageBase64!,
      discountType: _promotionType.index,
      linkedItems: linkedItems,
    );

    context.read<PromotionsBloc>().add(
      AddPromotionEvent(
        params: params,
        restaurantId: widget.restaurantId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CatalogBloc, BaseState<dynamic>>(
          listener: (context, state) {
            if (state.isSuccess && state.data is List<MainCategoryEntity>) {
              setState(() => _categories = state.data as List<MainCategoryEntity>);
            }

            if (state.isSuccess &&
                state.data is List &&
                state.data is! List<MainCategoryEntity>) {
              for (final catId in _loadingCategories.keys.toList()) {
                if (_loadingCategories[catId] == true) {
                  setState(() {
                    _categoryItems[catId] = state.data as List<dynamic>;
                    _loadingCategories[catId] = false;
                    _categoryItemsMap[catId] = (state.data as List<dynamic>)
                        .map((item) => item.id as int)
                        .toSet();
                  });
                  break;
                }
              }
            }
          },
        ),
        BlocListener<PromotionsBloc, BaseState<dynamic>>(
          listener: (context, state) {
            if (state.isLoading) {
              setState(() => _isCreating = true);
            }

            if (state.isSuccess) {
              setState(() => _isCreating = false);
              // Close dialog and return success result
              if (mounted) {
                Navigator.of(context).pop({
                  'success': true,
                  'message': 'success'.tr(),
                });
              }
            }

            if (state.isError) {
              setState(() => _isCreating = false);
              // Close dialog and return error result
              if (mounted) {
                Navigator.of(context).pop({
                  'success': false,
                  'message': state.errorMessage,
                });
              }
            }
          },
        ),
      ],
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.overMedium),
        child: Container(
          width: 620.0,
          height: 720.0,
          padding: const .all(24),
          child: Scaffold(
            body: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 16.0),
                _buildStepIndicator(),
                const SizedBox(height: 20.0),
                Expanded(
                  child: _currentStep == 0 ? _buildStep1() : _buildStep2(),
                ),
                const SizedBox(height: 16.0),
                _buildButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ──

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Text(
          'createNewCampaign'.tr(),
          style: Theme.of(context).textTheme.displayMedium!.copyWith(
            color: AppColors.secondary,
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
          child: IconButton(
            icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }

  // ── Step Indicator ──

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepItem(1, 'campaignInfo'.tr(), _currentStep >= 0),
        SizedBox(
          width: 50,
          child: const Divider(indent: 10, endIndent: 10),
        ),
        _buildStepItem(2, 'linkedItems'.tr(), _currentStep >= 1),
      ],
    );
  }

  Widget _buildStepItem(int step, String label, bool isActive) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppColors.secondary : Colors.grey[300],
            borderRadius: AppRadius.ordinary,
          ),
          child: Center(
            child: Text(
              '$step',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: .bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: isActive ? AppColors.secondary : Colors.grey,
            fontWeight: isActive ? .bold : .normal,
          ),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────
  // STEP 1
  // ──────────────────────────────────────────────────

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        await _processImage(image);
      }
    } catch (e) {
      // Silently handle error or log it
    }
  }

  Future<void> _processImage(XFile image) async {
    try {
      // Verify it's an image
      final String mimeType = image.mimeType ?? '';
      if (!mimeType.startsWith('image/')) {
        return;
      }

      // Convert image to base64
      final bytes = await image.readAsBytes();
      final base64String = base64Encode(bytes);

      setState(() {
        _selectedImageFile = image;
        _selectedImageBase64 = base64String;
      });
    } catch (e) {
      // Silently handle error or log it
    }
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'promotionPhoto'.tr(),
          style: const TextStyle(
            fontWeight: .w600,
            fontSize: 14.0,
          ),
        ),
        const SizedBox(height: 8.0),
        DropTarget(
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

            // Process dropped files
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
              height: 180.0,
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
              child: _selectedImageFile != null
                  ? _buildImagePreview()
                  : _buildUploadPlaceholder(),
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Row(
          children: [
            const Icon(Icons.lightbulb_outline, size: 16, color: Colors.orange),
            const SizedBox(width: 4.0),
            Text(
              'photoTip'.tr(),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: AppRadius.medium,
          child: kIsWeb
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
          ),
        ),
        Positioned(
          top: 8.0,
          right: 8.0,
          child: IconButton(
            onPressed: () {
              setState(() {
                _selectedImageFile = null;
                _selectedImageBase64 = null;
              });
            },
            icon: const CircleAvatar(
              backgroundColor: Colors.red,
              child: Icon(Icons.close, color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadPlaceholder() {
    return Column(
      mainAxisAlignment: .center,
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
          _isDragging
              ? 'dropImageHere'.tr()
              : 'clickToUploadCategoryPhoto'.tr(),
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: .w600,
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


  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // ── Campaign Info section ──
          _buildSectionLabel('campaignInfo'.tr()),
          const SizedBox(height: 12.0),

          // Name EN + AR
          Row(
            children: [
              Expanded(
                child: _buildLabeledField(
                  'campaignNameEn'.tr(),
                  'campaignNameEnEg'.tr(),
                  _nameEnController,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: _buildLabeledField(
                  'campaignNameAr'.tr(),
                  'campaignNameArEg'.tr(),
                  _nameArController,
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // Description EN + AR
          Row(
            children: [
              Expanded(
                child: _buildLabeledField(
                  'descriptionEn'.tr(),
                  'descriptionEg'.tr(),
                  _descEnController,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: _buildLabeledField(
                  'descriptionAr'.tr(),
                  'descriptionArEg'.tr(),
                  _descArController,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // Date Range
          _buildLabeledWidget(
            'dateRange'.tr(),
            Row(
              children: [
                Expanded(child: _buildDateField(isStart: true)),
                Padding(
                  padding: const .symmetric(horizontal: 12.0),
                  child: Text('to', style: Theme.of(context).textTheme.bodyMedium),
                ),
                Expanded(child: _buildDateField(isStart: false)),
              ],
            ),
          ),

          const SizedBox(height: 24.0),

          // ── Promotion Type ──
          _buildSectionLabel('choosePromotionType'.tr()),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(child: _buildPromoTypeCard(PromotionType.percentage)),
              const SizedBox(width: 16.0),
              Expanded(child: _buildPromoTypeCard(PromotionType.fixedAmount)),
            ],
          ),
          const SizedBox(height: 16.0),
          // ── Configuration ──
          _buildConfigurationBox(),
          const SizedBox(height: 16.0),
          _buildImageUploadSection(),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.secondary,
      ),
    );
  }

  Widget _buildLabeledField(
      String label,
      String hint,
      TextEditingController controller, {
        TextDirection textDirection = .ltr,
        int maxLines = 1,
      }) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .titleSmall!
                .copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6.0),
        CustomTextField(
          controller: controller,
          textDirection: textDirection,
          hintText: hint,
          // If CustomTextField doesn't support maxLines, wrap in a TextField:
          // maxLines: maxLines,
        ),
      ],
    );
  }

  Widget _buildLabeledWidget(String label, Widget child) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .titleSmall!
                .copyWith(fontWeight: .bold)),
        const SizedBox(height: 6.0),
        child,
      ],
    );
  }

  Widget _buildDateField({required bool isStart}) {
    final date = isStart ? _startDate : _endDate;
    return GestureDetector(
      onTap: () => _pickDate(isStart: isStart),
      child: Container(
        height: 48,
        padding: const .symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: AppRadius.small,
          border: .all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month_outlined, size: 18, color: Colors.grey[500]),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                date != null ? _formatDate(date) : '',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: date != null ? Colors.black87 : Colors.grey[400],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoTypeCard(PromotionType type) {
    final isSelected = _promotionType == type;
    final isPercentage = type == .percentage;

    return GestureDetector(
      onTap: () => setState(() => _promotionType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const .all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondary.withValues(alpha: 0.06)
              : Colors.grey[50],
          borderRadius: AppRadius.medium,
          border: .all(
            color: isSelected ? AppColors.secondary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48.0,
              height: 48.0,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.secondary.withValues(alpha: 0.12)
                    : Colors.grey[200],
                borderRadius: AppRadius.small,
              ),
              child: Icon(
                isPercentage ? Icons.percent : CupertinoIcons.money_dollar,
                color: isSelected ? AppColors.secondary : Colors.grey[500],
                size: 22,
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              isPercentage ? 'percentageDiscount'.tr() : 'fixedLabel'.tr(),
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.secondary : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              isPercentage
                  ? 'percentageHint'.tr()
                  : 'fixedAmountHint'.tr(),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: isSelected
                    ? AppColors.secondary.withValues(alpha: 0.7)
                    : Colors.grey[500],
              ),
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationBox() {
    return Container(
      padding: const .all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.04),
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            'configuration'.tr(),
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: .bold,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            _promotionType == PromotionType.percentage
                ? 'discountPercentage'.tr()
                : 'discountAmount'.tr(),
            style: Theme.of(context)
                .textTheme
                .titleSmall!
                .copyWith(fontWeight: .bold),
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              SizedBox(
                width: 140.0,
                child: TextField(
                  controller: _discountValueController,
                  keyboardType: const .numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: InputDecoration(
                    suffixText: _promotionType == .percentage
                        ? '%'
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const .symmetric(
                        horizontal: 12.0, vertical: 10.0),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.small,
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.small,
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16.0, color: Colors.grey[500]),
                  const SizedBox(width: 6.0),
                  Text(
                    'appliesToEachItem'.tr(),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────────
  // STEP 2 (identical to AddModifiersGroupDialog step 2)
  // ──────────────────────────────────────────────────

  Widget _buildStep2() {
    final filtered = _getFilteredCategories();

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'searchItemsOrCategories'.tr(),
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: AppRadius.small,
              borderSide: .none,
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        Expanded(
          child: _categories.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
              ? Center(
            child: Text(
              'noItemsOrCategories'.tr(),
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge!
                  .copyWith(color: Colors.grey),
            ),
          )
              : ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (_, i) =>
                _buildCategoryGroup(filtered[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGroup(MainCategoryEntity category) {
    final isExpanded = _expandedCategories[category.id] ?? false;
    final isLoading = _loadingCategories[category.id] ?? false;
    final items = _categoryItems[category.id] ?? [];
    final checkboxState = _getCategoryCheckboxState(category.id!);

    return Container(
      margin: const .only(bottom: 12.0),
      decoration: BoxDecoration(
        border: .all(color: Colors.grey[300]!),
        borderRadius: AppRadius.small,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleCategoryExpansion(category.id!),
            child: Padding(
              padding:
              const .symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  _buildCategoryCheckbox(category.id!, checkboxState),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          category.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium!
                              .copyWith(fontWeight: .bold),
                        ),
                        if (items.isNotEmpty)
                          Text(
                            '${items.length} ${'items'.tr()}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: Colors.grey[600]),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1.0),
            if (isLoading)
              const Padding(
                padding: .all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              Padding(
                padding: const .all(24.0),
                child: Text(
                  'noItemsInCategory'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey),
                ),
              )
            else
              ...items.map((item) => _buildItemTile(category.id!, item)),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryCheckbox(int categoryId, CheckboxState state) {
    return GestureDetector(
      onTap: () {
        if (state == .checked) {
          _toggleFullCategory(categoryId, false);
        } else {
          _toggleFullCategory(categoryId, true);
        }
      },
      child: Container(
        width: 24.0,
        height: 24.0,
        decoration: BoxDecoration(
          color: state == .unchecked
              ? Colors.transparent
              : AppColors.primary,
          border: Border.all(
            color: state == .unchecked
                ? Colors.grey[400]!
                : AppColors.primary,
            width: 2,
          ),
          borderRadius: AppRadius.mini,
        ),
        child: state == .checked
            ? const Icon(Icons.check, size: 18, color: Colors.white)
            : state == .indeterminate
            ? const Icon(Icons.remove, size: 18, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildItemTile(int categoryId, dynamic item) {
    final isSelected = _selectedFullCategories.contains(categoryId) ||
        _selectedItemIds.contains(item.id);
    return CheckboxListTile(
      value: isSelected,
      onChanged: (v) => _toggleItem(categoryId, item.id, v),
      title: Text(item.nameEn ?? 'unknownItem'.tr()),
      subtitle: item.nameAr != null ? Text(item.nameAr) : null,
      activeColor: AppColors.primary,
      controlAffinity: .leading,
      dense: true,
    );
  }

  // ──────────────────────────────────────────────────
  // Buttons
  // ──────────────────────────────────────────────────

  Widget _buildButtons() {
    if (_currentStep == 0) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(.infinity, 48.0),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
              ),
              child: Text('cancel'.tr()),
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: ElevatedButton(
              onPressed: _isStep1Valid()
                  ? () {
                setState(() => _currentStep = 1);
                _fetchCategories();
              } : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                minimumSize: const Size(.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
              ),
              child: Row(
                mainAxisAlignment: .center,
                children: [
                  Text('next'.tr()),
                  const SizedBox(width: 8.0),
                  const Icon(Icons.arrow_forward, size: 20.0),
                ],
              ),
            ),
          ),
        ],
      );
    }

    // Step 2 buttons
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isCreating ? null : () => setState(() => _currentStep = 0),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(.infinity, 48.0),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
            ),
            child: Row(
              mainAxisAlignment: .center,
              children: [
                const Icon(Icons.arrow_back, size: 20.0),
                const SizedBox(width: 8.0),
                Text('back'.tr()),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: ElevatedButton(
            onPressed: _isCreating ? null : _saveCampaign,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.primary500.withValues(alpha: 0.6),
              disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
              minimumSize: const Size(.infinity, 48.0),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.small),
            ),
            child: _isCreating
                ? const SizedBox(
              height: 20.0,
              width: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ) : Text('createCampaign'.tr()),
          ),
        ),
      ],
    );
  }
}