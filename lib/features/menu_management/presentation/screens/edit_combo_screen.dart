import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/combo_bloc/combo_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combo_details_panel.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/compo_groups_panel.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/select_items_dialog.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_step_models.dart';

class EditComboScreen extends StatefulWidget {
  final ComboEntity comboEntity;
  final int restaurantId;

  const EditComboScreen({
    super.key,
    required this.comboEntity,
    required this.restaurantId,
  });

  @override
  State<EditComboScreen> createState() => _EditComboScreenState();
}

class _EditComboScreenState extends State<EditComboScreen> {
  // Combo Details Controllers
  final TextEditingController _comboNameEnController = TextEditingController();
  final TextEditingController _comboNameArController = TextEditingController();
  final TextEditingController _basePriceController = TextEditingController();
  final TextEditingController _descriptionEnController = TextEditingController();
  final TextEditingController _descriptionArController = TextEditingController();

  final Map<int, TextEditingController> _stepNameEnControllers = {};
  final Map<int, TextEditingController> _stepNameArControllers = {};

  String? _imageBase64;
  final List<ComboStep> _comboSteps = [];

  bool _isLoadingComboDetails = true;
  ComboEntity? _currentCombo;

  @override
  void initState() {
    super.initState();
    _populateComboData(widget.comboEntity);
  }

  @override
  void dispose() {
    _comboNameEnController.dispose();
    _comboNameArController.dispose();
    _basePriceController.dispose();
    _descriptionEnController.dispose();
    _descriptionArController.dispose();
    super.dispose();
  }

  void _populateComboData(ComboEntity combo) {
    setState(() {
      _currentCombo = combo;

      // Populate basic details
      _comboNameEnController.text = combo.name_en;
      _comboNameArController.text = combo.name_ar;
      _basePriceController.text = combo.price.toString();
      _descriptionEnController.text = combo.description_en ?? '';
      _descriptionArController.text = combo.description_ar ?? '';
      _imageBase64 = combo.image;

      // Populate combo steps
      _comboSteps.clear();
      _stepNameEnControllers.clear();
      _stepNameArControllers.clear();
      if (combo.comboSteps.isNotEmpty) {
        for (var i = 0; i < combo.comboSteps.length; i++) {
          final step = combo.comboSteps[i];
          _stepNameEnControllers[i] = TextEditingController(text: step.nameEn);
          _stepNameArControllers[i] = TextEditingController(text: step.nameAr);
        }
        for (var step in combo.comboSteps) {
          final comboStep = ComboStep(
            id: step.id,
            stepNumber: step.stepNumber,
            nameEn: step.nameEn,
            nameAr: step.nameAr,
            minSelection: step.minSelection,
            maxSelection: step.maxSelection,
            items: step.items.map((item) {
              return ComboStepItem(
                id: item.id,
                menuItemId: item.menuItemId,
                nameEn: item.nameEn,
                nameAr: item.nameAr,
                originalPrice: item.originalPrice.toString(),
                extraPrice: num.parse(item.originalPrice),
                minQuantity: 0,
                maxQuantity: item.maxQuantity,
              );
            }).toList(),
          );
          _comboSteps.add(comboStep);
        }
      }

      _isLoadingComboDetails = false;
    });
  }

  void _addNewStep() {
    setState(() {
      _comboSteps.add(ComboStep(
        id: null, // New step, no ID yet
        stepNumber: _comboSteps.length + 1,
        nameEn: '',
        nameAr: '',
        minSelection: 1,
        maxSelection: 1,
        items: [],
      ));
    });
  }

  void _removeStep(int index) {
    setState(() {
      _comboSteps.removeAt(index);
      for (int i = 0; i < _comboSteps.length; i++) {
        _comboSteps[i].stepNumber = i + 1;
      }
    });
  }

  void _openSelectItemsDialog(int stepIndex) {
    final maxAllowed = _comboSteps[stepIndex].maxSelection;

    // 👈 Extract list of item IDs already listed in this specific step
    final currentItemIds = _comboSteps[stepIndex].items
        .map((item) => item.menuItemId)
        .toList();

    showDialog(
      context: context,
      builder: (context) => SelectItemsDialog(
        restaurantId: widget.restaurantId,
        maxAllowedSelection: maxAllowed,
        initialSelectedItemIds: currentItemIds, // 👈 Send existing choices down
        onItemsSelected: (selectedItems) {
          setState(() {
            for (var item in selectedItems) {
              if (!_comboSteps[stepIndex].items.any((i) => i.menuItemId == item.id)) {
                _comboSteps[stepIndex].items.add(
                  ComboStepItem(
                    id: null,
                    menuItemId: item.id,
                    nameEn: item.nameEn,
                    nameAr: item.nameAr,
                    originalPrice: item.price,
                    extraPrice: 0,
                    minQuantity: 0,
                    maxQuantity: 1,
                  ),
                );
              }
            }
          });
        },
      ),
    );
  }

  void _removeItemFromStep(int stepIndex, int itemIndex) {
    setState(() {
      _comboSteps[stepIndex].items.removeAt(itemIndex);
    });
  }

  void _updateStepNameEn(int stepIndex, String name) {
    setState(() {
      _comboSteps[stepIndex].nameEn = name;
    });
  }

  void _updateStepNameAr(int stepIndex, String name) {
    setState(() {
      _comboSteps[stepIndex].nameAr = name;
    });
  }

  void _updateStepMin(int stepIndex, int value) {
    setState(() {
      _comboSteps[stepIndex].minSelection = value;
    });
  }

  void _updateStepMax(int stepIndex, int value) {
    setState(() {
      _comboSteps[stepIndex].maxSelection = value;
    });
  }

  void _updateItemMax(int stepIndex, int itemIndex, int value) {
    setState(() {
      _comboSteps[stepIndex].items[itemIndex].maxQuantity = value;
    });
  }

  bool _validateComboDetails() {
    if (_comboNameEnController.text.trim().isEmpty) {
      SnackbarService.showWarning(context, message: 'comboEnNameMsg'.tr());
      return false;
    }

    if (_comboNameArController.text.trim().isEmpty) {
      SnackbarService.showWarning(context, message: 'comboArNameMsg'.tr());
      return false;
    }

    if (_basePriceController.text.trim().isEmpty) {
      SnackbarService.showWarning(context, message: 'priceMsg'.tr());
      return false;
    }

    final price = num.tryParse(_basePriceController.text.trim());
    if (price == null || price <= 0) {
      SnackbarService.showWarning(context, message: 'validPriceMsg'.tr());
      return false;
    }

    if (_comboSteps.isEmpty) {
      SnackbarService.showWarning(context, message: 'addOneStepMsg'.tr());
      return false;
    }

    for (int i = 0; i < _comboSteps.length; i++) {
      final step = _comboSteps[i];

      if (step.nameEn.trim().isEmpty) {
        SnackbarService.showWarning(context, message: '${'enterNameMsg'.tr()} ${i + 1} ${'inEn'.tr()}');
        return false;
      }

      if (step.nameAr.trim().isEmpty) {
        SnackbarService.showWarning(context, message: '${'enterNameMsg'.tr()} ${i + 1} ${'inAr'.tr()}');
        return false;
      }

      if (step.items.isEmpty) {
        SnackbarService.showWarning(context, message: '${'addItemsForStepMsg'.tr()} ${i + 1}');
        return false;
      }

      if (step.minSelection > step.maxSelection) {
        SnackbarService.showWarning(context, message: '${'minSelectionMsg'.tr()} ${i + 1}');
        return false;
      }
    }

    return true;
  }

  void _updateCombo() {
    if (!_validateComboDetails()) {
      return;
    }

    final comboStepsParams = _comboSteps.asMap().entries.map((entry) {
      final index = entry.key;
      final step = entry.value;

      return ComboStepParams(
        id: step.id,
        nameAr: step.nameAr,
        nameEn: step.nameEn,
        minSelect: step.minSelection,
        maxSelect: step.maxSelection,
        isRequired: true,
        sortOrder: index + 1,
        comboStepItems: step.items.map((item) {
          return ComboStepItemParams(
            id: item.id, // ← ADD THIS - preserve existing item ids
            menuItemId: item.menuItemId,
            extraPrice: item.extraPrice,
            maxQuantity: item.maxQuantity,
          );
        }).toList(),
      );
    }).toList();

    final params = CreateAndUpdateComboParams(
      id: widget.comboEntity.id, // Include combo ID for update
      restaurantId: widget.restaurantId,
      nameAr: _comboNameArController.text.trim(),
      nameEn: _comboNameEnController.text.trim(),
      descriptionAr: _descriptionArController.text.trim(),
      descriptionEn: _descriptionEnController.text.trim(),
      price: num.parse(_basePriceController.text.trim()),
      isActive: _currentCombo?.isActive ?? true,
      image: _imageBase64 ?? "",
      comboSteps: comboStepsParams,
    );

    // ==================== REQUEST PARAMS ====================
    debugPrint('========== CREATE COMBO REQUEST ==========');

    debugPrint('restaurantId: ${params.restaurantId}');
    debugPrint('nameAr: ${params.nameAr}');
    debugPrint('nameEn: ${params.nameEn}');
    debugPrint('descriptionAr: ${params.descriptionAr}');
    debugPrint('descriptionEn: ${params.descriptionEn}');
    debugPrint('price: ${params.price}');
    debugPrint('isActive: ${params.isActive}');
    debugPrint('image length: ${params.image.length}');

    for (int i = 0; i < params.comboSteps.length; i++) {
      final step = params.comboSteps[i];

      debugPrint('----- STEP ${i + 1} -----');
      debugPrint('nameAr: ${step.nameAr}');
      debugPrint('nameEn: ${step.nameEn}');
      debugPrint('minSelect: ${step.minSelect}');
      debugPrint('maxSelect: ${step.maxSelect}');
      debugPrint('isRequired: ${step.isRequired}');
      debugPrint('sortOrder: ${step.sortOrder}');

      for (int j = 0; j < step.comboStepItems.length; j++) {
        final item = step.comboStepItems[j];

        debugPrint('   ITEM ${j + 1}');
        debugPrint('   menuItemId: ${item.menuItemId}');
        debugPrint('   extraPrice: ${item.extraPrice}');
        debugPrint('   maxQuantity: ${item.maxQuantity}');
      }
    }

    debugPrint('==========================================');

    context.read<ComboBloc>().add(UpdateComboEvent(params: params));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ComboBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (state.isSuccess && !_isLoadingComboDetails) {
          SnackbarService.showSuccess(context, message: state.message ?? 'success'.tr());

          // Extract and call the callback from extra
          final extra = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final onComboUpdated = extra?['onComboUpdated'] as VoidCallback?;
          onComboUpdated?.call();

          context.pop();
        } else if (state.isError) {
          SnackbarService.showError(context, message: state.message ?? 'failed'.tr());
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _isLoadingComboDetails
            ? const Center(child: CircularProgressIndicator())
            : Column(
          spacing: 5.0,
          children: [
            _buildHeader(context),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10.0,
                children: [
                  Expanded(
                    flex: 2,
                    child: ComboDetailsPanel(
                      comboNameEnController: _comboNameEnController,
                      comboNameArController: _comboNameArController,
                      basePriceController: _basePriceController,
                      descriptionEnController: _descriptionEnController,
                      descriptionArController: _descriptionArController,
                      imageBase64: _imageBase64,
                      onImageSelected: (base64) {
                        setState(() {
                          _imageBase64 = base64;
                        });
                      },
                      onImageRemoved: () {
                        setState(() {
                          _imageBase64 = null;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'comboGroupsAndRules'.tr(),
                          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'defineSteps'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 5.0),
                        Expanded(
                          child: ComboGroupsPanel(
                            comboSteps: _comboSteps,
                            onAddStep: _addNewStep,
                            onRemoveStep: _removeStep,
                            onUpdateStepNameEn: _updateStepNameEn,
                            onUpdateStepNameAr: _updateStepNameAr,
                            onUpdateStepMin: _updateStepMin,
                            onUpdateStepMax: _updateStepMax,
                            onUpdateItemMax: _updateItemMax,
                            onOpenSelectItemsDialog: _openSelectItemsDialog,
                            onRemoveItemFromStep: _removeItemFromStep,
                            stepNameEnControllers: _stepNameEnControllers,
                            stepNameArControllers: _stepNameArControllers,
                          ),
                        ),
                      ],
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

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        hoverColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Text(
                          'combo'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      Text(
                        ' > ${'editCombo'.tr()}',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'editCombo'.tr(),
                    style: Theme.of(context).textTheme.displayMedium!.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: () => context.pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.medium,
            ),
          ),
          child: Text('discardChanges'.tr()),
        ),
        const SizedBox(width: 5.0),
        Padding(
          padding: const EdgeInsets.only(right: 5.0),
          child: BlocBuilder<ComboBloc, BaseState<dynamic>>(
            builder: (context, state) {
              return ElevatedButton(
                onPressed: state.isLoading ? null : _updateCombo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.medium,
                  ),
                ),
                child: state.isLoading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ) : Text('updateCombo'.tr()),
              );
            },
          ),
        ),
      ],
    );
  }
}