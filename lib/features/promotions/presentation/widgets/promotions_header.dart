import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/widgets/create_new_campaign_dialog.dart';

class PromotionsHeader extends StatefulWidget {
  final Function(String)? onSearchChanged;
  final Function(String?)? onTypeFilterChanged;
  final Function(String?)? onStatusFilterChanged;
  final int totalCount;
  final int restaurantId;

  const PromotionsHeader({
    super.key,
    this.onSearchChanged,
    this.onTypeFilterChanged,
    this.onStatusFilterChanged,
    this.totalCount = 0,
    required this.restaurantId,
  });

  @override
  State<PromotionsHeader> createState() => _PromotionsHeaderState();
}

class _PromotionsHeaderState extends State<PromotionsHeader> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedType;
  String? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddCampaignDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<CatalogBloc>(),
        child: CreateCampaignDialog(
          restaurantId: widget.restaurantId,
        ),
      ),
    );

    // Show snackbar based on result
    if (result != null && mounted) {
      final isSuccess = result['success'] as bool? ?? false;
      final message = result['message'] as String? ?? 'success'.tr();

      if(isSuccess) {
        SnackbarService.showSuccess(context, message: message);
      } else {
        SnackbarService.showError(context, message: message);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10.0,
      crossAxisAlignment: .start,
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Expanded(
              child: Text(
                'marketingAndPromotions'.tr(),
                style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppColors.secondary),
                overflow: .ellipsis,
              ),
            ),
            SizedBox(
              height: 45.0,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                onPressed: _openAddCampaignDialog,
                label: Text('createNewCampaign'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary500,
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
              ),
            ),
          ],
        ),
        Text('promotionsPageHint'.tr(), style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
        Container(
          padding: const .symmetric(horizontal: 20.0, vertical: 15.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: .only(
              topLeft: .circular(12.0),
              topRight: .circular(12.0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10.0,
                offset: const Offset(0.0, 2.0),
              ),
            ],
            border: Border(
              bottom: BorderSide(
                color: AppColors.secondary.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const .symmetric(horizontal: 1.0, vertical: 6.0),
                child: Row(
                  children: [
                    Text(
                      'allCampaigns'.tr(),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(width: 8.0),
                    Container(
                      padding: const .symmetric(
                        horizontal: 8.0,
                        vertical: 2.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.1),
                        borderRadius: AppRadius.medium,
                      ),
                      child: Text(
                        '${widget.totalCount}',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppColors.secondary,
                          fontWeight: .bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if(MediaQuery.of(context).size.width > 700.0) SizedBox(width: 16.0),
              // Search bar
              if(MediaQuery.of(context).size.width > 700.0) Expanded(
                flex: 2,
                child: SizedBox(
                  height: 40.0,
                  child: TextField(
                    controller: _searchController,
                    onChanged: widget.onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'searchCampaigns'.tr(),
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14.0,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey[400],
                        size: 20.0,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.grey[400],
                          size: 20.0,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          if (widget.onSearchChanged != null) {
                            widget.onSearchChanged!('');
                          }
                        },
                      ) : null,
                      border: .none,
                      contentPadding: const .symmetric(
                        horizontal: 16.0,
                        vertical: 10.0,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              // All Types dropdown
              _buildDropdownFilter(
                label: _selectedType ?? 'allTypes'.tr(),
                icon: Icons.keyboard_arrow_down,
                items: [
                  'allTypes'.tr(),
                  'percentage'.tr(),
                  'fixedLabel'.tr(),
                  'buyOneGetOne'.tr(),
                ],
                value: _selectedType,
                onChanged: (value) {
                  setState(() {
                    _selectedType = value == 'allTypes'.tr() ? null : value;
                  });
                  if (widget.onTypeFilterChanged != null) {
                    widget.onTypeFilterChanged!(_selectedType);
                  }
                },
              ),
              const SizedBox(width: 12.0),
              // All Status dropdown
              _buildDropdownFilter(
                label: _selectedStatus ?? 'allStatus'.tr(),
                icon: Icons.keyboard_arrow_down,
                items: [
                  'allStatus'.tr(),
                  'active'.tr(),
                  'scheduled'.tr(),
                  'expired'.tr(),
                ],
                value: _selectedStatus,
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value == 'allStatus'.tr() ? null : value;
                  });
                  if (widget.onStatusFilterChanged != null) {
                    widget.onStatusFilterChanged!(_selectedStatus);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required IconData icon,
    required List<String> items,
    required String? value,
    required Function(String?) onChanged,
  }) {
    return Container(
      height: 40.0,
      padding: const .symmetric(horizontal: 4.0),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.1)),
      ),
      child: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        icon: Icon(
          icon,
          size: 18.0,
          color: Colors.grey[600],
        ),
        style: Theme.of(context).textTheme.bodyMedium,
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item == items.first ? null : item,
            child: Padding(
              padding: const .symmetric(horizontal: 12.0),
              child: Text(item),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        selectedItemBuilder: (BuildContext context) {
          return items.map((String item) {
            return Center(
              child: Padding(
                padding: const .symmetric(horizontal: 12.0),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }).toList();
        },
      ),
    );
  }
}