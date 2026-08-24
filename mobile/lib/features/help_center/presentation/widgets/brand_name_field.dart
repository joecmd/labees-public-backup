import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';

class BrandNameField extends StatefulWidget {
  const BrandNameField({super.key});

  @override
  State<BrandNameField> createState() => _BrandNameFieldState();
}

class _BrandNameFieldState extends State<BrandNameField> {
  late final TextEditingController _controller;

  static final OutlineInputBorder _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.offWhiteColor),
  );

  @override
  void initState() {
    super.initState();
    final brandName =
        context.read<HelpCenterCubit>().selectedOrder?.brand?.name;
    _controller = TextEditingController(text: brandName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HelpCenterCubit, HelpCenterState>(
      buildWhen: (prev, curr) => curr.maybeWhen(
        orderSelected: (_) => true,
        initial: () => true,
        orElse: () => false,
      ),
      builder: (context, state) {
        final brandName =
            context.read<HelpCenterCubit>().selectedOrder?.brand?.name;
        _controller.text = brandName ?? '';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Brand Name', style: TextStyles.cairo18DarkBlueBold),
            Gap(8.h),
            AppTextFormField(
              controller: _controller,
              hintText: 'Auto-filled from order',
              hintStyle: TextStyles.cairo16GreyBlueRegular,
              readOnly: true,
              fillColor: AppColors.offWhiteColor.withValues(alpha: 0.5),
              enabledBorder: _border,
              focusedBorder: _border,
              borderRadius: 12,
              validator: (_) => null,
            ),
          ],
        );
      },
    );
  }
}
