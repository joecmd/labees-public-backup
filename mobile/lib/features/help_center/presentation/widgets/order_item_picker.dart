import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_picker_field.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';

class OrderItemPicker extends StatelessWidget {
  final int? selectedIndex;
  final ValueChanged<int> onChanged;

  const OrderItemPicker({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpCenterCubit, HelpCenterState>(
      buildWhen: (prev, curr) => curr.maybeWhen(
        orderSelected: (_) => true,
        itemIndexSelected: (_) => true,
        initial: () => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        final cubit = context.read<HelpCenterCubit>();
        final isDisabled = cubit.selectedOrderId == null;

        // When itemIndexSelected fires, use the emitted index directly so the
        // field updates even when the parent widget (StatelessWidget) doesn't
        // rebuild. Fall back to the widget prop for setState-based screens.
        final currentIndex = state.maybeWhen(
          itemIndexSelected: (index) => index,
          orderSelected: (_) => null,
          initial: () => null,
          orElse: () => selectedIndex,
        );

        String labelText;
        if (isDisabled) {
          labelText = 'Select an order first';
        } else if (cubit.selectedOrderDetails != null && currentIndex != null) {
          final items = cubit.selectedOrderDetails!.items;
          labelText = (items != null && currentIndex < items.length)
              ? items[currentIndex].product?.name ?? 'Item #$currentIndex'
              : 'Item #$currentIndex';
        } else {
          labelText = 'Select item';
        }

        return AppPickerField<OrderValidationItemModel>(
          label: 'Order Item',
          sheetTitle: 'Select Item',
          placeholder: labelText,
          displayText: (currentIndex != null &&
                  cubit.selectedOrderDetails?.items != null)
              ? labelText
              : null,
          isDisabled: isDisabled,
          initialSize: 0.5,
          minSize: 0.3,
          onOpen: () {
            if (cubit.selectedOrderDetails == null &&
                cubit.selectedOrderId != null) {
              cubit.validateOrder(cubit.selectedOrderId!);
            }
          },
          sheetBodyBuilder: (scrollController) => BlocProvider.value(
            value: cubit,
            child: _OrderItemSheetContent(
              scrollController: scrollController,
              selectedIndex: currentIndex,
              onChanged: (index) {
                onChanged(index);
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ),
        );
      },
    );
  }
}

class _OrderItemSheetContent extends StatelessWidget {
  final ScrollController scrollController;
  final int? selectedIndex;
  final ValueChanged<int> onChanged;

  const _OrderItemSheetContent({
    required this.scrollController,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpCenterCubit, HelpCenterState>(
      buildWhen: (prev, curr) => curr.maybeWhen(
        orderDetailsLoading: () => true,
        orderDetailsSuccess: (_) => true,
        orderDetailsError: (_) => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        final cubit = context.read<HelpCenterCubit>();
        return state.maybeWhen(
          orderDetailsLoading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          orderDetailsError: (message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, style: TextStyles.cairo16DarkBlueRegular),
                TextButton(
                  onPressed: () =>
                      cubit.validateOrder(cubit.selectedOrderId!),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          orderDetailsSuccess: (details) =>
              _buildContent(details.items ?? []),
          orElse: () {
            final details = cubit.selectedOrderDetails;
            if (details != null) return _buildContent(details.items ?? []);
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContent(List<OrderValidationItemModel> items) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No items in this order',
          style: TextStyles.cairo16GreyBlueRegular,
        ),
      );
    }
    return ListView.separated(
      controller: scrollController,
      itemCount: items.length,
      separatorBuilder: (_, _) => Divider(color: AppColors.offWhiteColor),
      itemBuilder: (_, index) {
        final item = items[index];
        final isSelected = selectedIndex == index;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            item.product?.name ?? '',
            style: TextStyles.cairo16DarkBlueRegular,
          ),
          trailing: isSelected
              ? const Icon(
                  Icons.check_circle,
                  color: AppColors.mainDarkBlueColor,
                )
              : null,
          onTap: () => onChanged(index),
        );
      },
    );
  }
}
