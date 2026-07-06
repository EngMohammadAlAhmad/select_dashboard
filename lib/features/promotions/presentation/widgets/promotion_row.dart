import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/delete_dialog.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/get_promotion_items_use_case.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotion_items_bloc/promotion_items_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotions_bloc/promotions_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/widgets/promotion_items_widget.dart';
import 'package:select_dashboard/injection_locator.dart';

class PromotionRow extends StatelessWidget {
  final PromotionEntity promotion;
  final int index;
  final int restaurantId;

  const PromotionRow({
    super.key,
    required this.promotion,
    required this.index,
    required this.restaurantId,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final showRedemptions = width > 1200;
        final showDuration = width > 1000;
        final showActions = width > 800;
        final showTargets = width > 600;

        return Container(
          padding: const .all(10.0),
          child: Row(
            spacing: 50.0,
            children: [
              Expanded(
                flex: showTargets ? 3 : 4,
                child: _buildCampaignName(context),
              ),
              Expanded(
                flex: 2,
                child: _buildDiscountType(context),
              ),
              if (showDuration)
                Expanded(
                  flex: 2,
                  child: _buildDuration(context),
                ),
              if (showTargets)
                Expanded(
                  flex: 2,
                  child: _buildTargets(context),
                ),
              if (showRedemptions)
                Expanded(
                  flex: 2,
                  child: _buildRedemptions(context),
                ),
              Expanded(
                flex: 3,
                child: _buildStatus(context, showActions),
              ),
              if (showActions)
                Expanded(
                  flex: 3,
                  child: _buildActions(context),
                )
              else
                _buildOverflowMenu(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCampaignName(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset('assets/icons/promotion_icon.svg'),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                promotion.name_en,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: .bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4.0),
              Text(
                _getDiscountDescription(),
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getDiscountDescription() {
    if (promotion.min_quantity > 0 && promotion.free_quantity > 0) {
      return '${'buy'.tr()} ${promotion.min_quantity} ${'getKeyword'.tr()} ${promotion.free_quantity} ${'free'.tr()}';
    } else if (promotion.discount_type == 1) {
      return '${promotion.discount_value}% ${'offKeyword'.tr()}';
    } else {
      return '${promotion.discount_value} ${'offKeywordWithCurrency'.tr()}';
    }
  }

  Widget _buildDiscountType(BuildContext context) {
    String typeLabel;
    Color bgColor;
    Color textColor;

    if (promotion.min_quantity > 0 && promotion.free_quantity > 0) {
      typeLabel = 'buyOneGetOne'.tr();
      bgColor = const Color(0xFFDCFCE7);
      textColor = const Color(0xFF16A34A);
    } else if (promotion.discount_type == 1) {
      typeLabel = 'percentage'.tr();
      bgColor = AppColors.blueAccent;
      textColor = AppColors.blue2;
    } else {
      typeLabel = 'fixedLabel'.tr();
      bgColor = AppColors.primary.withValues(alpha: 0.1);
      textColor = AppColors.primary;
    }

    return Container(
      padding: const .symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.overMedium,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.local_offer_outlined,
            size: 18.0,
            color: textColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              typeLabel,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: textColor,
                fontWeight: .bold,
              ),
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuration(BuildContext context) {
    final String durationText = _formatDuration();
    final bool isExpired = _isExpired();
    final bool isAlwaysOn = durationText == 'alwaysOn'.tr();

    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: 14.0,
          color: isExpired
              ? Colors.grey[400]
              : isAlwaysOn
              ? const Color(0xFF6366F1)
              : Colors.grey[600],
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            durationText,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: isExpired
                  ? Colors.grey[400]
                  : isAlwaysOn
                  ? AppColors.secondary
                  : Colors.black87,
              fontWeight: isAlwaysOn ? .w600 : .normal,
            ),
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ),
      ],
    );
  }

  String _formatDuration() {
    try {
      final from = DateTime.parse(promotion.available_from);
      final until = DateTime.parse(promotion.available_until);

      // Check if it's "always on" (very far future date)
      if (until.year > 2100) {
        return 'alwaysOn'.tr();
      }

      final formatter = DateFormat('MMM d');
      return '${formatter.format(from)} - ${formatter.format(until)}';
    } catch (e) {
      return 'N/A';
    }
  }

  bool _isExpired() {
    try {
      final until = DateTime.parse(promotion.available_until);
      return DateTime.now().isAfter(until) && until.year <= 2100;
    } catch (e) {
      return false;
    }
  }

  Widget _buildTargets(BuildContext context) {
    return InkWell(
      onTap: () => _showPromotionItemsDialog(context),
      borderRadius: .circular(8.0),
      child: Padding(
        padding: const .symmetric(vertical: 4.0, horizontal: 8.0),
        child: Row(
          mainAxisSize: .min,
          children: [
            SvgPicture.asset('assets/icons/folder.svg'),
            const SizedBox(width: 6.0),
            Expanded(
              child: Text(
                promotion.target_name,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            const SizedBox(width: 4.0),
            Icon(
              Icons.open_in_new,
              size: 14,
              color: Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  void _showPromotionItemsDialog(BuildContext context) {
    final promotionItemsBloc = PromotionItemsBloc(
      getPromotionItemsUseCase: sl<GetPromotionItemsUseCase>(),
    );

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider<PromotionItemsBloc>.value(
        value: promotionItemsBloc,
        child: PromotionItemsDialog(
          promotionId: promotion.id,
          promotionName: promotion.name_en,
        ),
      ),
    ).then((_) {
      promotionItemsBloc.close();
    });
  }

  Widget _buildRedemptions(BuildContext context) {
    // Placeholder for redemptions - currently showing 0
    return Text(
      '0',
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }

  Widget _buildStatus(BuildContext context, bool showActions) {
    final bool isExpired = _isExpired();
    final String statusText = isExpired ? 'expired'.tr() : (promotion.isActive ? 'active'.tr() : 'scheduled'.tr());
    final Color statusColor = isExpired
        ? Colors.grey
        : (promotion.isActive ? Colors.green : AppColors.secondary);

    return Row(
      mainAxisSize: .min,
      children: [
        Transform.scale(
          scale: 0.8,
          child: Switch(
            value: promotion.isActive && !isExpired,
            onChanged: isExpired
                ? null
                : (value) {
              context.read<PromotionsBloc>().add(
                TogglePromotionStatusEvent(
                  promotionId: promotion.id,
                  isActive: value,
                  restaurantId: restaurantId,
                ),
              );
            },
            activeThumbColor: Theme.of(context).colorScheme.surface,
            activeTrackColor: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(width: 4.0),
        Expanded(
          child: Row(
            children: [
              Container(
                width: 8.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: .circle,
                ),
              ),
              SizedBox(width: showActions ? 6.0 : 3.0),
              Flexible(
                child: Text(
                  statusText,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: .ellipsis,
                ),
              ),
            ],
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
          onTap: () {},
        ),
        _buildActionButton(
          iconPath: 'assets/icons/edit_small.svg',
          onTap: () {},
        ),
        _buildActionButton(
          iconPath: 'assets/icons/duplicate_small.svg',
          onTap: () {},
        ),
        _buildActionButton(
          iconPath: 'assets/icons/delete_small.svg',
          onTap: () {
            _showDeleteConfirmation(promotion, context);
          },
          color: Colors.red[400],
        ),
      ],
    );
  }

  void _showDeleteConfirmation(PromotionEntity promotion, BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<PromotionsBloc>(),
        child: CustomDeleteDialog<PromotionsBloc, BaseState<dynamic>>(
          itemName: promotion.name_en,
          title: 'deletePromotion'.tr(),
          message: '${'areYouSure'.tr()} ',
          onDelete: () {
            context.read<PromotionsBloc>().add(
              DeletePromotionEvent(
                promotionId: promotion.id,
                restaurantId: restaurantId,
              ),
            );
          },
          isLoadingCheck: (state) {
            return state.isLoading;
          },
          isSuccessCheck: (state) {
            return state.isSuccess;
          },
        ),
      ),
    );
  }

  Widget _buildOverflowMenu() {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        color: Colors.grey[700],
        size: 20.0,
      ),
      offset: const Offset(0.0, 40.0),
      shape: RoundedRectangleBorder(
        borderRadius: .circular(8.0),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'view'.tr(),
          child: Row(
            spacing: 12.0,
            children: [
              SvgPicture.asset('assets/icons/view_small.svg'),
              Text('view'.tr(), style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'edit'.tr(),
          child: Row(
            spacing: 12.0,
            children: [
              SvgPicture.asset('assets/icons/edit_small.svg'),
              Text('edit'.tr(), style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'duplicate'.tr(),
          child: Row(
            spacing: 12.0,
            children: [
              SvgPicture.asset('assets/icons/duplicate_small.svg'),
              Text('duplicate'.tr(), style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete'.tr(),
          child: Row(
            spacing: 12.0,
            children: [
              SvgPicture.asset('assets/icons/delete_small.svg', colorFilter: ColorFilter.mode(Colors.red, BlendMode.srcIn)),
              Text('delete'.tr(), style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.red)),
            ],
          ),
          onTap: () {
            _showDeleteConfirmation(promotion, context);
          },
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'view' || 'عرض':
          // View action
            break;
          case 'edit' || 'تعديل':
          // Edit action
            break;
          case 'duplicate'|| 'تكرار':
          // Duplicate action
            break;
          case 'delete' || 'حذف':
          // Delete action
            break;
        }
      },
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