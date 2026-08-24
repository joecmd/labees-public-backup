import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/sign_in_nudge_sheet.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';

// Product favorite button widget
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T076)

class ProductFavoriteButton extends StatefulWidget {
  const ProductFavoriteButton({
    super.key,
    required this.productId,
    required this.isFavorite,
    this.onChanged,
  });

  final String productId;
  final bool isFavorite;
  final ValueChanged<bool>? onChanged;

  @override
  State<ProductFavoriteButton> createState() => _ProductFavoriteButtonState();
}

class _ProductFavoriteButtonState extends State<ProductFavoriteButton> {
  late bool _currentFavoriteState;

  @override
  void initState() {
    super.initState();
    _currentFavoriteState = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductCubit, ProductState>(
      listenWhen: (previous, current) =>
          current is ProductRequiresLogin ||
          ((current is ProductFavoriteSuccess ||
                  current is ProductFavoriteError) &&
              (current is ProductFavoriteSuccess
                  ? current.productId == widget.productId
                  : current is ProductFavoriteError
                  ? current.productId == widget.productId
                  : false)),
      listener: (context, state) {
        if (state is ProductRequiresLogin) {
          // Guest tapped favorite → prompt sign-in (Stage 2.5).
          showSignInNudge(
            context,
            headline: 'Sign in to save favorites',
            message: 'Create an account or log in to save items you love.',
            onAuthenticated: () {
              if (!context.mounted) return;
              context.read<ProductCubit>().toggleFavorite(
                widget.productId,
                _currentFavoriteState,
              );
            },
          );
        } else if (state is ProductFavoriteSuccess &&
            state.productId == widget.productId) {
          setState(() => _currentFavoriteState = state.isFavorite);
          widget.onChanged?.call(state.isFavorite);
        } else if (state is ProductFavoriteError &&
            state.productId == widget.productId) {
          AppDialogs.showDialogError(context, state.message);
        }
      },
      buildWhen: (previous, current) =>
          (current is ProductFavoriteLoading ||
              current is ProductFavoriteSuccess ||
              current is ProductFavoriteError) &&
          (current is ProductFavoriteLoading
              ? current.productId == widget.productId
              : current is ProductFavoriteSuccess
              ? current.productId == widget.productId
              : current is ProductFavoriteError
              ? current.productId == widget.productId
              : false),
      builder: (context, state) {
        final isLoading =
            state is ProductFavoriteLoading &&
            state.productId == widget.productId;

        return GestureDetector(
          onTap: isLoading
              ? null
              : () {
                  context.read<ProductCubit>().toggleFavorite(
                    widget.productId,
                    _currentFavoriteState,
                  );
                },
          child: Container(
            alignment: Alignment.center,
            constraints: BoxConstraints(minWidth: 40.r, minHeight: 40.r),
            child: isLoading
                ? SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    _currentFavoriteState
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: _currentFavoriteState
                        ? Colors.red
                        : AppColors.greyColor,
                    size: 24.r,
                  ),
          ),
        );
      },
    );
  }
}
