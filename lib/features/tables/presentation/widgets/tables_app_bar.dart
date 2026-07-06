import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';

import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/sections_dialog_widget.dart';

class TablesAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TablesAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.01),
      title: Text('tables'.tr(), style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppColors.secondary)),
      actions: [
        TextButton(
          onPressed: () {
            final restaurant = context.read<SelectedRestaurantCubit>().state;

            if (restaurant == null || restaurant.id == null) {
              SnackbarService.showWarning(
                context,
                message: 'selectRestaurantHint'.tr(),
                title: 'warning'.tr(),
              );
              return;
            }

            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (_) => BlocProvider.value(
                value: context.read<SectionsBloc>(),
                child: BlocBuilder<SectionsBloc, BaseState<List<SectionEntity>>>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.isError || state.data == null) {
                      return Text('failedLoadSections'.tr());
                    }

                    return FloorSectionsDialog(
                      sections: state.data!,
                      restaurantId: restaurant.id!,
                    );
                  },
                ),
              ),
            );
          },
          child: Text('manageSections'.tr()),
        ),
        const SizedBox(width: 10.0),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}