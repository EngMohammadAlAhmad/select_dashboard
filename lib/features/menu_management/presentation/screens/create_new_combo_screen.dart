import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_step_models.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/combo_bloc/combo_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combo_details_panel.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/compo_groups_panel.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/create_combo_header.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/select_items_dialog.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class CreateNewComboScreen extends StatefulWidget {
  final int restaurantId;

  const CreateNewComboScreen({
    super.key,
    required this.restaurantId,
  });

  @override
  State<CreateNewComboScreen> createState() => _CreateNewComboScreenState();
}

class _CreateNewComboScreenState extends State<CreateNewComboScreen> {
  // Combo Details Controllers
  final TextEditingController _comboNameEnController = TextEditingController();
  final TextEditingController _comboNameArController = TextEditingController();
  final TextEditingController _basePriceController = TextEditingController();
  final TextEditingController _descriptionEnController = TextEditingController();
  final TextEditingController _descriptionArController = TextEditingController();

  // Step Name Controllers
  final Map<int, TextEditingController> _stepNameEnControllers = {};
  final Map<int, TextEditingController> _stepNameArControllers = {};

  String? _imageBase64;
  final List<ComboStep> _comboSteps = [];

  @override
  void dispose() {
    _comboNameEnController.dispose();
    _comboNameArController.dispose();
    _basePriceController.dispose();
    _descriptionEnController.dispose();
    _descriptionArController.dispose();

    for (var controller in _stepNameEnControllers.values) {
      controller.dispose();
    }
    for (var controller in _stepNameArControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  void _addNewStep() {
    setState(() {
      final newIndex = _comboSteps.length;

      // Create new step
      _comboSteps.add(ComboStep(
        stepNumber: newIndex + 1,
        nameEn: '',
        nameAr: '',
        minSelection: 1,
        maxSelection: 1,
        items: [],
      ));

      _stepNameEnControllers[newIndex] = TextEditingController(text: '');
      _stepNameArControllers[newIndex] = TextEditingController(text: '');
    });
  }

  void _removeStep(int index) {
    setState(() {
      _stepNameEnControllers[index]?.dispose();
      _stepNameArControllers[index]?.dispose();

      _comboSteps.removeAt(index);

      final newEnControllers = <int, TextEditingController>{};
      final newArControllers = <int, TextEditingController>{};

      for (int i = 0; i < _comboSteps.length; i++) {
        _comboSteps[i].stepNumber = i + 1;

        // Reuse existing controllers with new index
        if (i < index) {
          // Controllers before removed index stay the same
          newEnControllers[i] = _stepNameEnControllers[i]!;
          newArControllers[i] = _stepNameArControllers[i]!;
        } else {
          // Controllers after removed index shift down by 1
          newEnControllers[i] = _stepNameEnControllers[i + 1]!;
          newArControllers[i] = _stepNameArControllers[i + 1]!;
        }
      }

      // Replace maps
      _stepNameEnControllers.clear();
      _stepNameArControllers.clear();
      _stepNameEnControllers.addAll(newEnControllers);
      _stepNameArControllers.addAll(newArControllers);
    });
  }

  void _openSelectItemsDialog(int stepIndex) {
    final maxAllowed = _comboSteps[stepIndex].maxSelection;

    // 👈 Map existing item ids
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
                    menuItemId: item.id,
                    nameEn: item.nameEn,
                    nameAr: item.nameAr,
                    originalPrice: item.price,
                    minQuantity: 0,
                    maxQuantity: 1,
                    extraPrice: num.parse(item.price),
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

    final price = double.tryParse(_basePriceController.text.trim());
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

  void _publishCombo() {
    if (!_validateComboDetails()) {
      return;
    }

    final comboStepsParams = _comboSteps.asMap().entries.map((entry) {
      final index = entry.key;
      final step = entry.value;

      return ComboStepParams(
        nameAr: step.nameAr,
        nameEn: step.nameEn,
        minSelect: step.minSelection,
        maxSelect: step.maxSelection,
        isRequired: true,
        sortOrder: index + 1,
        comboStepItems: step.items.map((item) {
          return ComboStepItemParams(
            menuItemId: item.menuItemId,
            extraPrice: 0,
            maxQuantity: item.maxQuantity,
          );
        }).toList(),
      );
    }).toList();

    final params = CreateAndUpdateComboParams(
      restaurantId: widget.restaurantId,
      nameAr: _comboNameArController.text.trim(),
      nameEn: _comboNameEnController.text.trim(),
      descriptionAr: _descriptionArController.text.trim(),
      descriptionEn: _descriptionEnController.text.trim(),
      price: double.parse(_basePriceController.text.trim()),
      isActive: true,
      image: _imageBase64 ?? "",
      comboSteps: comboStepsParams,
    );

    context.read<ComboBloc>().add(CreateComboEvent(params: params));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ComboBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (state.isSuccess) {
          SnackbarService.showSuccess(context, message: state.message!);

          // Extract and call the callback from extra
          final extra = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final onComboCreated = extra?['onComboCreated'] as VoidCallback?;
          onComboCreated?.call();

          context.pop();
        } else if (state.isError) {
          SnackbarService.showError(context, message: state.message ?? 'failed'.tr());
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          spacing: 5.0,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CreateComboHeader(),
                const Spacer(),
                CustomButton(
                  height: 35.0,
                  backgroundColor: Colors.white,
                  textColor: Colors.grey,
                  text: 'discardChanges'.tr(),
                  onPressed: () => context.pop(),
                  fontWeight: FontWeight.normal,
                  fontSize: 14.0,
                ),
                const SizedBox(width: 5.0),
                Padding(
                  padding: const EdgeInsets.only(right: 5.0),
                  child: BlocBuilder<ComboBloc, BaseState<dynamic>>(
                    builder: (context, state) {
                      return CustomButton(
                        height: 35.0,
                        onPressed: state.isLoading ? null : _publishCombo,
                        isLoading: state.isLoading,
                        backgroundColor: AppColors.primary,
                        textColor: Colors.white,
                        text: 'publishCombo'.tr(),
                        fontWeight: FontWeight.normal,
                        fontSize: 14.0,
                      );
                    },
                  ),
                ),
              ],
            ),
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
}