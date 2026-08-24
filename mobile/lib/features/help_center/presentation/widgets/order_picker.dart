import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_picker_field.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';
import 'package:labees/features/orders/data/models/order_preview_model.dart';

class OrderPicker extends StatelessWidget {
  const OrderPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpCenterCubit, HelpCenterState>(
      buildWhen: (prev, curr) => curr.maybeWhen(
        orderSelected: (_) => true,
        initial: () => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        final cubit = context.read<HelpCenterCubit>();
        final selected = cubit.selectedOrder;

        return AppPickerField<OrderPreviewModel>(
          label: context.tr(LocaleKeys.orders_myOrders),
          sheetTitle: context.tr(LocaleKeys.help_center_select_order),
          placeholder: context.tr(LocaleKeys.help_center_select_order_placeholder),
          displayText: selected != null
              ? '#${selected.trackingId ?? selected.id ?? ''}'
              : null,
          onOpen: () => cubit.loadUserOrders(),
          sheetBodyBuilder: (scrollController) => BlocProvider.value(
            value: cubit,
            child: _OrderSheetContent(
              scrollController: scrollController,
              onOrderSelected: (order) {
                cubit.selectOrder(order);
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ),
        );
      },
    );
  }
}

class _OrderSheetContent extends StatelessWidget {
  final ScrollController scrollController;
  final void Function(OrderPreviewModel) onOrderSelected;

  const _OrderSheetContent({
    required this.scrollController,
    required this.onOrderSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpCenterCubit, HelpCenterState>(
      buildWhen: (prev, curr) => curr.maybeWhen(
        userOrdersLoadLoading: () => true,
        userOrdersLoadSuccess: (_) => true,
        userOrdersLoadError: (_) => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        return state.maybeWhen(
          userOrdersLoadLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          userOrdersLoadError: (message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, style: TextStyles.cairo16DarkBlueRegular),
                TextButton(
                  onPressed: () =>
                      context.read<HelpCenterCubit>().loadUserOrders(),
                  child: Text(context.tr(LocaleKeys.common_retry)),
                ),
              ],
            ),
          ),
          userOrdersLoadSuccess: (orders) => orders.isEmpty
              ? Center(
                  child: Text(
                    context.tr(LocaleKeys.help_center_no_orders_found),
                    style: TextStyles.cairo16GreyBlueRegular,
                  ),
                )
              : _buildOrderList(orders),
          orElse: () {
            final cached =
                context.read<HelpCenterCubit>().cachedUserOrders;
            if (cached != null) {
              return cached.isEmpty
                  ? Center(
                      child: Text(
                        context.tr(LocaleKeys.help_center_no_orders_found),
                        style: TextStyles.cairo16GreyBlueRegular,
                      ),
                    )
                  : _buildOrderList(cached);
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildOrderList(List<OrderPreviewModel> orders) {
    return ListView.separated(
      controller: scrollController,
      itemCount: orders.length,
      separatorBuilder: (_, _) => Divider(color: AppColors.offWhiteColor),
      itemBuilder: (_, index) {
        final order = orders[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            '#${order.trackingId ?? order.id ?? ''}',
            style: TextStyles.cairo16DarkBlueRegular,
          ),
          subtitle: order.createdAt != null
              ? Text(
                  DateFormat(kAppDateFormat).format(order.createdAt!),
                  style: TextStyles.cairo16GreyBlueRegular,
                )
              : null,
          onTap: () => onOrderSelected(order),
        );
      },
    );
  }
}
